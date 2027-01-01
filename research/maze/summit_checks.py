"""Summit acceptance on disposable media, using controller inputs throughout."""
from dataclasses import replace
from pathlib import Path
from enhanced.tests import retro
from enhanced.tests.availability import count
from research import require
from . import bosses, compatibility, fourth, fourth_checks, starts, third_checks, trials, vitality
from .field import media, probe
from .summit import DONE, MEMORIES, PENDING, STATE
from .trials import expect, word

OPEN = "920a 1050:1300:7a"
# Two rows down, select Scattered Petals and confirm the target. The
# native battle cursor remembers the last selection in later rounds.
ATTACK = OPEN+" "+" ".join(f"{t}down {t+18}down {t+36}a {t+54}a"
                           for t in range(1700,2100,95))+" 2200:26500:7a"
APPROACH = "910up 1080a 1280a 1640:2120:1up"
REVISIT = "910:983:1up 1170a 1420:1450:1up 1580a 1790a 2180:2490:1up"
CLAIM = "910:946:1up 990:1440:45a"
REWARDS = {"yama":(1,0,DONE),"yama-sarah":(1,0,DONE),
           "master-storage":(0,1,DONE),"master-full":(0,9,PENDING)}


def verify_prize(w,want):
    current = count(w,249),w[0xf463],w[STATE]&(PENDING|DONE)
    require(current==want and not w[0xf4a2] and all(w[a]&mask for a,mask in MEMORIES)
            and fourth_checks.progress(w)==(12,6,0) and third_checks.progress(w)==(248,0)
            and all(count(w,i)==1 for i in (242,246,247,248)),f"Prize or progress changed {current}")


def check_boss(w,pages):
    trials.Trial.boss(w,12,vitality.LIMIT)
    require(word(w,0x2016)==65535 and w[0x1306]==181 and
            w[0x2037:0x2047]==pages,"Yama HP, encounter or live actions changed")


def passage(v,pages):
    r = v.play("from-hub","point4",APPROACH+" 2180a 2310:3500:7a",[1500,2150,2260,2800])
    expect(r[1500],917,191,32,60)
    expect(r[2150],917,191,32,34)
    v.block(r[2260],"challenge")
    check_boss(r[2800],pages)
    for key in ("point4-seal","summit-seal"):
        result = v.play("from-"+key,key,"910up 1050:1440:35a 1600down",[1520,2100])
        expect(result[1520],917,191,32,60)
        expect(result[2100],916,191,62,17)
        require(result[2100][fourth.STATE]&fourth.POINT,"Point 4 not retained")
    r = v.play("entrance","point4-seal","910up 1080a 1300down 1400a",[1630])
    expect(r[1630],896,191,32,26)
    for k,src in enumerate((v.starts['summit-early'],replace(v.starts['yama'],flags=7),
                             replace(v.starts['yama'],third=184),replace(v.starts['yama'],fourth=194))):
        r = v.play(f"omission-{k}",src,"920a 1060:1600:30a",[1000,1680])
        v.block(r[1000],"clouded")
        expect(r[1680],896,src.flags,32,26)
        require(not r[1680][STATE]&48 and not count(r[1680],249),"Early completion")
    return dict(access=917,back=916,omissions=4)


