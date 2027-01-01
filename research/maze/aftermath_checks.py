"""Cold, isolated story starts. Controller tests never read a player's battery."""
from dataclasses import replace
from struct import pack, unpack_from

from enhanced.tests import retro
from research import require
from . import aftermath as story, closures, integration, starts, third_checks, trials, visits
from .field import media, probe
from .trials import word

GATES = ((809,16,22),(292,31,30),(356,31,22),(54,31,22))
DREAM = "920a 1090:4720:32a"
TALK = "920a 1100a"
PAUSE = 2450
# Check the same scripted battle endings as the original game. The disposable
# actor queues the real entrance event and no controller script writes WRAM.


def scenario(vm,opening,key,*,lead=0,east=0,party=6,maze=False,stage=15,
             status=48,wallet=8250,bank=45000,gate=3):
    opts = dict(sword_arts=True,name=vm.names[lead])
    if key=="dream":
        s = starts.Start(144,43,23,0,actor=(1,41,23,3328+vm.labels["plans"],113),gate=5,**opts)
    elif key=="gate":
        n,x,y = GATES[gate]
        s = starts.Start(n,x,y,0,actor=(1,x,y-1,closures.ROUTES[136+gate][0],89),
                         gate=4,journey=True,finale=0,**opts)
    elif key=="mayor":
        s = starts.Start(522,24,24,0,actor=(1,26,24,11,246),**opts)
    else:
        require(key in ("trap","rats"),"Bad actor")
        s = starts.Start(202 if key=="trap" else 208,16,20,0,
                         actor=(1,16,19,24 if key=="trap" else 25,246),finale=0,**opts)
    if maze:
        s = replace(s,flags=191,voices=12,echoes=12,family=160)
    def edit(b):
        if lead:
            integration.position(b,replace(s,number=917,captain=lead),starts.ACTORS)
        b[starts.ACTORS+4] = {"mayor":3,"dream":2}.get(key,0)
        if key=="dream":
            b[0x231:0x233] = b"\xdd\xdd"
            b[0x110] = party
            if party==1:
                b[0x11a:0x120] = bytes((0,255,255,255,255,255))
            for i in range(party):
                b[7+41*i] = 10
        if key=="gate":
            b[0x231+gate//2] &= 240 if gate%2 else 15
        if key in ("dream","gate"):
            b[0x23f] = east<<4 | (b[0x23f]&15)
        else:
            b[261] = 19 if key=="mayor" else 22
            b[0x230] = stage<<4 | (b[0x230]&15)
            b[0x27d] = (b[0x27d]&0x8f)|status
            b[0x111:0x117] = pack("<HI",wallet,bank)
    return s,visits.revise(starts.seed(opening,s),edit)


def cases(vm,opening):
    def seed(key,**kw):
        return scenario(vm,opening,key,**kw)
    rows = {"dream-"+name.lower():seed("dream",lead=i,east=3 if i in (1,3,5,7) else 0,
                                      party=1 if i==3 else 6,maze=i==2)
            for i,name in enumerate(integration.LEADS)}
    rows.update({"mayor-paid-choice":seed("mayor"),"mayor-escaped":seed("mayor",stage=3,status=16),
                 "mayor-untrapped":seed("mayor",status=32),"mayor-already-paid":seed("mayor",status=96),
                 "fourth-gate":seed("gate"),"maze-checkpoint":(starts.cases(vm)["seal-open"],
                 starts.seed(opening,starts.cases(vm)["seal-open"]))})
    return rows


def state(w):
    return (word(w,0xd0a7),word(w,0xd51b),w[0x76],w[0xf4b0]>>4,w[0xf505],
            w[0xf4ad]>>4,w[story.STATUS]&112,*unpack_from("<HI",w,0xf31a))


def record(data):
    return {k:data[k] for k in ("rom","binary","request")}


def play(v,key,src,steps,end,*,save=None,photos=(),every=20,slot=0,folder=None):
    ts = sorted({*range(900,end+1,every),end,*photos,*([] if not save else [save-1])})
    d = retro.play(end,trials.buttons(steps,slot,save),ts,photos,raw=v.ext.raw,seed=src)
    if save:
        page = media.only(src,d["save"],1)
        media.inspect(page,1)
        require(media.select(d["save"])[1]==page,"Uncommitted slot "+key)
        v.saves[key] = d["save"]
    else:
        require(src==d["save"],"Unexpected write "+key)
    if photos:
        from .second_rewards import screen
        for t in photos:
            screen(d,t,folder/f"{key}-{t}.png")
    stages = {}
    last = None
    for t,w in d["ram"].items():
        now = state(w)
        if last!=now or t==end:
            stages[t] = last = now
    require(key not in v.runs,"Duplicate replay "+key)
    v.runs[key] = dict(**record(d),seed=probe.sha(src),result=probe.sha(d["save"]),states=stages)
    return d["ram"]


def dream(v,i,east,party,folder=None):
    key = f"lead-{i}-{east}-{party}"
    _,src = scenario(v.vm,v.julian,"dream",lead=i,east=east,party=party,maze=i==2)
    pictures = (1080,1800,2430,2700,3060,3510,4000) if folder and not i and not east else ()
    save = 4900 if i in (0,2,3) and east==0 else None
    r = play(v,key,src,DREAM,5900 if save else 4800,save=save,photos=pictures,folder=folder)
    owner = lambda name:3328+v.vm.labels[name]
    def seen(name):
        return any(word(w,0xd51b)==owner(name) for w in r.values())
    rooms = third_checks.changes(word(w,0xd0a7) for w in r.values())
    require(rooms==[144,141,372,594,142],f"{key} map order {rooms}")
    final = r[save-1 if save else 4800]
    trials.expect(final,142,191 if i==2 else 0,27,34)
    require(all(seen(k)==(east==3) for k in ("eastPlans","known","knownWake"))
            and seen("solo")==bool(party==1),"Wrong variant "+key)
    inn = next(w for w in r.values() if word(w,0xd51b)==owner("sleep"))
    require([inn[0xd9d4+64*k] for k in range(party)]==list(inn[0xf001:0xf001+128*party:128]),
            "Wrong party in inn "+key)
    require(r[900][0xf018]==10 and final[0xf000]==i and final[0xf319]==party and
            all(final[p:p+6:2]==final[p+1:p+6:2] for p in range(0xf018,0xf018+party*128,128)),
            "Party or rest "+key)
    require(final[0xf4ae:0xf4bd]==r[900][0xf4ae:0xf4bd] and
            final[0xf4ea:0xf50a]==r[900][0xf4ea:0xf50a],"Progress changed "+key)
    if save:
        cold = play(v,key+"-cold",v.saves[key],"940:960:1down",1050,slot=1)
        trials.expect(cold[900],142,final[0xf505],27,34)
        require(word(cold[1050],0xd9ac)>272 and cold[900][0xf000]==i and
                state(cold[900])[3:]==state(final)[3:],"Cold exit "+key)
    return rooms


def mayor(v,key,row,folder=None,save=True,**kw):
    _,seed = scenario(v.vm,v.julian,"mayor",**kw)
    full = bool(kw.get("status",48)&32)
    action = (["pay","punch","leave"] if full else ["punch","leave"])[row] if row is not None else "none"
    steps = TALK if row is None else TALK+" "+" ".join(str(1300+80*j)+"down" for j in range(row))+" 1500a"+("" if action=="leave" else " 1850a")
    photographs = (990,1260,1710) if folder and action=="pay" else ()
    r = play(v,key,seed,steps,3500 if save else 2300,save=PAUSE if save else None,
             photos=photographs,folder=folder,every=10)
    old = state(r[900])
    w = r[PAUSE-1 if save else 2300]
    current = state(w)
    cash,bank = old[-2:]
    result = (96,10000,min(0xffffffff,cash+bank)) if action=="pay" else (old[6]&~16,cash,bank)
    require(current[0]==522 and not current[2] and current[5]==old[5] and
            current[6:]==result,f"{key} wanted {result}, saw {current}")
    if row is not None:
        require(any(word(w,0xd51b)==3328+v.vm.labels[action] for w in r.values()),"Missed "+action)
    if save:
        again = play(v,key+"-repeat",v.saves[key],"920a 1150a 1400a 1650a",1800,slot=1)
        require(all(state(w)[5:]==current[5:] for w in again.values()) and
                not any(word(w,0xd51b) in [3328+v.vm.labels[n] for n in ("demand","compensate")]
                        for w in again.values()) and
                (any(word(w,0xd51b)==3328+v.vm.labels["hmph"] for w in again.values())==bool(current[6]&64)),
                "Repeat choice "+key)
    return current


def inherit(v,key):
    src = v.saves[key]
    t,buttons = media.route(0,1,2,set(media.select(src)))
    buttons = {n-(195 if n>=t+50 else 0):k for n,k in buttons.items() if n>=t+50 or n<t-195}
    d = retro.play(t+455,buttons,[1000,t-196],seed=src,raw=v.ext.raw)
    require(d["ram"][1000][0x1fa4:0x1fa7]==bytes((3,1,1)),"Wrong NG+ selection")
    updated = d["save"]
    packet = media.only(src,updated,2)
    media.inspect(packet,2,0,True)
    cold = play(v,key+"-inherit",updated,"",900,slot=2)[900]
    trials.expect(cold,592,0,12,58)
    require(not cold[story.STATUS]&112 and not cold[0xf4b0]&240 and not cold[0xf4ad]&240
            and not cold[story.EAST]&240,"Inherited story progress")
    v.runs[key+"-ng"] = dict(**record(d),seed=probe.sha(src),result=probe.sha(updated))
    return state(cold)


def gate(v,i):
    key = "fourth-gate-"+str(i)
    _,seed = scenario(v.vm,v.julian,"gate",lead=(1,2,3,0)[i],gate=i,maze=i==1)
    r = play(v,key,seed,"920a 990:25800:7a",26200,every=20)
    stages = third_checks.changes(word(w,0xd0a7) for w in r.values())
    end = r[26200]
    trials.expect(end,142,191 if i==1 else 0,27,34)
    ids = [word(w,0xd51b) for w in r.values()]
    require(stages[-6:]==[145,144,141,372,594,142] and 0x740 in ids and
            0x74d in ids and 3328+v.vm.labels["gateExit"] in ids and
            end[0xf4ae:0xf4b0]==b"\xdd\xdd" and end[0xf4b0]>>4==5 and
            end[0xf505:0xf508]==r[900][0xf505:0xf508],"Gate route "+key)
    return stages


def rat(v,key,stage,stop,*,save=False):
    kind = "trap" if stage==2 else "rats"
    _,seed = scenario(v.vm,v.julian,kind,stage=stage,status=0 if stage==2 else 16)
    r = play(v,key,seed,f"920a 1030:{stop}:7a",stop+(1350 if save else 400),
             save=stop+250 if save else None,every=10)
    w = r[stop+200]
    result = (3,16) if stage==2 else (15 if stage<=5 else 14,48)
    require(state(w)[5:7]==result and not w[0x76],f"Rat outcome {state(w)}")
    if save:
        cold = play(v,key+"-reload",v.saves[key],"",920,slot=1)[920]
        require(state(cold)[5:7]==result,"Rat status not saved")
        # Relocate only the committed quest state into the house fixture.
        # This skips walking between rooms, never awards or resets bits.
        house = scenario(v.vm,v.julian,"mayor",stage=0,status=0)[1]
        body = media.inspect(media.select(v.saves[key])[1],1)
        def copy(b):
            b[0x230] = body[0x230]
            b[0x27d] = body[0x27d]
        talk = play(v,key+"-house",visits.revise(house,copy),TALK,1400)[1400]
        target = "demand" if stage==2 else "compensate"
        require(word(talk,0xd51b)==3328+v.vm.labels[target],"Missing follow-up")
    return state(w)


def priority(v):
    """Original Trade and rat quest decisions precede the added confrontation."""
    result = {}
    for n,expected in ((0,12),(1,14),(6,13),(15,0xae2)):
        _,src = scenario(v.vm,v.julian,"mayor",stage=n,status=0)
        if n==15:
            def trade(b):
                b[0x259] |= 2
            src = visits.revise(src,trade)
        for raw in (v.ext.stock,v.ext.raw):
            d = retro.play(1050,trials.buttons("920a"),[995],raw=raw,seed=src)
            w = d["ram"][995]
            require(d["save"]==src and word(w,0xd51b)==expected and not w[story.STATUS]&112,
                    f"Mayor priority at stage {n}")
        result[n] = expected
    return result
