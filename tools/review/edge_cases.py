"""Bounded JP edge cases. Snapshots come only from disposable Mesen cartridges."""
from ..cartridge import require
from ..resources.probe import execute

BANK = """
    sep #$20
    lda.b #$7E
    pha
    plb
    rep #$30
"""


def paired(root, image, bank, cases, edits=(), label="", origin=None):
    results = [execute(cart, bank, cases, root/"phase6"/f"edge{bank:X}{label}"/side, edits=edits, origin=origin)
               for side, cart in (("original",image),("rebuilt",(root/"rs3.sfc").read_bytes()))]
    require(results[0]==results[1], f"Paired {bank:X} snapshots disagree")
    return results[0]


def field_cases(output, image):
    # Distinct sentinels for actor zero, same-bank wrap and true indexed crossing.
    origin = BANK+"""
    stz.b $78
    stz.w $D597
    stz.b $7B
    lda.w #$1111
    sta.w $D9AA
    lda.w #$2222
    sta.w $196A
    lda.w #$CAFE
    sta.l $7F196A
    lda.w #$5432
    sta.l $7F196C
    lda.w #$00FF
    sta.w $D519
    sep #$20
    jsr.w $20AD
    php
    pla
    sta.w $D599
    stx.w $D59A
    lda.w $D519
    sta.w $D59C
    lda.w $D51A
    sta.w $D59D
    """
    # An eighth insertion places the end marker in the oldest actor byte.
    actions = BANK+"stz.w $D6BB\n"
    for i in range(8):
        actions += f"""
    ldy.w #${i*64:04X}
    sep #$20
    lda.b #${0x70+i:02X}
    sta.w $D6BA
    rep #$20
    lda.w #${0x1201+256*i:04X}
    jsr.w $AF91
    """
    shift = BANK+"""
    sep #$20
    ldy.w #$0000
    jsr.w $B030
    """
    cases = [(origin,0xD593,11),(actions,0xD6BB,34),(shift,0xD6BB,34)]
    snap = paired(output,image,0xC0,cases)
    check_field(snap)


def check_field(snap):
    require(snap[:11] == bytes.fromhex("fe ca 32 54 00 00 25 c0 3f 00 ff"),
            "Actor FF effective address, width, flags or replacement changed")
    commands = bytes(x for i in range(8) for x in (1,0x12+i))
    metadata = bytes(x for i in range(8) for x in (i or 255,0x70+i))
    require(snap[11:45] == bytes([16,0])+commands+metadata and
            snap[45:] == bytes([14,0])+commands[2:]+metadata[:2]+metadata,
            "Action terminator or metadata moved")


def menu_cases(output, image):
    cases = [(BANK+"""
    sep #$20
    lda.b #$00
    jsr.w $AEB3
    sta.b $39
    """,0x38,2)]
    for selector in (0xAB,0x01,0xFF):
        cases.append((BANK+f"""
    stz.b $01
    lda.w #${selector:04X}
    jsr.w $55DD
    php
    rep #$20
    sta.b $50
    sep #$20
    pla
    sta.b $52
    """,0x50,3))
    cases.append((BANK+"""
    ldx.w #$000C
    ZeroHero:
    stz.w $F025,x
    dex
    bpl ZeroHero
    sep #$20
    lda.b #$08
    sta.w $F309
    jsr.w $9645
    """,0xF025,12))
    # Stop before the first preview text setup after the proficiency and school loops.
    snap = paired(output,image,0xC5,cases,[(0x596E0,0xA9,0x60)])
    require(snap[:2]==bytes([48,image[0x3E9E90]]) and 0 not in image[0x3E9DCE:0x3E9E8E:4],
            "Recipe miss didn't read into encounter unlocks")
    require(snap[2:4]==image[0x3E9CA7:0x3E9CA9] and snap[8:10]==bytes(2)
            and [snap[i]&32 for i in (4,7,10)]==[0,32,0], "SpellPrice widths")
    require(snap[11:]==bytes(11)+b"\x01", "Specialty 8 must increment F030")


def shops(output, image):
    # End the harness just before the first drawing call. No text or PPU state required.
    products = list(image[0x3E9DCE:0x3E9E8E:4])
    cases, expected, missing = [], bytearray(), set()
    for shop in range(32,40):
        base = 0x3E97C8+shop*10
        for mask in (bytes(7),bytes(6)+b"\x80",b"\xff"*6+b"\x00",b"\xff"*7,b"\xaa"*7):
            flags = "\n".join(f"lda.b #${v:02X}\nsta.w ${0xF4DC+i:04X}" for i,v in enumerate(mask))
            cases.append((BANK+f"""
    sep #$20
    {flags}
    lda.b #${shop:02X}
    sta.b $01
    jsr.w $A6C6
    """,0x4F74,11))
            enabled = bytearray()
            for i,v in enumerate(image[base:base+10]):
                j = products.index(v) if v in products else 48
                if j==48 and v!=255:
                    missing.add((shop,i))
                if mask[j//8] & (128>>(j%8)):
                    enabled.append(v)
            expected.extend(bytes([shop-31])+enabled.ljust(10,b"\xff"))
    snap = paired(output,image,0xC5,cases,[(0x5A749,0x20,0x60)],"stock")
    require(snap==expected and len(missing)==25, "Recipe bit selection or offer compaction changed")
