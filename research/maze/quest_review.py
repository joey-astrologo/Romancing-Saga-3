"""Read-only 8I2 investigation. All edits are disposable emulator RAM fixtures."""
from concurrent.futures import ThreadPoolExecutor
from contextlib import closing
import sqlite3
from struct import pack

from enhanced.tests import retro
from enhanced.tests.availability import command
from research import PRIVATE, checked, floors, require
from tools.events import event_rebuild
from tools.resources import strategy
from . import aftermath_checks as tests, third_checks, trials
from .trials import word

# Reachable talking positions in Pidona. The foot of the bed is solid.
BEDSIDE = (11,12)
CHARL = (22,23)


def compare(stock):
    db = checked(PRIVATE/"reference/work/rs3.sqlite")
    with closing(sqlite3.connect(db.resolve().as_uri()+"?mode=ro&immutable=1",uri=True)) as conn:
        refs = {12402:"fgaratea",18319:"ftemp0",31411:"MC_Yang",31412:"fkoukei",35814:"faddcontent",
                42217:"fbeve02",42219:"fbeve40",42224:"favnus",44079:"#1027",44080:"getMoney",
                67035:"fpidona",68780:"fpidona",73436:"fgaratea",76756:"fcaptain",76863:"fcaptain"}
        for n,tag in refs.items():
            row = conn.execute("SELECT command FROM events WHERE line=?",(n,)).fetchone()
            require(row and tag in row[0],f"Reference changed at {n}")
    jp = checked("build/rs3.sfc").read_bytes()
    records = event_rebuild.extract(jp,extended=True)
    sites = {}
    def check(n,h):
        r = records[n]
        a,size = r["start"],r["length"]
        p = 0x410000+5*n
        b = int.from_bytes(stock[p:p+3],"little")
        length = word(stock,p+3)-(b&65535) if b else size
        b = b or a
        data = jp[a:a+size]
        token = bytes.fromhex(h) if h else data
        require(token in data and token in stock[b:b+length],f"Event comparison {n:03X}")
        sites[f"{n:03X}"] = [a,b]
    check(0x8f0,"41000a004f1036ad0f")
    check(0x55d,"33b799055e33b7aa055f33b7df0567")
    check(0x32,"34b5082e2e")
    check(0x36,"35b5884f1f3a08191d")
    check(0x5db,"480103b80b002f05de37b83205dd")
    check(0x5dd,"4801038813003205de")
    check(0x5de,"4f19")
    check(0x5de,"369704")
    check(0x6ab,"3590814f2c038a")
    for n in range(0x6b5,0x6c3):
        check(n,None)
    check(0xa10,"151936a6013472010a1137a63472020a1137a63472040a1136a600320a11")
    check(0xa11,"1940")
    rooms,_ = floors.maps()
    records = {key:[[a.get(k) for k in ("picture","condition","low","high","event")]
                    for a in rooms[key]["actors"]]
               for key in ("m09m6f1","d16b2i","m19m4f1","d34f2a","d34f3a","d34f3b")}
    require([a[4] for a in records["m09m6f1"] if a[0] in (16,158)]==[0x55d,0x55d],
            "Check remaster bedside routing")
    require(records["d34f2a"][0][1]==304 and records["d34f3a"][1][1:4]==[166,0,1]
            and records["d34f3b"][0][1:4]==[166,0,2],"Check remaster tower gates")
    return dict(lines=refs,sites=sites,timers=diversion(jp,stock),reference_actors=records)


def diversion(jp,stock):
    # Trace the Army program by instruction, without assuming elapsed wall time.
    a,b = 0x2f9592,0x2fc01e
    require(jp[a:b]==stock[a:b],"Army program changed")
    ops = strategy.decode_program(strategy.Reader(jp,a,b),[0x9e65],strategy.handlers())["commands"]
    script = {r["pc"]:r for r in ops}
    def args(pc,op):
        require(script[pc]["operation"]=="Army"+op,f"Strategy at {pc:X}")
        return script[pc]["args"]
    durations = [args(p,"ArmTimer") for p in (0x9e71,0x9e91,0x9e9e,0x9eab,0x9eb8)]
    require(all(d==dict(timer=15,duration=800) for d in durations),"Timer cadence changed")
    require(args(0x9e65,"IfTimerElapsed")==dict(timer=15,target=0x9e78),"Timer test")
    for i in range(4):
        case = args(0x9e78+5*i,"IfRegisterEquals")
        require(case["register"]==13 and case["value"]==i and
                args(case["target"],"IncrementRegister")==dict(register=13),"Timer counter")
    results = []
    for i in range(5):
        case = args(0x9e20+5*i,"IfRegisterEquals")
        require(case["register"]==13 and case["value"]==i,"Timing branch")
        results.append(args(case["target"]+4,"ReturnBits")["bits"])
    require(results==[0,0,1,2,4],"Timing output")
    return dict(interval=800,register13_to_result=results)


