"""8F1. Original event, combat and shop routines on disposable Enhanced boards."""
from concurrent.futures import ThreadPoolExecutor

from .media import (TEST, fixture, load_keys, play, pp, require, route, start, word)
from .probe import image, run
from .readers import readers


def bag(items):
    return b"".join(bytes([i,n]) for i,n in items)+b"\xff\0"*(32-len(items))


def count(w,item):
    return sum(w[p+1] for p in range(0xf32a,0xf36a,2) if w[p]==item)


def command(op,value):
    return [[0xd6bb,bytes([2,0,op,value,255,0]).hex()]]


def enemy(i):
    # C2:055F / 19BD expand the actual template. Mark the disposable
    # enemy defeated for the normal roster and reward services.
    return f"""rep #$30
lda.w #$0900
tcd
ldx.w #$2000
stx.b $b8
lda.w #{i}
sta.w $2000
stz.b $14
sep #$20
lda.b #1
sta.b $34
stz.b $23
stz.b $4a
jsr.w $055f
jsr.w $19bd
lda.b #$80
sta.w $2007
jsr.w $c18b
"""


def battle(i,code,items=(),base=None):
    w = bytearray(131072)
    w[0xf32a:0xf36a] = bag(items)
    return readers(w,0xc2,enemy(i)+code,origin=0x3000,raw_base=base)


def drop(n):
    return f"""ldx.w #{n}
stx.b $14
lda.b #3
sta.w $0a3a
lda.b #63
sta.w $0a3b
jsr.w $e0d8
sta.w $3090
beq Miss
jsl.l $feebe4
sta.w $3091
Miss:
"""


STEAL = """ldx.w #$2000
stx.b $b6
ldx.w #$2280
stx.b $b8
ldx.w #$2600
stx.b $9e
lda.b #$80
sta.w $2605
lda.w $2048
sta.w $145a
lda.b #$ff
sta.w $22c8
sta.w $22c9
sta.w $22ca
sta.b $df
lda.b #$08
sta.w $22c7
stz.b $e0
stz.b $e1
stz.w $2286
jsr.w $b1c4
"""


def combat():
    rom = image()
    index = next(i for i in range(1024) if rom[0x17e63c+i]%64==0)
    miss = next(i for i in range(1024) if rom[0x17e63c+i]%64)
    for who,rule,weapon,item in ((43,19,10,214),(70,26,45,45)):
        w = battle(who,drop(index))
        require(w[0x204f]&63==rule and w[0x2048]==weapon and w[0x3090:0x3092]==b"\xff\0"
                and count(w,item)==1 and not count(w,139),"Enemy or rare item")
        require(bool(w[0xf4da]&0x20)==(who==43),"Encounter unlock bit")
        if who==43:
            require(w[0x16d8]==2 and w[0x204c]==139,"Taotie notice / enemy armor")
        require(battle(who,drop(miss))[0x3090]==0,"Unexpected rare roll")
        for full in ([(item,99)],[(n,1) for n in range(32)]):
            limit = battle(who,drop(index),full)
            require(limit[0x3091]==255 and limit[0xf32a:0xf36a]==bag(full),"Item overflow")
        repeat = battle(who,drop(index),[(item,1)])
        require(count(repeat,item)==2,"Repeated defeat")
        # Full four-column service. Skip only the success window after
        # AddBattleItem. First column FF consumes no random byte.
        for start_at,won in ((73,True),(0,False)):
            code = enemy(who)+f"ldx.w #{start_at}\nstx.b $14\njsr.w $e0a8"
            w = bytearray(131072)
            w[0xf32a:0xf36a] = bag([])
            state = readers(w,0xc2,code,origin=0x3000,edits=[
                (0xc2ce72,b"\x22",b"\x60")])
            require(count(state,item)==int(won) and state[0xa3a]==(3 if won else 4),
                    "Full drop selection")
    for _ in range(2):
        steal = battle(70,STEAL+drop(index))
        require(steal[0x22c8]==steal[0x22ef]==45 and steal[0x2048]==255 and not steal[0x3090],
                "Transfer must remove live weapon before FE")
    full = battle(70,STEAL.replace("lda.b #$ff","lda.b #$08"))
    require(full[0x2048]==45 and full[0x22c8]==8,"Snatched without space")
    protected = battle(70,"lda.b #$5a\nsta.w $204f\n"+STEAL)
    require(protected[0x2048]==45,"Weapon protection ignored")
    # Use a disposable one-byte reconstruction of the old template for
    # comparison. No English output is a prerequisite of this test.
    control = bytearray(rom)
    control[0x3e4675] = 44
    require(battle(70,STEAL,base=bytes(control))[0x22c8]==44 and
            count(battle(70,drop(index),base=bytes(control)),44)==1,"Old staff control")
    print("PASS live template, encounter unlock, enemy equipment, transfer and rare rolls",index,miss)

