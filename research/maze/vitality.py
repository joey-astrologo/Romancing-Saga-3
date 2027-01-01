"""8H4a. Battle arithmetic on disposable reset harnesses only."""
from enhanced.tests.readers import readers
from research import require
from .trials import word

LIMIT = 65535
TEMPLATE = 0xfe3f8b + 25*12 + 4
# C2:A444, immediately after CLC / ADC battleDamage. On carry reload max.
# Otherwise CMP max / BCC store. Equality now falls through the max load.
# Same length, no extra storage, original epilogue. Linked only in the private summit.
GUARD = (0xc2a444, bytes.fromhex("c58af0049002"), bytes.fromhex("b004c58a9002"))
# Expand the original FE row with neutral progression and lead multiplier.
# Do not rely on power-on values, which can saturate even a normal enemy.
INIT = """rep #$30
lda.w #$0900
tcd
ldx.w #$2000
stx.b $b8
lda.w #12
sta.w $2000
stz.b $14
stz.b $03
sep #$20
lda.b #1
sta.b $34
sta.b $2d
sta.w $1422
stz.b $1b
stz.b $23
stz.b $4a
jsr.w $055f
jsr.w $19bd
stz.w $141a
stz.w $141d
ldx.w #0
stx.w $143e
stz.b $1c
stz.b $27
ldx.w #$2600
stx.b $a0
ldx.w #$2700
stx.b $9e
ldx.w #31
ZeroResults:
    stz.w $2600,x
    stz.w $2700,x
    stz.w $2280,x
    dex
    bpl ZeroResults
ldx.w #$2000
stx.b $b6
stx.b $b8
"""
# ResolveDrain's successful transfer after hit, formula and guard resolution.
# Damage a separate healthy target, advance the result, heal the attacker.
DRAIN = """ldx.w #$2280
stx.b $b6
ldx.w #900
stx.w $2294
stx.w $2296
lda.b #10
sta.w $2298
jsr.w $9a53
ldx.w #$260e
stx.b $a0
jsr.w $a3ef
"""
# Six full hits, a penultimate hit to one HP and the final point.
LOSSES = (9999,)*6+(5540,1)
SEQUENCE = "".join(f"""ldx.w #{loss}
stx.b $e9
jsr.w $9a53
ldx.w $2014
stx.w {0x3040+2*i}
""" for i,loss in enumerate(LOSSES))+"jsr.w $9d8a"
OPS = dict(sequence=SEQUENCE,load="", hit="jsr.w $9a53", heal="jsr.w $a40e", drain=DRAIN,
           critical="jsl.l $fee532\nsta.w $3020",
           poison="jsr.w $d72e\njsr.w $9a53",
           regen="jsr.w $d778\nldx.b $e9\nstx.w $3020\njsr.w $a40e",
           cut="lda.b $e9\nsta.w $141d\njsr.w $126f")


def exercise(raw,op,hp,amount=0,*,guard=True,maximum=LIMIT):
    require(0<hp<=maximum<=LIMIT and 0<=amount<=LIMIT,"Invalid battle fixture")
    setup = "" if op in ("load","sequence") else f"ldx.w #{hp}\nstx.w $2014\n"
    code = INIT+setup+f"ldx.w #{amount}\nstx.b $e9\n"+OPS[op]
    changes = [(TEMPLATE,(14662).to_bytes(2,"little"),maximum.to_bytes(2,"little"))]
    if guard:
        require(raw[0x2a441:0x2a444]==bytes.fromhex("1865e9") and
                raw[0x2a44a:0x2a44e]==bytes.fromhex("a58a91b6"),"Healing site changed")
        changes.append(GUARD)
    w = readers(bytes(131072),0xc2,code,origin=0x3000,raw_base=raw,edits=changes)
    require(word(w,0x2016)==maximum and word(w,0x2000)==12,f"Incorrect loaded actor {w[0x2000:0x2020].hex()}")
    result = dict(op=op,start=hp,maximum=maximum,request=amount,guard=guard,
                  hp=word(w,0x2014),lp=w[0x2018],removed=bool(w[0x2007]&128))
    if op in ("heal","hit","drain","regen","poison"):
        result["logged"] = word(w,0x261a if op=="drain" else 0x260c)
    if op=="drain":
        require(word(w,0x9b6)==0x2280 and word(w,0x2294)==900-amount and
                word(w,0x260c)==amount,"Drain damaged the wrong target")
        result["target"] = word(w,0x2294)
    if op=="critical":
        result["critical"] = w[0x3020]
    if op=="regen":
        result["computed"] = word(w,0x3020)
    if op=="sequence":
        result["health"] = [word(w,0x3040+2*i) for i in range(len(LOSSES))]
        result["outcome"] = list(w[0x950:0x952])
        require(result["health"]==[LIMIT-sum(LOSSES[:i+1]) for i in range(len(LOSSES))]
                and result["outcome"]==[0,2] and w[0x91b]&1,"Victory did not resolve")
    return result


def check(raw,tables):
    exact = tables["monster_base_data"][12][7]
    require(exact==66666,"Yama reference changed")
    cases = []
    def test(op,hp,amount,want,**kw):
        r = exercise(raw,op,hp,amount,**kw)
        ko = op in ("hit","sequence") and want==0
        require((r["hp"],r["removed"],r["lp"])==(want,ko,int(not ko)),str(r))
        if op in ("hit","heal","drain"):
            require(r["logged"]==(amount if op=="hit" else min(999,amount)),str(r))
        cases.append(r)
        return r

    test("load",14662,0,14662,guard=False,maximum=14662)
    test("load",LIMIT,0,LIMIT)
    test("sequence",LIMIT,0,0)
    for hp,loss in ((LIMIT,0),(LIMIT,1),(LIMIT,9999),(32769,1),(32768,1),
                    (32767,1),(1131,1130),(1,1),(10,11),(LIMIT,LIMIT)):
        test("hit",hp,loss,max(0,hp-loss))
    for op,amount in (("heal",1),("drain",250)):
        test(op,LIMIT,amount,amount-1,guard=False)
        for hp in (LIMIT,LIMIT-amount+1,LIMIT-amount,32767,1):
            test(op,hp,amount,min(LIMIT,hp+amount))
    for hp,amount,maximum in ((64536,999,LIMIT),(64537,999,LIMIT),(65000,LIMIT,LIMIT),
                              (60000,0,LIMIT),(14662,999,14662),(14000,662,14662),
                              (14000,100,14662),(65500,100,65510)):
        test("heal",hp,amount,min(maximum,hp+min(999,amount)),maximum=maximum)
    for hp in (LIMIT,32768,16384,16383,16382,1):
        r = test("critical",hp,0,hp)
        require(r["critical"]==255*(hp<LIMIT//4),str(r))
    test("poison",LIMIT,0,LIMIT-999)
    require(test("regen",65000,0,LIMIT)["computed"]==6553,"Passive recovery")
    for percent in (0,1,10,50):
        test("cut",LIMIT,percent,LIMIT-((LIMIT*percent)&65535)//100)
    return dict(original=14662,reference=exact,truncated=exact&65535,cap=LIMIT,cases=cases)