def victory(v,key,pages,lead=None):
    times = list(range(900,26701,100))+[27700]
    if lead is not None:
        times = sorted(set(times).union(range(22000,24800,20)))
    r = v.play(key,key,ATTACK,times,save=26800)
    check_boss(r[1400],pages)
    rooms = third_checks.changes(word(w,0xd0a7) for w in r.values())
    require(rooms==[917,41,917],f"Wrong memory route {rooms}")
    cast = third_checks.party(r[900])
    expected = (2 if key=="yama-sarah" else 0) if lead is None else lead
    require(cast[0]==expected,"Wrong protagonist")
    reward = REWARDS.get(key,REWARDS["yama"])
    extra = {}
    if lead is not None:
        from . import summit_trace
        # Compare live event PCs with the linked response selected for this
        # captain. Some of the later speech units are shared across captains.
        lib = v.vm.library
        slot = word(v.vm.blocks["reactions"],2+lead*2)
        base = lib.addresses[slot]
        visits = [t for t,w in r.items() if word(w,0xd51b)==3328+v.vm.labels["reactions"]
                  and base<=int.from_bytes(w[0x78:0x7b],"little")<base+len(lib.entries[slot])]
        require(visits,"Wrong live reaction for "+key)
        extra = dict(entry=slot,first=visits[0],
                     windows=len(list(summit_trace.windows(v.vm,lead,set(cast[1:])))))
    events = {word(w,0xd51b) for w in r.values()}
    for stage in ("wishes","eclipse","homecoming","reactions"):
        require(3328+v.vm.labels[stage] in events,"Missing "+stage)
    require(any(word(w,0xd0a7)==41 and not w[0xd99a] and
                [(word(w,0xd9aa+i*64),word(w,0xd9ac+i*64)) for i in (1,2,3)]
                ==[(336,320),(368,320),(352,320)] for w in r.values()),"Missing Sinon cast")
    for w in (r[26700],v.reload(key,917,191,(32,35))):
        expect(w,917,191,32,35)
        require(not any(w[0xd9da:0xdadb:64]) and third_checks.party(w)==cast,"Cast after return")
        verify_prize(w,reward)
    return dict(rooms=rooms,party=cast,award=reward,slot2=probe.sha(v.saves[key]),**extra)


def loss(v,pages):
    r = v.play("loss-retry","yama-loss","920a 1050:8100:7a",[1500,2600,3250,5650,6000,6400])
    check_boss(r[1500],pages)
    # A weak opening attack followed by the 999 heal crosses the unsigned limit.
    require(65535-999<word(r[2600],0x2014)<65535,"Expected chip damage")
    check_boss(r[3250],pages)
    require(not word(r[5650],0xd0a7),"Defeat did not reach reset")
    v.block(r[6000],"challenge")
    check_boss(r[6400],pages)
    require(not r[6400][STATE]&48 and not count(r[6400],249),"Defeat granted prize")
    return [word(r[t],0x2014) for t in (1500,2600,3250,6400)]


def revisit(v):
    for name,starting,slot in (("cold-return",v.saves["yama"],1),("clear-seed","summit-cleared",0)):
        r = v.play(name,starting,REVISIT,[900,1340,2000,2700],slot=slot)
        expect(r[1340],896,191,32,26)
        expect(r[2000],917,191,32,60)
        expect(r[2700],917,191,32,27,busy=1)
        for w in r.values():
            verify_prize(w,REWARDS["yama"])
        require(not r[2000][0xd9da],"Boss respawned")
    # First check the real full slot. Make a single free slot on a copy,
    # reseal it, then cross the trigger twice in the same visit.
    full = v.saves["master-full"]
    w = v.play("still-full",full,CLAIM,[1580],slot=1)[1580]
    verify_prize(w,REWARDS["master-full"])
    page = media.page(full,1)
    b = bytearray(media.inspect(page,1))
    b[0x15f:0x161] = b"\xff\0"
    copy = media.replace(full,1,media.packet(page,1,body=b))
    for name,source,slot,stored in (("claim",copy,1,9),("claim-seed","master-claim",0,0)):
        r = v.play(name,source,CLAIM+" 1650down 1750up 1830a",[1590,2030],slot=slot)
        for w in r.values():
            expect(w,917,191,32,33)
            verify_prize(w,(1,stored,DONE))
    return dict(revisit=True,deferred=True)


