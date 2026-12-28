"""Compare the native battle display builders with decoded private pixel data."""
from copy import deepcopy
import json

from ..cartridge import require, sha
from . import pictures
from .probe import execute
from .runtime import differences
from .tiles import planar, vram


def page_bytes(fields):
    return b"".join(vram(planar(t,fields["planes"]),4) for t in fields["tiles"])


def page_case(i):
    setup = f"""stz.w $0D64
sep #$20
lda.b #$7E
pha
plb
lda.b #${i:02X}
sta.w $0D66
jsr.w ${0xA9F4 if i<64 else 0xAA60:04X}"""
    return setup,0x9600,1024


def effect_pages(image, folder, refresh=False):
    units = list(pictures.pages(image))[1:]
    expected = b"".join(page_bytes(u.fields) for u in units)
    result = execute(image,0xC1,[page_case(i) for i in range(256)],folder/"pages",refresh)
    require(expected==result, "Effect page mismatch")
    # Change one bit in a nonzero literal, preserving all run boundaries.
    u = units[0x5D]
    fields = deepcopy(u.fields)
    cursor = u.start
    while image[cursor]==0:
        cursor += 2
    raw = planar(fields["tiles"][0],fields["planes"])
    require(any(raw), "Test tile blank")
    n = next(i for i,b in enumerate(raw) if b)
    bit = 1 if raw[n]!=1 else 2
    y,x = n%8, 8-bit.bit_length()
    row = list(fields["tiles"][0][y])
    row[x] = str(int(row[x])^(1<<(n//8)))
    fields["tiles"][0][y] = "".join(row)
    changes, _ = differences(image,u,fields,[cursor])
    changed = execute(image,0xC1,[page_case(u.slot)],folder/"pixel",refresh,changes)
    require(changed==page_bytes(fields) and sum(a!=b for a,b in zip(changed,page_bytes(u.fields)))==1,
            "Edited effect output mismatch")
    return dict(pages=len(units),sha256=sha(result),edit=u.key,rollback=sha(image))


def tile_offset(width, x, y):
    block = y//4*width + x//4
    return 0x76 + (block//4*64+block%4*4+y%4*16+x%4)*32


def compose(image, units, i):
    """Independent C1:1D94 model. Preserve the native 20-byte selector overread."""
    data = bytearray(0x2876)
    width,height = units["EnemyDimensions",0]["blocks"][i] if i!=0x12B else (3,5)
    data[:2] = bytes([width,height])
    row = units["EnemyComposition",i]
    data[0x16:0x36] = image[0x1D400+32*i:0x1D420+32*i]
    if row["colors"] is not None:
        colors = row["colors"]
        start = 0x26E802+int.from_bytes(image[0x26FF00+2*colors["layout"]:0x26FF02+2*colors["layout"]],"little")
        data[2:22] = image[start:start+20]
        start = 0x1FC00+64*colors["pair"]
        data[0x36:0x76] = image[start:start+64]
    for layer, source in [(row,"EnemyBases")]+[(item,"EnemyOverlays") for item in row["overlays"]]:
        record = units[source, layer["layer"]]
        for j, tile in enumerate(record["tiles"]):
            if tile is None:
                continue
            y,x = divmod(j,record["width"])
            if layer.get("mirror"):
                x = record["width"]-x-1
                tile = [line[::-1] for line in tile]
            p = tile_offset(width,layer["x"]+x,layer["y"]+y)
            require(p+32<=len(data), f"Enemy tile outside buffer {i}")
            data[p:p+32] = vram(planar(tile,4),4)
    for cell in row["clear"]:
        p = tile_offset(width,cell["x"],cell["y"])
        require(p+32<=len(data), "Enemy hole outside buffer")
        data[p:p+32] = bytes(32)
    return bytes(data)


def portrait_case(i):
    setup = f"""sep #$20
lda.b #$7E
pha
plb
rep #$20
lda.w #${i:04X}
sta.w $0F00
lda.w #$3000
sta.w $0F02
sep #$20
jsr.w $1D94"""
    return setup,0x3000,0x2876


def check(image, output, refresh=False):
    folder = output/"resources/pictures"
    pages = effect_pages(image,folder,refresh)
    units = {(u.family,u.slot):u.fields for u in pictures.enemies(image)}
    cases = [portrait_case(i) for i in range(320)]
    expected = b"".join(compose(image,units,i) for i in range(320))
    actual = execute(image,0xC1,cases,folder/"enemies",refresh)
    if expected!=actual:
        k = next(j for j,(a,b) in enumerate(zip(expected,actual)) if a!=b)
        raise ValueError(f"Enemy {k//0x2876} output {k%0x2876:04X}: {expected[k]} vs {actual[k]}")
    report = dict(effects=pages,pictures=dict(images=len(cases),sha256=sha(actual)))
    (folder/"report.json").write_text(json.dumps(report,sort_keys=True,indent=2)+"\n")
    print("PASS 256 native effect pages, one pixel edit and 320 enemy composites")


def pose_case(actor, offset, group, animation, pattern, page):
    from .actors import sprite_source
    bank,src = divmod(sprite_source(actor),65536)
    asm = f"""lda.w #${offset:04X}
sta.b $90
lda.w #${src:04X}
sta.b $A5
lda.w #${256*animation+group:04X}
sta.b $8D
lda.w #$1400
sta.b $10
lda.w #$6000
sta.b $AE
sep #$20
lda.b #$7E
pha
plb
lda.b #$E1
sta.b $92
lda.b #${bank+192:02X}
sta.b $A7
jsl.l $FF2AEC"""
    expected = bytearray()
    for y,row in enumerate(pattern):
        for x,v in enumerate(row):
            if v=="skip":
                continue
            address = 0x7EE2B6 if v=="blank" else ((bank+192)<<16) | ((src+32*(128*page+v))&65535)
            expected.append(32)
            expected.extend((0x6000+256*y+16*x).to_bytes(2,"little"))
            expected.extend(address.to_bytes(3,"little"))
    expected.append(0)
    return (asm,0x1400,len(expected)),bytes(expected)


def check_actors(image, output, refresh=False):
    from .actors import extract
    folder = output/"resources/actors"
    data = {(u.family,u.slot):u.fields for u in extract(image)}
    layouts = data["FieldLayouts",0]["layouts"]
    frames = set()
    tests = []
    for i,a in enumerate(data["FieldActors",0]["actors"]):
        offset = layouts[a["layout"]]["pose"]
        pose = data["FieldPoses",offset]
        base = pose["directory"]
        # Test the last-frame clamp for every binding, plus each distinct frame.
        for g,sequence in enumerate(pose["sequences"]):
            for j in [*range(len(sequence)),255]:
                key = sequence[min(j,len(sequence)-1)]
                if (base,key) in frames and not (g==0 and j==255):
                    continue
                frames.add((base,key))
                f = data["FieldFrames",base]["frames"][key]
                rows = data["FieldPatterns",f["pattern"]]["rows"]
                tests.append(pose_case(a,offset,g,j,rows,f["tile_page"]))
    require(len(frames)==502 and len(tests)==755, "Missing field pose coverage")
    for index in range(0,len(tests),180):
        cases,expected = zip(*tests[index:index+180])
        actual = execute(image,0xC3,cases,folder/f"group{index}",refresh)
        require(actual==b"".join(expected), f"Frame queue mismatch at batch {index}")

    cases,expected = [],[]
    for i in range(26):
        setup = f"""sep #$20
lda.b #$7E
pha
plb
lda.b #${i:02X}
sta.w $114B
lda.b #$DA
sta.w $114C
stz.w $113E
stz.w $1149
rep #$20
stz.w $114D
ldy.w #$0000
sep #$20
jsr.w $2C35"""
        cases.append((setup,0x6600,0x680))
        tiles = data["PartyPoses",i]["tiles"]
        expected.append(b"".join(bytes(32) if t is None else image[0x1A0000+t["tile"]*32:0x1A0020+t["tile"]*32]
                                 for t in tiles))
    actual = execute(image,0xC1,cases,folder/"party",refresh)
    for i,block in enumerate(expected):
        p = i*0x680
        require(b"".join(actual[p+j*512:p+j*512+128] for j in range(4))==block, f"Party pose {i}")
    report = dict(frames=len(frames), clamp=253, queue_bytes=sum(len(t[1]) for t in tests), party=len(cases))
    (folder/"report.json").write_text(json.dumps(report,sort_keys=True,indent=2)+"\n")
    print("PASS all 502 frame queues, 253 clamps and 26 upright battle poses")
