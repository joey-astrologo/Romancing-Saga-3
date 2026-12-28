"""Check selection, conditional entry points and overlapping views in the original VM."""
import json

from tools.cartridge import require
from tools.resources.packing import word
from tools.resources.probe import execute
from tools.vm import directory

SETUP = """sep #$20
lda.b #$7E
pha
plb
"""


def ranges(image,folder,events,refresh):
    # Run the directory reader once per ID, retaining start, bank, and end.
    code = SETUP+"""ldx.w #$0000
stx.b $8D
LoopID:
jsr.w $1B4C
rep #$20
lda.b $78
sta.w $2000,x
lda.b $7A
sta.w $2002,x
lda.b $7B
sta.w $2003,x
txa
clc
adc.w #$0005
tax
inc.b $8D
lda.b $8D
cmp.w #$0C00
bne LoopID"""
    expected = b''.join(cursor(r,r["start"]) for r in events)
    actual = execute(image,0xC0,[(code,0x2000,len(expected))],folder/"directory",refresh)
    require(actual==expected,"Event range selection")


def cursor(r,p):
    return (0xC00000+p).to_bytes(3,"little")+word((r["start"]+r["length"])&65535)


def select(image,events,number,p):
    if image[p]<12:
        dest = events[int.from_bytes(image[p:p+2],"big")]
        return cursor(dest,dest["start"])
    return cursor(events[number],p)


def cases(image,events,ops,menus):
    for number,op in ops.values():
        if op.code not in ((47,) if menus else (51,52)):
            continue
        start = f"""ldx.w #${number:04X}
stx.b $8D
jsr.w $1B4C
ldx.w #${op.pc&65535:04X}
stx.b $78
"""
        if menus:
            # One additional forced index on each of the loops. FF requests last row.
            for n in range(op.options,op.options+1+int(number in (0xA77,0xA8F))):
                for i in (*range(n),255):
                    asm = start+f"""lda.b #${n:02X}
sta.w $D3C1
lda.b #${i:02X}
sta.w $D3BF
jsr.w $2E73"""
                    yield asm,select(image,events,number,op.end+2*(i if i!=255 else n-1))
        else:
            flag,v = op.args
            for value in (0,15):
                if op.code==51:
                    first = v>>4<=value<=v&15
                else:
                    first = bool(value&v&15)!=bool(v&128)
                asm = start+f"""lda.b #${value if flag&1 else value<<4:02X}
sta.w ${0xF46A+flag//2:04X}
jsr.w ${'2F5F' if op.code==51 else '2FC1'}"""
                yield asm,select(image,events,number,op.end+(0 if first else 2))


def check(image,output,refresh=False):
    folder = output/"resources/events"
    field(image,folder,refresh)
    events = json.loads((output/"archive.json").read_text())["events"]
    ops,_,_ = directory(events,image)
    ranges(image,folder,events,refresh)
    counts = {}
    for name in ("choices","flags"):
        commands = list(cases(image,events,ops,name=="choices"))
        counts[name] = len(commands)
        for p in range(0,len(commands),256):
            batch = commands[p:p+256]
            inputs = [(SETUP+s,0x78,5) for s,_ in batch]
            result = execute(image,0xC0,inputs,folder/name/str(p),refresh)
            for i,(_,expected) in enumerate(batch):
                actual = result[i*5:i*5+5]
                require(actual==expected,f"VM {name}/{p+i} {actual.hex()} != {expected.hex()}")
    (folder/"report.json").write_text(json.dumps(counts,sort_keys=True)+"\n")
    print("PASS 3072 event ranges, menu slots including forced extra values and flag gates",counts)


def field(image,folder,refresh):
    from collections import defaultdict
    from tools.resources import story
    rows = defaultdict(list)
    for u in story.extract(image):
        rows[u.family].append(u)

    # A disabled screen, no live windows or actor, and no preset override.
    calls = []
    expected = bytearray()
    for u in rows["WindowPresets"]:
        code = SETUP+f"""stz.b $90
stz.w $D599
stz.w $D5A7
stz.w $D5E7
stz.w $D627
stz.w $D667
lda.b #$FF
sta.w $D519
lda.b #${u.slot:02X}
jsr.w $0F0E"""
        calls.append((code,0xD59F,6))
        expected.extend(u.fields[k] for k in ("left","top","frame_width","frame_height","tail","tail_position"))
    require(execute(image,0xC0,calls,folder/"windows",refresh)==expected,"Window descriptor selection")
    calls = []
    expected.clear()
    for u in rows["WindowColors"]:
        code = SETUP+f"""lda.b #$80
sta.l $002100
stz.b $82
lda.b #${u.slot:02X}
sta.w $D008
jsr.w $19D9"""
        calls.append((code,0x30002,30))
        expected.extend(u.pack(u.fields))
    calls.append((code,0x26000,2048))
    tiles = rows["WindowTiles"][0]
    expected.extend(tiles.pack(tiles.fields))
    require(execute(image,0xC0,calls,folder/"tiles",refresh)==expected,"Window graphics transfer")

    calls = []
    expected.clear()
    for i,value in enumerate(rows["TimedMapIndex"][0].fields["sequences"]):
        # RemoveFieldAction pulls the queued action offset, so push an internal return.
        code = SETUP+f"""stz.b $7D
ldy.w #$0000
lda.b #${i:02X}
sta.w $D6BE
lda.b #$FF
sta.w $D6BF
pea.w Done{i}-1
phy
jmp.w $C626
Done{i}:"""
        calls.append((code,0x7D,5))
        expected.extend(b"\1"+word(value["offset"])+b"\xfc\1")
    require(execute(image,0xC0,calls,folder/"sequences",refresh)==expected,"Timed directory")

    code = SETUP+"stz.w $EF00\njsr.w $EE52"
    state = execute(image,0xC0,[(code,0xF30E,0x7BB)],folder/"defaults",refresh)
    for name,units in rows.items():
        if name.startswith("Starting"):
            for u in units:
                p = u.start-0x3DEE00
                expected_value = u.pack(u.fields)
                if name=="StartingFlags" and u.slot==24:
                    expected_value = bytes([160|expected_value[0]&15])
                require(state[p:p+len(expected_value)]==expected_value,f"New game {u.key}")
    require(state[-128:]==image[0x2F0000:0x2F0080],"Additional initial state")

    calls = []
    expected.clear()
    for v in range(16):
        code = SETUP+f"""ldx.w #$007F
lda.b #${17*v:02X}
Flags{v}:
sta.w $F46A,x
dex
bpl Flags{v}
jsr.w $7B41
lda.w $3D84
sta.w $4F03"""
        chosen = [u.fields for u in rows["JournalRules"] if u.fields["minimum"]<=v<=u.fields["maximum"]]
        calls.append((code,0x4F03,1+2*len(chosen)))
        expected.append(len(chosen))
        for f in chosen:
            expected.extend([f["entry"],f["maximum"]-v])
    require(execute(image,0xC5,calls,folder/"journal",refresh)==expected,"Journal range tests")
    print("PASS windows, journal nibble ranges, new game state, timed sequence selection and field graphics")
