"""Run the original actor constructors and rolling credit readers in Mesen."""
from collections import defaultdict
import json

from ..cartridge import require
from . import captions, staff
from .army_checks import ENTER
from .packing import word
from .probe import execute
from .runtime import differences


def actor_case(data,index,second=False):
    offset = data["SecondaryCaptions" if second else "PrimaryCaptions"][index].fields["offset"]
    count = data["CaptionGroups"][offset].fields["groups"]
    result = bytearray()
    for i in range(count):
        g = data["CaptionActors"][offset+2+12*i].fields
        actor = bytearray(54)
        actor[0] = 1
        actor[1:5] = word(g["script"])+word(g["parameters"])
        actor[9:13] = word(4*g["graphic"])+word(g["pose"])
        actor[15:17] = word(g["x"])
        actor[18:20] = word(g["y"])
        result.extend(actor*g["count"])
    require(len(result)<=54*(10 if second else 90),"Caption actor capacity")
    base = 0x8225+(0x12FC if second else 0)
    asm = ENTER+f"""lda.b #$02
sta.b $B9
stz.b $BA
stz.b $BB
ldx.w #${len(result):04X}
Clear{int(second)}_{index}:
stz.w ${base:04X},x
dex
bpl Clear{int(second)}_{index}
lda.b #${index:02X}
jsr.w ${0xB945 if second else 0xB8DD:04X}"""
    return (asm,0x10000+base,len(result) or 1),result or bytes(1)


def line_case(i,string,position,image):
    start = 0x3DA800+string*2
    p,q = (0xA900+int.from_bytes(image[j:j+2],"little") for j in (start,start+2))
    x,y = position["x"],position["y"]
    asm = f"""sep #$20
lda.b #$7E
pha
plb
lda.b #${i:02X}
sta.w $149D
jsl.l $EBED2E
lda.b #${string:02X}
sta.b $65
jsl.l $EBED0E
jsr.w $EEA5
sta.b $80
ldx.b $AA
stx.b $81"""
    return (asm,0x7E,5),bytes([x,y,q-p])+word(p)


def compare(image,bank,cases,folder,refresh,edits=()):
    commands,expected = zip(*cases)
    result = execute(image,bank,commands,folder,refresh,edits)
    for i,row in enumerate(expected):
        require(result[:len(row)]==row,f"{folder.name}/{i} actor or staff mismatch")
        result = result[len(row):]


def check(image,output,refresh=False):
    folder = output/"resources/film"
    patches(image,folder,refresh)
    track_cases(image,folder,refresh)
    data = defaultdict(dict)
    for source in (captions.extract,staff.views):
        for u in source(image):
            data[u.family][u.slot] = u
    cases = [actor_case(data,i,mode) for mode,n in ((False,68),(True,16)) for i in range(n)]
    compare(image,0xC3,cases,folder/"groups",refresh)
    lines = [i for u in data["StaffCards"].values() for i in u.fields["strings"]]
    entries = data["StaffPositions"]
    compare(image,0xEB,[line_case(i,v,entries[i].fields,image) for i,v in enumerate(lines)],folder/"lines",refresh)
    u = entries[0]
    f = dict(u.fields,x=u.fields["x"]^1)
    edits,digest = differences(image,u,f,[u.start+1])
    compare(image,0xEB,[line_case(0,lines[0],f,image)],folder/"edit",refresh,edits)
    shots = [data["EndingCaptions"][i].fields["primary"] for i in (1,7,6,4)]
    require(shots==[56,62,61,59],"Ending selections")
    report = dict(shots=shots,pages=len(data["StaffCards"]),lines=len(lines),edited=u.key,variant=digest)
    (folder/"report.json").write_text(json.dumps(report,indent=2,sort_keys=True)+"\n")
    print("PASS 84 caption group selections, 63 staff lines across 18 pages and reversible coordinate edit")


def patches(image,folder,refresh):
    from . import cinema
    cases = []
    frames = {u.slot:u for u in cinema.extract(image) if u.family=="MovieFrames"}
    for i,(p,_,count,_) in enumerate(cinema.PATCHES):
        scratch = bytearray(2048)
        for j in range(count):
            u = frames[i*256+j]
            cinema.apply(scratch,u.fields)
            setup = "" if j else f"""ldx.w #$07FE
Clear{i}:
stz.w $421B,x
dex
dex
bpl Clear{i}
"""
            asm = f"""lda.w #$0600
tcd
sep #$20
lda.b #$7E
pha
plb
rep #$20
{setup}ldx.w #${p&65535:04X}
stx.b $75
sep #$20
lda.b #${192+(p>>16):02X}
sta.b $77
ldx.w #$7800
lda.b #${j:02X}
jsr.w $ADCC"""
            cases.append(((asm,0x421B,2048),bytes(scratch)))
    compare(image,0xEA,cases,folder/"patches",refresh)
    print(f"PASS {len(cases)} cinematic map frames including skipped groups")


def track_cases(image,folder,refresh):
    """Compare WRAM before execution, including inactive and cross-bank rows."""
    from . import tracks
    groups,live = tracks.discover(image,tracks.descriptors(image))
    setup = """sep #$20
lda.b #$7E
pha
plb
rep #$20
"""
    cases = []
    for p,(end,stride) in sorted(groups.items()):
        if stride!=4:
            continue
        asm = setup+f"""stz.w $AD9C
stz.w $0D64
stz.w $0D66
stz.w $0D68
stz.w $0D6A
lda.w #${p&65535:04X}
sta.w $11B4
sep #$20
jsr.w ${0x38E8 if p<tracks.EA else 0x3957:04X}"""
        n = image[p]
        cases.append(((asm,0xAD9C,2+n*31),p,n))
    for i in range(0,len(cases),128):
        batch = cases[i:i+128]
        data = execute(image,0xC1,[v[0] for v in batch],folder/f"tracks{i}",refresh)
        for (_,_,size),p,n in batch:
            require(data[:2]==word(n*31) and all(data[2+31*j:6+31*j]==image[p+1+4*j:p+5+4*j]
                    for j in range(n)),f"Effect track append {p:06X}")
            data = data[size:]
    # The final packet selector is B8, overlapping the next action's initial opcode.
    tests = []
    for v in (255,3):
        for i in (0x4D,0xF3):
            source = setup+f"""sep #$20
stz.w $0F1C
stz.w $0F1D
stz.w $0F01
lda.b #$80
sta.w $0F0C
sta.w $0FC4
lda.b #${v:02X}
sta.w $0FB9
lda.b #$02
sta.w $0F00
lda.b #${i:02X}
sta.w $0F1B
jsr.w $3027"""
            tests.append(((source,0xAD9C,2),word(31*(12 if v==255 else 13))))
    compare(image,0xC1,tests,folder/"overlap",refresh)
    print(f"PASS {len(cases)} appended track groups, both B8 selectors, {len(live)} bounded effect PCs")
