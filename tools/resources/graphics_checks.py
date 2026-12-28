"""Exercise the two independent 4bpp readers and observe WRAM, VRAM and CGRAM."""
from copy import deepcopy
import json

from ..cartridge import BASE, require
from . import background, colors
from .packing import word
from .probe import execute
from .runtime import differences

BLANK = """sep #$20
lda.b #$80
sta.l $002100
lda.b #$7E
pha
plb
stz.b $82
tdc
"""


def check(image, output, refresh=False):
    folder = output/"resources/graphics"
    units = {(u.family,u.slot):u for m in (background,colors) for u in m.extract(image)}
    tests = []

    def run(name, edits=()):
        cases, results = zip(*tests)
        actual = execute(image,0xC1,cases,folder/name,refresh,edits)
        for case, result in zip(cases,results):
            if actual[:len(result)]!=result:
                i = next(i for i,(x,y) in enumerate(zip(actual,result)) if x!=y)
                raise ValueError(f"{name} {case} +{i:04X} expected {result[i]:02X} got {actual[i]:02X}")
            actual = actual[len(result):]
        tests.clear()

    native = {}
    for (family,i),unit in units.items():
        if family in ("FieldPages","BackdropPages","ThirdPages"):
            native[family,i] = colors.pack_tiles(dict(tiles=unit.fields["tiles"]),128,2 if family=="ThirdPages" else 4)
    for i in (0,1,0x30,0x50,0x71):
        ids = units["FieldPageSets",i].fields["pages"]
        tests.append(((BLANK+f"lda.b #${i:02X}\njsl.l $FF0660",0x20000,0x5000),
                      b"".join(native["FieldPages",k] for k in ids)))
    for i in range(224,232):
        tests.append(((BLANK+f"lda.b #${i:02X}\njsl.l $FF06A8",0x26000,2048),native["ThirdPages",i]))
    run("vram")

    for (family,i),data in native.items():
        if family=="ThirdPages":
            continue
        address = BASE+units[family,i].start
        setup = BLANK+f"""ldx.w #${address&65535:04X}
stx.w $1047
lda.b #${address>>16:02X}
sta.w $1049
jsr.w $0B1D"""
        tests.append(((setup,0x8200,4096),data))
    run("planes")
    for i in range(53):
        cells = units["BackdropMaps",i].fields["rows"]
        expected = b"".join(word(c["tile"]|c["palette"]<<10|c["h"]<<14|c["v"]<<15)
                           for row in cells for c in row)
        setup = BLANK+f"""ldx.w #$2A00
stx.w $0D64
lda.b #${i:02X}
jsr.w $0C63"""
        tests.append(((setup,0x2A00,2048),expected))
    run("maps")

    for layout, sets in enumerate(((4,5,7,9),(1,2,3,8),(14,20,23,24))):
        for i in sets:
            ids = colors.field_rows(layout,units["FieldColorSets",i].fields)
            palette = [units["FieldPalettes",k] for k in ids]
            setup = BLANK+f"""lda.b #${layout:02X}
sta.w $D2D8
lda.b #${i:02X}
jsl.l $FF0664"""
            tests.append(((setup,0x30020,224),b"".join(u.pack(u.fields) for u in palette)))
    run("cgram")
    u = palette[0]
    fields = deepcopy(u.fields)
    fields["rgb5"][1][0] ^= 1
    edits,digest = differences(image,u,fields,[u.start+2])
    expected = b"".join(v.pack(fields if v is u else v.fields) for v in palette)
    tests.append(((setup,0x30020,224),expected))
    run("edit",edits)
    report = dict(planes=232, maps=53, vram_sets=5, third=8, cgram_sets=12, edited=u.key, variant=digest)
    (folder/"report.json").write_text(json.dumps(report,sort_keys=True,indent=2)+"\n")
    print("PASS 232 plane sources, 53 battle maps, five VRAM sets, eight BG3 pages and 12 CGRAM sets with edit")