def restart(v):
    # Derive the donor only from the fresh, completed slot.
    original = media.page(v.saves["yama"],1)
    donor = media.replace(v.julian,0,media.packet(original,body=media.inspect(original,1)))
    t,keys = media.route(0,0,1)
    keys = {n-(195 if n>=t+50 else 0):k for n,k in keys.items() if n>=t+50 or n<t-195}
    fresh = retro.play(t+455,keys,[],seed=donor,raw=v.ext.raw)["save"]
    media.inspect(media.only(donor,fresh,1),1,0,True)
    w = v.play("plus",fresh,"",[900],slot=1)[900]
    expect(w,592,0,12,58)
    counts = {i:count(w,i)+w[0xf460+i-246] for i in (242,246,247,248,249)}
    require(counts=={242:1,246:1,247:1,248:7,249:1} and not w[STATE]&(DONE|PENDING) and
            not any(w[0xf501:0xf508]) and not w[0xf4da]&32 and not w[0xf4b0]&240 and
            third_checks.progress(w)==(0,0) and fourth_checks.progress(w)==(0,0,0),"NG+ reset or rewards")
    ctrl = retro.play(870,trials.buttons("",slot=1),[870],seed=fresh,raw=v.ext.stock)
    require(ctrl["save"]==fresh and compatibility.status(ctrl["ram"][870])==
            (0xff00b1,592,96,464,0,1),"Enhanced could not load NG+ opening")
    return dict(seed=probe.sha(donor),save=probe.sha(fresh),counts=counts)


def observe(v,data):
    body = Path(bosses.__file__).with_suffix(".lua").read_text()+"""
hook(0xc23be1,function() record('escape',b(0xf4a2),b(0x1306)) end)
"""
    seed = starts.seed(v.julian,v.starts["yama"])
    rows,after = probe.run("refuse-and-fight",10500,trials.buttons(OPEN+" 1750r 2020:10400:7a"),
        body=body,frames=[1800,1900],seed=seed,raw=v.ext.raw,
        finish='record("end",w(0xd0a7),b(0x76),w(0x2014))')
    require(seed==after and rows[0]==["escape","1750","11","B5"] and
            rows[-1][:4]==["end","10500","395","1"],"Escape request or battle changed")
    cmds = [[int(s,16) for s in row[2:]] for row in rows if row[0]=="command"]
    require(len(cmds)==10 and all(c[:2]==[8192,32780] and c[2]==i//2+1 and
            c[6] in data["attacks"] for i,c in enumerate(cmds)) and
            any(c[6] in data["pages"][163]["slots"] for c in cmds),"Unexpected Yama commands")
    return dict(commands=cmds,escape_blocked=True)


def connected(v,home):
    """Point 4 through a full battle, memory and award. Capture the linked build."""
    from .second_rewards import screen
    keys = trials.buttons(APPROACH)
    keys.update({t+1260:k for t,k in trials.buttons(ATTACK).items() if t>=920})
    seed = starts.seed(v.julian,v.starts["point4"])
    shots = [1130,2160,2290,2760,18300,22300,23900,25800]
    d = retro.play(28400,keys,[1500,2160,2760,20200,22300,23900,25800,28400],shots,
                   seed=seed,raw=v.ext.raw)
    r = d["ram"]
    require(d["save"]==seed,"Connected replay changed SRAM")
    expect(r[1500],917,191,32,60)
    expect(r[2160],917,191,32,34)
    v.boss(r[2760],12,65535)
    require(word(r[20200],0x2014)==0 and word(r[22300],0xd0a7)==41,"Missing KO or memory")
    v.block(r[23900],"reactions")
    expect(r[28400],917,191,32,35)
    verify_prize(r[28400],REWARDS["yama"])
    for n in shots:
        screen(d,n,home/f"route-{n}.png")
    return dict(seed=probe.sha(seed),tape=d["request"],frames=28400,views=shots)


def arithmetic(ext,tables):
    # Repeat the verified edge cases against the already guarded image.
    results = vitality.check(ext.stock,tables)
    cases = [row for row in results["cases"] if row["guard"]]
    for case in cases:
        trial = vitality.exercise(ext.raw,case["op"],case["start"],case["request"],
                                  maximum=case["maximum"],guard=False)
        require(trial==dict(case,guard=False),"Linked HP arithmetic changed")
    return dict(checked=len(cases),**results)
