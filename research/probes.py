"""Terminate at the reader boundary in disposable WLA-DX/Mesen test copies."""
from tools.cartridge import sha
from tools import members
from tools.resources import layouts, map_checks, probe
from . import checked, require, write, OUT


def grids(image):
    cases, edits, expected = [], [], bytearray()
    for i, (w,h) in enumerate([(64,96), (96,96), (128,96)]):
        pos = 0x340000 + 256*i
        size = w*h
        record = dict(flags=[dict(mask=8,x=w-4,y=h-2,compact=True,size=[4,2])],
                      fill=0, alternate=7, start_skip=False,
                      runs=[dict(count=n,wide=True) for n in (w, size-w-1, 1)])
        raw = layouts.pack_cells(record,size)
        edits.extend((pos+j, image[pos+j], b) for j,b in enumerate(raw) if image[pos+j] != b)
        cases.append(map_checks.cell_case(pos,w,h))
        expected.extend(map_checks.grids(record,w,h))
    data = probe.execute(image,0xc1,cases,OUT/"grids",edits=edits)
    require(data == expected, "Terrain or flag mismatch")
    return dict(length=len(data), digest=sha(data))


def offers(image):
    # C5:A6C6 normally falls through into rendering. Stop before the UI.
    require(image[0x5a749] == 0x20, "Unexpected panel entry")
    pos = 0x3e97c8 + 36*10 + 4
    require(image[pos] == 89, "Unexpected offer")
    cases = []
    for mask in (0, 1, 2, 3):
        cases.append((f"""lda.w #$0600
tcd
sep #$20
lda.b #$7e
pha
plb
lda.b #$24
sta.b $01
ldx.w #$0000
stx.w $f4dc
stx.w $f4de
stx.w $f4e0
stx.w $f4e2
lda.b #${mask & 1:02x}
sta.w $f4e0
lda.b #${(mask & 2) << 6:02x}
sta.w $f4e1
jsr.w $a6c6""",0x4f75,10))
    result = {}
    for name, changes in (("control", []), ("substitution", [(pos,89,86)])):
        data = probe.execute(image,0xc5,cases,OUT/name,edits=[(0x5a749,0x20,0x60)]+changes)
        rows = [list(data[i:i+10].rstrip(b"\xff")) for i in range(0,40,10)]
        require(rows == [([204] if i&1 else []) + ([86] if i&2 and changes else [])
                         for i in range(4)], f"Unexpected unlock result {rows}")
        result[name] = rows
    return result


def growth(image):
    """Check the stock reserve-level helper after resetting the world clock."""
    cases, expected = [], []
    row = members.template(image, 0)
    member = members.initialize(bytes(128), 0, row, 0)
    for previous in (0, 1, 16, 128, 255):
        packed = members.pack(member, bytes(48), previous)
        restored = members.restore(packed, row, 0)
        expected.append(restored[37])
        cases.append((f"""lda.w #$0600
tcd
lda.w #$f561
sta.b $75
sep #$20
lda.b #$7e
sta.b $77
pha
plb
stz.w $f532
lda.b #${previous:02x}
sta.w $f58a
lda.b #${member[37]:02x}
jsr.w $ec73
sta.w $4400""", 0x4400, 1))
    data = probe.execute(image, 0xc5, cases, OUT/"growth")
    require(list(data) == expected and expected[1] == expected[0]+15, "Reserve wrap changed")
    return expected


def main():
    image = checked("build/rs3.sfc").read_bytes()
    data = dict(terrain=grids(image), shop=offers(image), growth=growth(image))
    write("native", data)
    print(data)


if __name__ == "__main__":
    main()
