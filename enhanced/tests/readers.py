"""Run native consumers against cold-reloaded Enhanced state on disposable media."""
from pathlib import Path
from tempfile import TemporaryDirectory

from tools.resources import probe
from .media import TEST, cold, fixture, play, require
from .probe import image
from .cycles import CASH


def readers(w,bank,code,*,origin=None,edits=(),raw_base=None):
    # Reuse the project's private WLA reset harness, retaining the upper 4 MiB,
    # ExHiROM reset mirror and actual bank 4D implementation. Supply a copy
    # of the post-Continue party data. Finish at a sentinel, before rendering.
    base = image() if raw_base is None else raw_base
    raw = bytearray(base)
    origin = origin if origin is not None else {0xc2:0x6800,0xc4:0x1800,0xc5:0}[bank]
    head = """lda.w #$0aff
ldx.w #$0000
ldy.w #$f000
mvn $c1,$7e
lda.w #$0600
tcd
sep #$20
"""
    end = """
rep #$30
lda.w #$7305
sta.w $3000"""
    source = probe.harness(bank,[(head+code+end,0x3000,2)],origin)
    with TemporaryDirectory() as tmp:
        raw[:0x400000] = probe.test_image(Path(tmp),base[:0x400000],bank,source,origin)
    raw[0x40ff00:0x40ff04] = raw[0xff00:0xff04]
    raw[0x10000:0x10b00] = w[0xf000:0xfb00]
    if bank==0xc5:
        require(raw[0x5bd93]==0xe2,"Army renderer boundary")
        raw[0x5bd93] = 0x60
    for pc,old,new in edits:
        p = pc&0x3fffff
        require(len(new)==len(old) and raw[p:p+len(old)]==old,f"Unexpected test boundary {pc:x}")
        raw[p:p+len(old)] = new
    out = play(6,{},[6],raw=bytes(raw))["ram"][6]
    require(out[0x3000:0x3002]==bytes.fromhex("0573"),f"Reader did not finish {bank:x}")
    return out


def trade(w,plus):
    # Start the venture with request 1, including the displaced block move,
    # then run BuildTradeTactics. An ordinary game gets unmodified defaults.
    state = readers(w,0xc4,f"""lda.b #{2 if plus else 0}
sta.w $1f93
lda.b #1
sta.w $1316
jsr.w $bbd9
jsr.w $0d7b""")
    expected = bytearray(image()[0x2f2fc0:0x2f3040])
    if plus:
        expected[66:72] = CASH
        expected[84:87] = bytes.fromhex("ff fd 03")
    require(state[0xfa49:0xfac9]==expected and state[0xf54e:0xf550]==bytes([1,0]),
            "Trade initialization")
    ids = bytes(i for i in range(18) if plus and i!=9)
    require(state[0xb1f]==len(ids) and state[0x1150:0x1150+len(ids)]==ids,"Negotiations")


def battle(w):
    # Native battle action 20 maps to bit 0, 21 to bit 1, 4C to 39.
    # For evasions execute the bit lookup inside CanLearnEvasion, with
    # its actual scratch addresses and the otherwise-identical input.
    code = """lda.b #6
sta.w $f319
stz.w $f4a2
jsr.w $e517
"""
    for i,k in enumerate((0x20,0x21,0x4c,0xd8,0xd9,0xdf)):
        code += f"lda.b #${k:02x}\nsta.b $42\n"
        if i<3:
            code += "jsr.w $50b9\n"
        else:
            code += """sta.b $bf
ldx.w #$f50a
stx.b $b3
lda.b #$7e
sta.b $b5
jsr.w $02fd
"""
        code += f"php\npla\nand.b #2\nsta.w ${0x3020+i:04x}\n"
    state = readers(w,0xc2,code)
    require(state[0x144b:0x144d]==b"\xff\xe0" and
            state[0x3020:0x3026]==bytes([0,2,0,0,2,0]),f"Battle flags {state[0x3020:0x3026].hex()}")


def camp(w):
    # The two gather routines call the renderer at BD93. Replace only
    # that destination with RTS in the disposable harness.
    code = """jsr.w $79c6
jsr.w $a351
jsr.w $bcce
rep #$30
lda.w #50
ldx.w #$4f04
ldy.w #$3100
mvn $7e,$7e
jsr.w $bd3a"""
    state = readers(w,0xc5,code)
    orders = bytes(i for i in image()[0x2fd7c9:0x2fd7f9] if i not in w[0xfaf0:0xfaf6])
    forms = bytes(i for i in range(16) if i not in w[0xfaee:0xfaf0])
    for p,ids in ((0x3100,orders),(0x4f04,forms)):
        require(state[p]==len(ids) and state[p+1:p+1+len(ids)]==ids,"Army list")
    stacks = bytes(v for i,n in enumerate(w[0xf36a:0xf469]) if n for v in (i,n))
    require(state[0x43de]==len(stacks)//2 and state[0x43df:0x43df+len(stacks)]==stacks,
            "Storage reader or native clamp")


def main():
    w = cold((TEST/"carried").read_bytes(),2,1)
    trade(cold(fixture(2),2),False)
    trade(w,True)
    battle(w)
    camp(w)
    print("PASS native Trade startup, negotiations, battle knowledge, army lists, storage rows")


if __name__=="__main__":
    main()
