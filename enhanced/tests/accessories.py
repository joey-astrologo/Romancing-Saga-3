"""8F2. Original menu and battle entry points on a disposable WLA harness."""
from concurrent.futures import ThreadPoolExecutor

from .media import require, word
from .probe import image
from .readers import readers

# X, Y are 16-bit, DBR = 7E. No modification of game tables or RNG.
SETUP = """rep #$30
lda.w #$0900
tcd
ldx.w #$2280
stx.b $b8
ldx.w #$2600
stx.b $9e
sep #$20
lda.b #$ff
sta.w $143d
ldx.w #7
ClearSlots:
    sta.w $16e8,x
    sta.w $22c7,x
    dex
    bpl ClearSlots
ldx.w #$1f
ClearStatus:
    stz.w $0900,x
    stz.w $2280,x
    stz.w $2600,x
    dex
    bpl ClearStatus
stz.b $20
stz.b $47
"""


def assign(p,values):
    return "".join(f"lda.b #{v}\nsta.w {p+i}\n" for i,v in enumerate(values))


def combat(code):
    return readers(bytes(131072),0xc2,SETUP+code,origin=0x3000)


def stats(case):
    actor,slot,gear = case
    equipped = bytes(gear).ljust(4,b"\xff")
    w = bytearray(131072)
    p = 0xf000+slot*128
    w[p] = actor
    w[p+75:p+79] = equipped
    stats = [0]*7
    for item in gear:
        stats[{246:5,247:4,248:0,249:1}[item]] += 5
        if item==246 and actor==4:
            stats[6] += 5
    menu = readers(w,0xc5,f"""ldx.w #$3d88
stx.b $75
lda.b #$7e
sta.b $77
ldx.w #{128*slot}
jsr.w $d6d8""")
    require(menu[0x3d88:0x3d8f]==bytes(stats),f"Camp {case}: {menu[0x3d88:0x3d8f].hex()}")
    battle = combat(assign(0x2280,[actor])+assign(0x229e,[10]*7)+assign(0x22cb,equipped)+
                    "jsr.w $1182")
    require(battle[0x229e:0x22a5]==bytes(v+10 for v in stats) and
            battle[0x22d9:0x22e3]==bytes([3*len(gear)])*10,
            f"Combat {case}: {battle[0x229e:0x22a5].hex()}, {battle[0x22d9:0x22e3].hex()}")


def cost(case):
    action,gear,base,spent,mode = case
    jp = action>=170
    equipped = bytes(gear).ljust(4,b"\xff")
    flag = 16 if mode=="free" else 0
    maxima = (0,200) if mode=="spell" else (200,0) if mode=="weapon" else (100,100)
    code = (assign(0x22cb,equipped)+assign(0x2280,[(20 if jp else 13) if mode=="member" else 0])+
            assign(0x2289,[flag])+assign(0x229a,[80,maxima[0],75,maxima[1]])+
            assign(0x2608,[action])+"""jsr.w $bfdb
lda.b $3b
sta.w $3010
jsr.w $bfcd
lda.b $3b
sta.w $3011
jsr.w $b6c8""")
    b = combat(code)
    result = (b[0x3010],b[0x3011],b[0x229a],b[0x229c])
    expected = (base,spent,80 if jp else 80-spent,75-spent if jp else 75)
    require(result==expected,f"Cost {case}: {result} vs {expected}")