def develop(item):
    # Let the actual A8D recipe selector filter the list. Other products
    # are complete, one smith is available. The clock alone is advanced
    # in the fixture. AA3 must first start a job with its normal duration.
    mask = 0x10 if item==86 else 0x20
    flags = "ffffffff7f" if item==86 else "fffffffeff"
    keys = load_keys(0)|pp.pulse({n:"a" for n in range(1080,3040,65)})
    event = command(10,141)
    initial = [[0xf4cd,"ff00"],[0xf4cb,"10"],[0xf4bf,"10"],[0xf4dd,flags]]
    goods = [[0xf32a,bag([(220,1)]).hex()]]
    unlock = [[0xf4da,bytes([mask]).hex()]]
    p = 0xefe0+(20 if item==86 else 19)
    def simulate(edits):
        return play(3000,keys,[1050,1690,2090,2900],seed=fixture(),edits=edits)["ram"]
    locked = simulate({920:event+initial+goods+[[0xf4da,"00"]]})
    require(locked[1050][p]==255 and locked[1690][0xf4cd]==255,"Crafted without encounter")
    if item==86:
        missing = simulate({920:event+initial+unlock+[[0xf32a,bag([]).hex()]]})
        require(missing[1690][0xf4cd]==255,"Crafted without a scale")
    rows = simulate({920:event+initial+goods+unlock,1850:event,2270:event+[[0xf4ce,"00"]]})
    for time in (1690,2090):
        w = rows[time]
        require(w[0xf4cd:0xf4cf]==bytes([item,15]) and count(w,item)==0
                and count(w,220)==int(item==204) and w[0xf4dd:0xf4e2].hex()==flags,
                "Premature unlock or wrong material")
    w = rows[2900]
    require(count(w,item)==1 and w[0xf4cd]==255 and w[0xf4dd:0xf4e2]==bytes([255])*5,
            "AA7 failed to deliver and unlock")
    print("PASS workshop offer, order, pending, delivery",item)


def shop(case):
    item,mask,money,items,accept = case
    keys = load_keys(0)|pp.pulse({1190:"a",1350:"a",1510:"b" if accept=="cancel" else "a"})
    edits = command(27,36)+[[0xf4dc,"00000000"+bytes([mask&1,(mask&2)<<6]).hex()],
                            [0xf31a,money.to_bytes(2,"little").hex()],[0xf32a,bag(items).hex()]]
    data = play(1800,keys,[1170,1450,1790],seed=fixture(),edits={920:edits})
    rows = data["ram"]
    shown = ([204] if mask&1 else [])+([86] if mask&2 else [])
    require(rows[1170][0x4f75:0x4f7f].rstrip(b"\xff")==bytes(shown),"Workshop filtering")
    w = rows[1790]
    pay = accept is True
    price = 9999 if item==86 else 8000
    if pay or accept=="cancel":
        quote = rows[1450]
        require(quote[0x626]==item and word(quote,0x624)==price and quote[0x623]==
                (220 if item==86 else 255),"Wrong quote")
    require(word(w,0xf31a)==money-pay*price and count(w,item)==dict(items).get(item,0)+pay
            and count(w,220)==dict(items).get(220,0)-int(item==86 and pay),
            f"Bad transaction {case[:3]}")
    print("PASS quote",item,mask,money,len(items),accept)


