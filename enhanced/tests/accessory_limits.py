"""Exercise each accessory count writer with a real eight, nine and adjacent IDs."""
from .accessories import assign, combat
from .availability import bag
from .media import require, word
from .readers import readers


def camp():
    w = bytearray(131072)
    w[0xf36a:0xf46a] = bytes([101])*256
    w[0xf32a:0xf36a] = bag([(246,5),(246,6),(247,10),(248,8),(249,9),(245,98),(254,99)])
    code = """jsr.w $79c6
jsr.w $60d9
lda.b #1
sta.b $08
"""
    for i,k in enumerate((248,249,245,254)):
        code += assign(0x606,[k])+f"jsr.w $6060\nsta.w {0x3010+i}\n"
        code += assign(0xf36a+k,[8 if k==248 else 9 if k==249 else 98 if k==245 else 99])
        code += f"jsr.w $79fe\nsta.w {0x3020+i}\n"
    b = readers(w,0xc5,code)
    expected = bytes(9 if 8<=i<=223 or 246<=i<=249 or i==255 else 99 for i in range(256))
    require(b[0xf36a:0xf46a]==expected and b[0xf32a:0xf36a]==bag([
            (246,9),(247,9),(248,9),(249,9),(245,99),(254,99)]) and
            b[0x3010:0x3014]==b[0x3020:0x3024]==bytes([0,1,0,1]),"Count/overflow mismatch")


def field(n):
    w = bytearray(131072)
    w[0xf32a:0xf36a] = bag([(246,n),(247,n),(248,n)])
    w[0xf460] = 1
    w[0xf319] = 1
    w[0xf047:0xf04f] = bytes([255]*7+[247])
    # RTS replaces only the script dispatch after the tested operation.
    # Take one from storage. Unequip the member. Add at the event grant
    # limit site. Exercise both types of forced storage grant with overflow.
    code = """jsr.w $2a94
ldx.w #$3100
stx.b $78
lda.b #$7e
sta.b $7a
stz.w $3101
jsr.w $2c9f
ldx.w #$3100
stx.b $78
lda.b #248
sta.b $8d
ldx.w #4
jsr.w $2e50
sep #$20
lda.b #10
sta.b $8d
lda.b #248
jsr.w $2a76
lda.b #249
sta.w $ef00
lda.b #20
sta.w $ef01
jsr.w $2d37"""
    b = readers(w,0xc0,code,origin=0x6800,
                edits=((0xc01c7a,b"\xc2",b"\x60"),(0xc02e8c,b"\xe6",b"\x60")))
    full = n==9
    require(b[0xf32a:0xf330:2]==bytes([246,247,248]) and b[0xf32b:0xf330:2]==bytes([9])*3 and
            b[0xf04e]==255 and b[0xf460:0xf464]==bytes([full,full,9,9]) and
            word(b,0x678)==0x3100+4*full,f"Event copy {n}: {b[0xf460:0xf464].hex()}")
    b = combat(assign(0xf32a,[249,n])+assign(0x946,[249])+"jsl.l $feebe4\nsta.w $3010")
    require(b[0xf32b]==9 and b[0x3010]==255*full,"Battle item limit")


if __name__=="__main__":
    camp()
    for n in (8,9):
        field(n)
    print("PASS 256 storage limits, overflow, member removal, event and battle grants")
