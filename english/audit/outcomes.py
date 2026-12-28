"""WLA calls into the actual battle routines on disposable cartridges."""
from collections import Counter
from pathlib import Path
from tempfile import TemporaryDirectory

from tools.resources import probe
from tools.review.edge_cases import BANK
from ..trials import OUT,play,encoded,carts,sha,require


def cases(stock):
    init=BANK+"""
    lda.w #$0900
    tcd
    lda.w #$2000
    sta.b $B6
    sta.b $B8
    lda.w #$2400
    sta.b $B0
    lda.w #$007E
    sta.b $B2
    lda.w #$2500
    sta.b $9E
    lda.w #$2600
    sta.b $A0
    """
    for hp,maximum,status in [(24,100,0),(25,100,0),(25,103,0),(25,104,0),
                              (99,100,8),(99,100,16),(99,100,32),(99,100,64)]:
        yield "critical HP",init+f"""
    lda.w #{hp}
    sta.w $2014
    lda.w #{maximum}
    sta.w $2016
    sep #$20
    lda.b #{status}
    sta.w $2005
    jsl.l $FEE532
    """,255*int(hp<maximum//4 or bool(status&56))
    for selector,target,effect in [(2,2,41),(2,3,41),(33,34,41),(33,34,40),(1,65,41)]:
        asm=init+f"""
    lda.w #27
    sta.b $E9
    sep #$20
    lda.b #{effect}
    sta.w $240A
    lda.b #{selector}
    sta.b $D9
    lda.b #{target}
    sta.w $2003
    jsl.l $FEDCA6
    """
        damage=9999 if effect==41 and (selector&target&224 or not (selector^target)&31)else 27
        for i in (0,1):
            yield "maximum",asm+f"lda.b ${233+i:02x}\n",damage>>(8*i)&255
    classes={}
    for index in range(256):
        selector=stock[0x3e2d00+6*index]
        classes.setdefault(selector,index)
    for selector,index in classes.items():
        for target in (0,selector,0xe0,17):
            match=selector!=255 and (selector&target&224 or selector&31 and not (selector^target)&31)
            yield "class bypass",init+f"""
    sep #$20
    stz.w $2408
    stz.w $2500
    lda.b #{index}
    sta.w $2509
    lda.b #{target}
    sta.w $2003
    jsr.w $B4C0
    """,0 if match else 255
    # C2:C730 indexes with the caller's actor pointer after PLX.
    # Keep the target constant while varying only the acting slot.
    for actor in range(0x2000,0x2500,128):
        for kind in range(10):
            base,full,_=stock[0x3e9798+3*kind:0x3e979b+3*kind]
            half=stock[0x3e979a+actor]
            stats=(13,24,17,21,15,12,9,32)
            def total(mask):
                return sum(v for i,v in enumerate(stats)if mask&(128>>i))
            threshold=base+total(full)+total(half)//2
            for die in sorted({1,threshold,threshold+1,100}):
                if not 1<=die<=100:
                    continue
                cursor=next(p for p in range(1024)if stock[0x17e63c+p]%100+1==die)
                asm=init+f"""
        lda.w #{actor}
        sta.b $B8
        lda.w #{cursor}
        sta.b $14
        stz.w $200E
        stz.w $2010
        sep #$20
        lda.b #{kind}
        sta.b $3E
        """
                for pos,value in zip([*range(30,37),98],stats):
                    asm+=f"lda.b #{value}\nsta.w ${0x2000+pos:04x}\n"
                yield "resistance",asm+"jsr.w $C705\n",255*int(die<=threshold)


def exercise():
    corpus=list(cases(carts()["japanese"]))
    expected=bytes(v for _,_,v in corpus)
    counts=Counter(kind for kind,_,_ in corpus)
    results={}
    for side,image in carts().items():
        receipts=[]
        for start in range(0,len(corpus),80):
            group=corpus[start:start+80]
            body="".join(f"rep #$30\n{asm}\nsta.w ${0x6000+i:04x}\n"
                         for i,(_,asm,_)in enumerate(group))
            body+="lda.b #$A7\nsta.w $60FF\n"
            source=probe.harness(0xc2,[(body,0x6000,len(group))])
            with TemporaryDirectory()as folder:
                core=probe.test_image(Path(folder),image[:0x400000],0xc2,source)
            reset=core[0xff00:0xff04]
            cart=bytearray(core+image[0x400000:])
            if len(image)>0x400000:
                cart[0x40ff00:0x40ff04]=reset
            replay=play(bytes(cart),16,{},[16])
            w=replay["ram"][16]
            require(w[0x60ff]==0xa7,"Probe did not finish")
            for j,(kind,_,v) in enumerate(group):
                require(w[0x6000+j]==v,f"{side} case {start+j} {kind} got {w[0x6000+j]} expected {v}")
            receipts.append(replay["cache"])
        results[side]=receipts
    (OUT/"outcomes.json").write_bytes(encoded(dict(cases=counts,expected=sha(expected),runs=results)))
    print("PASS isolated outcomes per build",dict(counts))


if __name__=="__main__":
    exercise()