def carry():
    t,_ = route(7)
    items = [44,45,86,89,204,214,220]
    _,board = start(7,edits={t+310:[[0xf32a,bag([(i,1) for i in items]).hex()],
                                     [0xf4da,"3000000000000180"]]})
    w,_ = start(7,board,0,1)
    require([w[0xf36a+i] for i in items]==[0,1,1,1,1,1,1] and
            not any(w[0xf4da:0xf4e2]),"Lost item, inherited relic or development")
    print("PASS exclusions, goods and workshop reset")


def quest(full):
    # Queue event 06A, then use the same boss HP assistance as the
    # finale test. Let the real script handle all five reward decisions.
    keys = load_keys(0)|pp.pulse({n:"a" for n in range(1050,6400,30)})
    body = """
local function snap(label)
    record(label,w(0xd51b),hex(0xf32a,64),hex(0xf36a,256),w(0x950))
end
hook(0xc21df4,function()
    snap("boss")
    for p=0x2014,0x2214,128 do
        emu.write(p,0,emu.memType.snesWorkRam)
        emu.write(p+1,0,emu.memType.snesWorkRam)
    end
end)
hook(0xc2004f,function() snap("result") end)
"""
    obs = """
if n==920 then
    for i,v in ipairs({2,0,0,106,255,0}) do emu.write(0xd6ba+i,v,emu.memType.snesWorkRam) end
    for i=0,31 do
        emu.write(0xf32a+i*2,ITEM,emu.memType.snesWorkRam)
        emu.write(0xf32b+i*2,COUNT,emu.memType.snesWorkRam)
    end
    for i=0,255 do emu.write(0xf36a+i,0,emu.memType.snesWorkRam) end
end
""".replace("ITEM","i+96" if full else "255").replace("COUNT",str(int(full)))
    rows,out = run("relic"+str(full),4200,keys,body,observe=obs,finish='snap("final")',seed=fixture())
    require([r[0] for r in rows]==["boss","result","final"] and rows[1][-1]=="200"
            and out==fixture(),"Quest victory")
    stacks,store = [bytes.fromhex(v) for v in rows[-1][3:5]]
    rewards = [44,52,65,19,37]
    for item in rewards:
        require(store[item]==int(full) and (item in stacks[::2])!=full,"Lost reward")
    require(45 not in stacks[::2] and not store[45],"Substituted quest staff")
    print("PASS 06A victory and relics",full)


def main():
    rom = image()
    stock = (TEST.parents[1]/"rs3.sfc").read_bytes()
    require(rom[0x3e9e6a:0x3e9e72]==bytes.fromhex("cc02ffc85603dcd2") and
            rom[0x3e9ea2:0x3e9eac]==bytes.fromhex("00642bffffffffffffff"),"Recipe definitions")
    require(rom[0x3e678b:0x3e68cb]==stock[0x3e678b:0x3e68cb] and
            [j for j in range(40) if 89 in rom[0x3e97c8+j*10:0x3e97d2+j*10]]==[7,20],
            "Reward tables or remaining Rondache shops")
    scale = [(220,1)]
    cases = [(86,0,9999,scale,False),(86,2,9998,scale,False),(86,2,9999,[],False),
             (86,2,9999,scale,"cancel"),(86,2,9999,scale,True),
             (86,2,9999,scale+[(i,1) for i in range(31)],False),
             (204,1,7999,[],False),(204,1,8000,[],True),(204,3,8000,scale,True)]
    with ThreadPoolExecutor(4) as pool:
        jobs = [pool.submit(quest,f) for f in (False,True)]
        jobs.extend(pool.submit(develop,i) for i in (86,204))
        jobs.extend(pool.submit(f) for f in (combat,carry))
        jobs.extend(pool.submit(shop,c) for c in cases)
        for job in jobs:
            job.result()


if __name__=="__main__":
    main()
