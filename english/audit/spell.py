"""Probe both late Magnolia exits and the actual Caraway instruction stream."""
from pathlib import Path
from tempfile import TemporaryDirectory
from tools.resources import probe
from tools.review.edge_cases import BANK
from ..trials import OUT,play,encoded,carts,sha,require


def check(image,bank,width,key):
    # Use a fresh native reset test with the same bank, D and specific
    # underlay state, ending at the first instruction following CMP #$04A0.
    body=BANK+f"""
    lda.w #$0900
    tcd
    lda.w #${key:04X}
    sta.b $AA
    lda.w #5
    sta.b $80
    lda.w #$0604
    sta.b $7E
    lda.w #$1579
    sta.b $9E
    lda.w #$1B15
    sta.w $1672
    lda.w #$2480
    sta.b $B8
    lda.w #$C0BF
    sta.w $14E2
    lda.w #{bank}
    sta.b $AC
    lda.w #{width}
    sta.b $4B
    stz.b $F0
    jml.l $5BF480
    """
    source=probe.harness(0xc2,[(body,0x9f0,1)])
    with TemporaryDirectory() as folder:
        cpu=probe.test_image(Path(folder),image[:0x400000],0xc2,source)
    cart=bytearray(cpu+image[0x400000:])
    cart[0x40ff00:0x40ff04]=cpu[0xff00:0xff04]
    require(cart[0x6a9000:0x6a9007]==bytes.fromhex("a5 aa c9 a0 04 f0 10"),"Underlay reader")
    # At A16, BEQ at 9005 falls through (none of the IDs equal 04A0).
    # At A8, 04 F0 has already executed as TSB $F0. In both cases the
    # next instruction starts at 9006 or 9007, respectively. Sample P
    # separately on entry so neither trap can change the measured width.
    prefix=cart[0x6a9000:0x6a9010]
    logs=[]
    for step in range(2):
        pos=0x6a9000 if not step else (0x6a9006 if logs[0][0] else 0x6a9007)
        cart[0x6a9000:0x6a9010]=prefix
        trap=bytes.fromhex("08 e2 20 68 8d 00 60 a9 5a 8d 01 60 80 fe")
        cart[pos:pos+len(trap)]=trap
        replay=play(bytes(cart),10,{},[10])
        ram=replay["ram"][10]
        require(ram[0x6001]==90,"Missing underlay return")
        logs.append([ram[0x6000]&32,ram[0x9f0],replay["cache"]])
    return logs


def run():
    rows={}
    for side,image in carts().items():
        if side=="japanese":
            continue
        for bank,width,key in ((252,10,0x2f40),(253,9,0x2f40),(253,10,0x2f41)):
            records=check(image,bank,width,key)
            fault=side=="blackberry" and key==0x2f40
            require([r[:2]for r in records]==([[32,0],[32,64]] if fault else [[0,0],[0,0]]),
                    "Unexpected spell accumulator or scratch write")
            label=f"{side}-{bank}-{width}-{key}"
            print(label,[r[:2]for r in records])
            rows[label]=records
    (OUT/"spell.json").write_bytes(encoded(rows))


if __name__=="__main__":
    run()