def camp():
    w = bytearray(131072)
    code = ""
    expected = []
    for i,gear in enumerate(([],[247],[248],[247,248,247,248],[249],[])):
        w[0xf04b+128*i:0xf04f+128*i] = bytes(gear).ljust(4,b"\xff")
        code += f"ldx.w #{128*i}\nstx.b $22\n"
        for action,n,ring in ((15,0,248),(18,1,248),(21,7,248),(26,10,248),
                              (171,3,247),(173,4,247),(197,255,247)):
            code += f"lda.b #{action}\njsr.w $46c5\nlda.b $08\nsta.w {0x3100+len(expected)}\n"
            expected.append(n//2 if ring in gear and n!=255 else n)
    data = readers(w,0xc5,code)[0x3100:0x3100+len(expected)]
    require(data==bytes(expected),f"Camp costs {data.hex()} != {bytes(expected).hex()}")


def pool():
    cases = [(7,0,[]),(7,0,[246]),(4,5,[246]),(7,3,[247]),(4,3,[248]),(4,0,[249]),
             (4,1,[247,248,249,246]),(7,1,[246,246,248,248]),(4,2,[246]*4),(4,2,[])]
    costs = [(15,[248],0,0,""),(18,[248],1,0,"weapon"),(21,[248],7,3,""),
             (21,[247],7,7,""),(21,[248,248],7,3,""),(26,[248],10,5,""),
             (21,[248],7,2,"weapon"),(21,[248],7,0,"free"),(13,[248],0,80,""),
             (170,[247],1,0,"spell"),(171,[247],3,1,""),(173,[247],4,2,""),
             (172,[247],5,1,"spell"),(172,[248],5,5,""),(172,[247,247],5,2,""),
             (100,[248],7,2,"member"),(190,[247],9,3,"member"),
             (197,[247],0,75,""),(21,[248,102],7,6,""),(172,[247,37],5,4,"")]
    with ThreadPoolExecutor(4) as pool:
        list(pool.map(stats,cases))
        print("PASS combat, defense and status on 10 loadouts")
        camp()
        list(pool.map(cost,costs))
        print("PASS 42 camp prices, personal display and payment",len(costs))


def mastery(case):
    action,gear,draw,win,kind = case
    # Pick a real point on the native 1024-byte stream. Let the original
    # range and bit tests run, including the full caller in both directions.
    index = image()[0x17e63c:0x17ea3c].index(draw)
    code = f"ldx.w #{index}\nstx.b $14\n"
    slot = 3 if kind=="avoid" else 0
    code += assign(0x22cb+128*slot,bytes(gear).ljust(4,b"\xff"))
    if kind=="avoid":
        # Enemy action 38 can be evaded with DC. The ring belongs to
        # target slot three, not the enemy or the member in slot zero.
        code += assign(0x2600,[128,0,0,0,0,slot,0,0,38])
        code += assign(0x153d+15*slot,[slot])+assign(0x2405,[0])+assign(0x2437,[220])
        code += """ldx.w #$2400
stx.b $b6
ldx.w #$2700
stx.b $a0
stz.w $2702
jsr.w $0450
jsr.w $aa14
"""
    else:
        code += assign(0x2608,[action])
        code += {"guest":"stz.w $143d\n","enemy":assign(0x2600,[128]),
                 "cap":assign(0x947,[4]),"queued":assign(0x16e9,[action]),
                 "known":assign(0xf50a+action//8,[128>>(action%8)]),
                 "blocked":assign(0x920,[16])}.get(kind,"")
        code += "jsr.w $c349\n"
    b = combat(code)
    rolled = kind in ("art","avoid")
    require(kind!="avoid" or b[0x2702]&4,"Failed to evade")
    require(word(b,0x914)==index+rolled and b[0x947]==(4 if kind=="cap" else int(win)) and
            (not win or b[0x16e8:0x16ea]==bytes([slot,action])),
            f"Mastery {case}: {index} -> {word(b,0x914)}, {b[0x947:0x94a].hex()}, "
            f"{b[0x16e8:0x16ea].hex()}, {b[0x98a]}")


def learning():
    # Action 21 costs 7 WP. The stock strict limit is 18, boosted inclusive
    # limit 27. Expert changes it to floor((30-floor(7*3/4))*1.5) = 37.
    trials = [(21,[],17,True,"art"),(21,[],18,False,"art"),
              (21,[249],27,True,"art"),(21,[249],28,False,"art"),
              (21,[249,249],28,False,"art"),(21,[248,249],37,True,"art"),
              (21,[248,249],38,False,"art"),(15,[249],45,True,"art"),
              (15,[249],46,False,"art"),(220,[],20,False,"avoid"),
              (220,[249],19,True,"avoid"),(220,[249],20,False,"avoid"),
              (220,[248,249],29,False,"avoid")]
    trials += [(21,[249],0,False,case) for case in ("known","queued","cap","guest","enemy","blocked")]
    trials += [(i,[249],0,False,"excluded") for i in (12,169,170,215,230)]
    with ThreadPoolExecutor(4) as pool:
        list(pool.map(mastery,trials))
    print("PASS learning, avoidance, eligibility, queue and RNG",len(trials))


if __name__=="__main__":
    pool()
    learning()