def enter(room,x,y,flags):
    return command(16,0)+[[0x28,"c0ef7e"],[0xefc0,pack("<BHBB",1,room,x,y).hex()]]+flags


def investigate(v,*,candidate=False):
    evidence = compare(v.ext.stock)
    _,src = tests.scenario(v.vm,v.julian,"dream")
    raw = v.ext.raw if candidate else v.ext.stock
    def play(edits,keys,marks):
        run = retro.play(max(marks),trials.buttons(keys),marks,raw=raw,seed=src,edits=edits)
        require(run["save"]==src,"Quest fixture wrote a save")
        return run["ram"]

    rows = {}
    def talk(key,n,x,y,flags,keys,end,event):
        samples = play({940:enter(n,x,y,flags)},keys,list(range(1290,end,10))+[end])
        w = samples[end]
        route = third_checks.changes(word(s,0xd51b) for s in samples.values())
        require(word(samples[1290],0xd0a7)==n and event in route,key)
        stage_addr = {769:0xf4c5,74:0xf4c4,241:0xf4b5}[n]
        rows[key] = dict(room=n,position=[x,y],events=route,busy=w[0x76],stage=w[stage_addr]&15,
                         wallet=word(w,0xf31a))
        return w

    for name,(x,y),face in (("Muse",BEDSIDE,"down"),("Charl",CHARL,"up")):
        for stage,branch in ((9,0x55e),(10,0x55f)):
            quiet = candidate and name=="Muse"
            key = name+str(stage)
            w = talk(key,769,x,y,[[0xf489,"03"],[0xf4c5,f"{stage:02x}"]],
                     f"1290{face} 1320a",1440,0xd00+v.vm.labels["end"] if quiet else branch)
            require(bool(w[0x76])!=quiet and (not quiet or branch not in rows[key]["events"])
                    and rows[key]["stage"]==stage,"Bedside interaction "+key)
    for cleared in (0,8):
        w = talk("Galatea"+str(cleared),74,26,30,[[0xf4c4,f"{cleared:02x}"]],
                 "1290:1330:1up 1370a",1570,0x32)
        require(bool(w[0x76])==bool(w[0xd9da])==(not cleared)
                and rows["Galatea"+str(cleared)]["stage"]==cleared,"Prayer persists after clear")

    prefix = "1290up 1320a 1450:1660:40a 1770a "
    for amount,reply in [(0,"1910a"),(3000,"1820down 1910a 1955a 2090a"),
                         (5000,"1820down 1910a 1955a 2010down 2090a")]:
        w = talk(f"Captain{amount}",241,14,16,[[0xf4b5,"03"]],prefix+reply+" 2135:2700:45a",
                 2750,0x5de)
        require(word(w,0xf31a)==100+amount and w[0xf4b5]&15==4,"Captain grant")
    for stage,x,y,event in ((4,14,16,0x5e0),(5,22,17,0x5df),(8,22,17,0x5e7)):
        w = talk(f"Interior{stage}",241,x,y,[[0xf4b5,f"{stage:02x}"]],
                 "1290up 1320a 1460:2020:60a",2110,event)
        require(w[0xf4b5]&15==max(5,stage) and word(w,0xf31a)==100,"Interior progression")

    towers,edits = {},{}
    first = (89,3 if candidate else 0)
    guards = {448:first,458:(75,1),460:(88,2)}
    if candidate:
        guards.update({449:first,461:guards[460]})
    rooms = sorted(guards)
    for i in range(4*len(rooms)):
        stage,j = divmod(i,len(rooms))
        room = rooms[j]
        t = 940+400*i
        edits[t] = enter(room,31,33,[[0xf4bd,f"{stage:x}0"]])
        towers[t+350] = (stage,room)
    for t,w in play(edits,"",list(towers)).items():
        stage,n = towers[t]
        pics = [w[p+58] for p in range(0xd9da,0xdc1a,64) if w[p]]
        pic,limit = guards[n]
        require(word(w,0xd0a7)==n and (pic in pics)==(stage<=limit) and
                (n!=458 or 86 in pics),"Guard range")
        rows[f"Yang{stage}-{n}"] = pics

    # The payer's last temporary flag survives the two intervening room
    # loads. Replay its measured value in a separate butterfly exit fixture.
    for paid in (False,True):
        reset = [[0xf4c0,"00"],[0xf4af,"00"],[0xf473,"00"],[0xf4c8,"00"]]
        r = play({940:enter(499,32,51,reset),2400:enter(554,16,80,[]),3000:enter(333,42,22,[])},
                 "1290up 1320a 1490a 1550a" if paid else "",[2300,2900,3550])
        value = r[3550][0xf4c0]&15
        require(value==15*paid and word(r[2300],0xf31a)==100-10*paid and
                all(word(r[t],0xd0a7)==n and not r[t][0x76] and (r[t][0xf4c0]&15)==value
                    for t,n in ((2300,499),(2900,554),(3550,333))),"Ticket and village flags")
        reset[0][1] = f"{value:02x}"
        end = play({940:enter(333,42,22,[]),1300:command(6,185)+reset},"",[1750])[1750]
        room,visible = word(end,0xd0a7),end[0xf473]&64
        require((room,visible)==((345,64) if paid else (333,0)),"Butterfly exit")
        rows["ticket-"+str(paid)] = [word(r[2300],0xf31a),value,room,visible]
    for name,gate,fixed,revealed in (("locked",0,0,0),("ordinary",64,0,0),
                                     ("fixed",64,16,0),("revealed",64,0,64)):
        params = [[0xf4c0,"0f"],[0xf4af,"00"],[0xf4b2,f"{fixed:02x}"],[0xf473,f"{revealed:02x}"],
                  [0xf4c8,f"{gate:02x}"]]
        w = play({940:enter(334,22,47,[]),1300:command(6,192)+params},"",[1740])[1740]
        color = w[0xf4af]>>4
        # 6C0 takes the high byte of random_byte * 7. A zero roll is
        # valid. Check the product itself to distinguish a skipped roll.
        rolled = w[0xef01]==7 and word(w,0xef02)==7*w[0xef00] and color==w[0xef03]
        require(word(w,0xd0a7)==331 and word(w,0xd51b)==0x6c0 and not w[0x76] and not w[0xf4c0]&15 and
                (rolled if name=="ordinary" else color==0 and not rolled),"Butterfly gate "+name)
        rows["jungle-"+name] = color
    def battle(count):
        # Only hurry the countdown. The army script itself increments its
        # elapsed counter, resolves combat and delivers the results to A10.
        edits = {940:command(10,16)}
        for i in range(count):
            edits[3000+500*i] = [[0x17f28,"0100"]]
        # The extended interpreter changes the timing of the first order.
        # Use a faster button repeat for its unaccelerated early finish.
        repeat = 23 if candidate and not count else 25
        r = play(edits,f"1050:14800:{repeat}a",list(range(2500,14801,50)))
        for t,w in r.items():
            if word(w,0xd51b)==0xa11:
                result,tier = w[0xf4a3],w[0xf4bd]>>4
                expected = (0,0,1,2,3)[count] if candidate else 0
                require(w[0x17f51]==count and result&7==(0,0,1,2,4)[count] and tier==expected,
                        f"Diversion tier at interval {count}")
                return dict(intervals=count,result=result,tier=tier,next_event=0xa11,frame=t,repeat=repeat)
        raise ValueError("Diversion did not reach the compulsory encounter")
    with ThreadPoolExecutor(max_workers=3) as workers:
        timings = list(workers.map(battle,range(5)))
    return {"sources":evidence,"candidate_probes" if candidate else "stock_probes":rows,"army":timings}
