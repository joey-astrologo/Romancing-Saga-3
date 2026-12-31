"""Controller tests for the third relay. Only the disposable source packet is staged."""
from collections import defaultdict
from dataclasses import replace
from itertools import groupby
from pathlib import Path

from enhanced.tests import retro
from enhanced.tests.availability import count
from research import require
from . import (bosses, compatibility, expedition, field, ground, patrols, route_test,
               second_checks as earlier, starts, traverse, trials, visits)
from .field import media, probe
from .interlude import CLEARED, PENDING, POINT3, RECORD, RETRY, SEEN, STATUS
from .trials import expect, word

OPEN = "910up 1070:4800:7a"
TALK = "920a 1050:16700:7a"
WAIT = "920a 1050:3199:7a 3400down 3500a 3560:3990:60a"
HOME = "910up 1080a 1300down 1400a"


def changes(values):
    return [k for k,_ in groupby(values)]


def party(w):
    return list(w[0xf000:0xf000+128*w[0xf319]:128])


def progress(w):
    return w[RECORD]&254,w[STATUS]&96


def interlude(v,key):
    times = list(range(900,4801,30))
    save = key=="boy-open"
    r = v.play(key,key,OPEN,times+([5650] if save else []),save=4850 if save else None)
    rooms = changes(word(r[t],0xd0a7) for t in times)
    require(rooms==[906,594,534,594,41,594,907],f"Detour {key} {rooms}")
    start,end = r[900],r[4800]
    expect(end,907,191,11,87)
    cast = party(start)
    require(party(end)==cast and len(cast)==(5 if key=="boy-space" else 6) and
            (cast[0]==2)==(key=="sarah") and (9 in cast)==(key=="boy-present"),
            "Unexpected recruitment, dismissal or captain")
    seen = {word(w,0xd51b) for w in r.values()}
    for event in ["inside" if 9 in cast else "outward","harbor","village",
                  "sarah" if cast[0]==2 else "sacrifice"]:
        require(3328+v.vm.labels[event] in seen,"Missing "+event)
    require(progress(start)==(0,0) and progress(end)==(SEEN,0) and
            start[0xf4b0]==end[0xf4b0] and start[0xf486]==end[0xf486],"Detour changed flags")
    if save:
        w = v.reload(key,907,191,(11,87))
        require(progress(w)==(SEEN,0) and party(w)==cast,"Lost interlude completion")
    return dict(rooms=rooms,party=cast)


def captain(v,index):
    """Enter both conversations with a party saved from the actual opening."""
    _,opening = media.start(index,raw=v.ext.raw)
    actor = media.ACTORS[index]
    body = media.inspect(media.page(opening,0),0)
    if getattr(v.vm,"fourth",False):
        require(body[248:256].hex()==v.vm.names[actor],"Opening name mismatch")
    cast = list(body[2:2+41*body[0x110]:41])
    for key,steps,times in [("boy-open",OPEN,range(900,4901,40)),("boy-away","920a",[998])]:
        template = starts.seed(v.julian,v.starts[key])
        def flags(b):
            source = media.inspect(media.page(template,0),0)
            for p in [starts.PROGRESS-8,starts.PROGRESS-4,starts.PROGRESS+1,0x233]:
                b[p] = source[p]
        seed = visits.revise(visits.relocate(opening,template),flags)
        r = v.play(f"{key}-captain-{actor}",seed,steps,list(times))
        w = r[max(times)]
        require(party(w)==cast and cast[0]==actor,"Opening party changed")
        if key=="boy-open":
            expect(w,907,191,11,87)
            branch = "sarah" if actor==2 else "sacrifice"
            require(progress(w)==(SEEN,0) and any(word(m,0xd51b)==3328+v.vm.labels[branch]
                    for m in r.values()),"Wrong interlude farewell")
        else:
            label = f"childAway_{actor}"
            v.block(w,"childAway" if getattr(v.vm,"fourth",False) else label if label in v.vm.labels else "childAway_0")
    return cast


def earlier_choices(v):
    steps = "920a 1050:2137:7a 2207down 2267a 2327:2660:17a"
    times = [2320,2488,2509,2533,2545,2557,2790]
    r = v.play("court-refuse","floor5-arts",steps,times)
    v.block(r[2320],"refuse")
    expect(r[2790],901,15)
    require([r[t][0xda1a] for t in times[1:-1]]==[0,1,0,1,0] and
            not r[2790][0x76] and not trials.necklaces(r[2790]),"Princess departure or refusal")
    steps = "920a 1050:2983:7a 3053down 3113a 3173:3300:17a"
    r = v.play("dinner-run","tatyana-away",steps,[3200,3500])
    v.block(r[3200],"run")
    w = r[3500]
    expect(w,906,63,46,54)
    require(not w[0x76] and w[0xf506]&224==32 and not count(w,247) and w[0xdb5a],
            "Dining Room refusal credited a victory")
    return True


def gates(v):
    for gate in range(16):
        source = replace(v.starts["seal-low"],gate=gate)
        r = v.play(f"gate-{gate}",source,earlier.SEAL if gate<5 else HOME,[900,980,1900])
        v.block(r[980],("closed" if getattr(v.vm,"fourth",False) else "closed_0") if gate<5 else "cleared")
        expect(r[1900],896,191,32,26)
        require(r[900][0xf4b0]>>4==gate and len({w[0xf4b0] for w in r.values()})==1
                and progress(r[1900])==(0,0),"Gate or adjacent flag changed")
    # Registration alone does not bypass the interlude. Save after declining,
    # return to the pedestal, then resume the detour on a cold boot.
    key = "defer"
    w = v.play(key,"seal-open",HOME,[1700,2590],save=1780)[1700]
    expect(w,896,191,32,26)
    require(progress(v.reload(key,896,191,(32,26)))==(0,0),"Premature detour")
    r = v.play("resume-deferred",v.saves[key],"910:936:1up 1130:1700:55a",[1820],slot=1)
    expect(r[1820],906,191,46,21)
    require(not r[1820][0xdb5a],"Family marker returned")
    r = v.play("deferred-onward",v.saves[key],"910:936:1up 1130:1580:55a 1850:2000:1up 2110:6400:7a",
               [6250,6500],slot=1)
    expect(r[6500],907,191,11,87)
    require(progress(r[6500])==(SEEN,0),"Deferred path skipped the interlude")
    for k,d,x,y in [("point2",906,46,21),("point2-ready",907,11,87)]:
        w = v.play(k,k,earlier.RESUME,[1720])[1720]
        expect(w,d,191,x,y)
    r = v.play("already",replace(v.starts["boy-open"],third=56),earlier.SEAL,[1700])
    expect(r[1700],907,191,11,87)
    require(progress(r[1700])==(56,0),"Repeated detour")
    return list(range(5,16))


def checkpoint(v):
    for suffix,answer,target in [
        ("three","1300a",(911,62,21)), ("two","1280down 1360a",(907,11,87)),
        ("one","1280down 1360down 1440a",(902,13,77)),
        ("begin","1280down 1360down 1440down 1520a",(897,30,77)),
        ("cancel","1350b",(896,32,23))]:
        w = v.play("choice-"+suffix,"point3","910up 1080a "+answer,[1850])[1850]
        expect(w,target[0],191,*target[1:])
        require(progress(w)==(248,0) and count(w,248)==1,"Checkpoint downgraded")
    for label,state in [("silent_0",56),("silent_0",32)]:
        src = replace(v.starts["point3-seal"],third=state)
        r = v.play("not-yet-"+str(state),src,earlier.SEAL,[980,1950])
        v.block(r[980],label)
        expect(r[1950],911,191)
        require(progress(r[1950])==(state,0),"Early checkpoint")
    for key,steps,n,x,y in [("stay15",HOME,911,62,21),("return15",earlier.SEAL,896,32,26)]:
        r = v.play(key,"point3-seal",steps,[1900,2760],save=1950)
        for w in (r[1900],v.reload(key,n,191,(x,y))):
            expect(w,n,191,x,y)
            require(progress(w)==(248,0) and count(w,248)==1 and not w[0xdc5a],"Point 3 save")
    return 5


def fragment(v,i,j,x,y,step):
    for again in (0,1):
        source = replace(v.starts["floor11"],number=896+i,x=x,y=y,third=SEEN+2*(j-1+again))
        r = v.play(f"fragment-{j}-{again}",source,"910"+step+" 1060:1810:60a",[980,1830])
        if not again:
            v.block(r[980],f"dream{j}")
        else:
            require(not r[980][0x76],"Repeated fragment")
        w = r[1830]
        require(progress(w)==(SEEN+2*j,0) and not w[0x76] and w[0xf501]>>4==12
                and w[0xf507]>>4==12,f"Fragment {j}")
    return i


def fragments(v,story):
    seen = {}
    for i,key in enumerate(ground.ROOMS[11:16],11):
        g,r = story.g[key],story.rooms[key]
        for x,y,dest,tx,ty in r.exits:
            if dest==896+i or dest not in range(906,912):
                continue
            dy = 1 if dest>896+i else -1
            step = "up" if dy==1 else "down"
            source = replace(v.starts["floor11"],number=896+i,x=x,y=y+dy)
            w = v.play(f"threshold-{i}-{step}",source,"910"+step,[1400])[1400]
            expect(w,dest,191,tx,ty)
        if i==15:
            continue
        for t in g.nav["triggers"]:
            if "exit" in t:
                continue
            j = t["action"][1]-41
            if j not in seen:
                pos,step = route_test.approach(g,r,t["xy"])
                seen[j] = fragment(v,i,j,*g.check(pos),step)
    require(set(seen)==set(range(1,13)),"Incomplete fragment path")
    return seen


def reward(w,bag=1,storage=0):
    expect(w,911,191,62,60)
    pending = not bag and storage==9
    actual = (count(w,248),w[0xf462],w[RECORD]&254,w[STATUS]&PENDING,w[0xdc5a])
    require(actual==(bag,storage,56 if pending else 120,PENDING if pending else 0,int(pending))
            and w[0xd99a] and not w[0xf4a2] and count(w,247)==trials.necklaces(w)==1,
            f"Expert Ring, marker or earlier reward {actual}")


def victory(v,key,branch,bag=1,storage=0):
    r = v.play(key,key,TALK,[900,998,1740,3750,4650,16800,17700],save=16880)
    v.block(r[998],branch)
    v.block(r[1740],"chase")
    v.boss(r[4650],219,11600)
    require(word(r[4650],0xd0a7)==921 and r[4650][0x1306]==179,"Bridge battle")
    if key=="boy-member":
        require((word(r[998],0xdcaa),word(r[998],0xdcac))==(512,480),"Companion mark")
    for w in [r[16800],v.reload(key,911,191,(62,60))]:
        reward(w,bag,storage)
        require(party(w)==party(r[900]),"Memory changed the roster")
    return dict(branch=branch,bag=bag,storage=storage)


def claims(v):
    data = v.saves["expert-pending"]
    for label,offset,new,bag,storage in [("still-full",None,None,0,9),("free-row",0x15f,b"\xff\0",1,9),
                                         ("free-storage",0x1e9,b"\x08",0,9)]:
        src = earlier.update_slot(data,1,offset,new) if offset else data
        w = v.play(label,src,earlier.CLAIM,[1740],slot=1)[1740]
        if label=="free-storage":
            require(not count(w,248) and w[0xf462]==9 and progress(w)==(120,0)
                    and not w[0xdc5a],"Deferred storage claim")
        else:
            reward(w,bag,storage)
    w = v.play("again",v.saves["boy-away"],earlier.CLAIM,[1740],slot=1)[1740]
    require(count(w,248)==1 and not w[0xdc5a] and progress(w)==(120,0),"Duplicate Expert Ring")


def decline(v):
    r = v.play("wait","boy-away",WAIT,[3300,3540,4120,4960],save=4170)
    v.block(r[3300],"follow")
    v.block(r[3540],"waitHere")
    for w in [r[4120],v.reload("wait",911,191,(62,60))]:
        require(progress(w)==(56,RETRY) and w[0xdc5a] and not count(w,248),"Wait gave credit")
    r = v.play("wait-retry",v.saves["wait"],"910up 980a 1110:17500:7a",[1030,4790,17550],slot=1)
    v.block(r[1030],"childAway2" if getattr(v.vm,"fourth",False) else "childAway2_0")
    v.boss(r[4790],219,11600)
    reward(r[17550])
    return True


def companion(v):
    # Both Boy IDs work. A stale sixth record outside the active roster
    # must not cause the companion to step out.
    alt = replace(v.starts["boy-member"],identity=32)
    off = starts.seed(v.julian,v.starts["boy-member"])
    off = earlier.update_slot(earlier.update_slot(off,0,0x110,b"\x05"),0,0x209,b"\x01")
    away = "childAway" if getattr(v.vm,"fourth",False) else "childAway_0"
    for key,src,label in [("boy32",alt,"childHere"),("off",off,away)]:
        v.block(v.play(key,src,"920a",[990])[990],label)
    # With the companion on stage, the Temple decision opens later.
    wait = "920a 1050:3247:7a 3400down 3500a 3560:3990:60a"
    r = v.play("wait-m","boy-member",wait,[3350,3540,4200,5020],save=4220)
    v.block(r[3350],"follow")
    v.block(r[3540],"waitHere")
    cast = party(r[3350])
    w = v.reload("wait-m",911,191,(62,60))
    require(9 in cast and party(w)==cast and progress(w)==(56,RETRY) and not count(w,248),
            "Companion changed after waiting")
    r = v.play("member-retry",v.saves["wait-m"],"910up 980a 1110:17500:7a",[1030,4790,17550],slot=1)
    v.block(r[1030],"childHere2")
    v.boss(r[4790],219,11600)
    reward(r[17550])
    require(party(r[17550])==cast,"Companion missing after retry")
    return cast


def loss(v):
    # Fight length changes with field timing. Find the actual defeat,
    # restored Floor 15 and fresh boss in order instead of assuming a turn.
    r = v.play("lost","wanderlust-loss",TALK,list(range(4000,15001,25)))
    states = list(r.values())
    rooms = [word(w,0xd0a7) for w in states]
    require(changes(rooms)[:5]==[921,0,911,920,921],"Missing defeat or retry")
    returned = next((w for w in states if word(w,0xd0a7)==911 and
                     word(w,0xd9aa)==512 and not w[0x76]),None)
    require(returned is not None,"No controllable return after Wanderlust")
    expect(returned,911,191,64,59)
    require(progress(returned)==(56,0) and not count(returned,248),"Defeat gave credit")
    for start in (0,rooms.index(920)):
        w = next((s for s in states[start:] if word(s,0xd0a7)==921 and
                  s[0x1306]==179 and word(s,0x2000)==0x80db and word(s,0x2014)==11600),None)
        require(w is not None,"Missing fresh Wanderlust")
        v.boss(w,219,11600)
        require(progress(w)==(56,0) and not count(w,248),"Credited loss")
    return True


def swords(v):
    key = "floor5-arts"
    r = v.play(key,key,TALK,[900,970,3000,16800,17700],save=16880)
    v.block(r[970],"member")
    v.boss(r[3000],91,4500)
    for w in (r[900],v.reload(key,901,31,(41,51))):
        require(all(w[0xf50a+i//8] & (128>>(i%8)) for i in starts.SWORD_ARTS),"Mastery lost")
        for a in range(0xf000,0xf300,128):
            require(set(starts.SWORD_ARTS)<=set(w[a+55:a+63]) and
                    w[a+71:a+75:2]==bytes([26,17]),"Missing loadout")
            if w is r[900]:
                require(word(w,a+22)==930 and w[a+26:a+28]==bytes([180]*2) and
                        w[a+37:a+42]==bytes([48]*5) and 255 in w[a+55:a+63],"Floor 5 review stats")
    return starts.SWORD_ARTS


def observe(raw,vm,julian,key):
    data = starts.seed(julian,starts.cases(vm)[key])
    boss = key=="boy-away"
    body = (Path(bosses.__file__).with_suffix(".lua").read_text() if boss else "")+"""
hook(0xc0e9fb,function()
    if frame>940 then record("cue",emu.getState()["cpu.a"]&255) end
end)
local last=""
local function stage(n)
    local map=w(0xd0a7)
    if n<940 or (map<918 or map>921) or ptr(0x1300)~=0xff00b1 then return end
    local mask=0
    for i=0,7 do if b(0xd99a+64*i)~=0 then mask=mask|(1<<i) end end
    local key=table.concat({map,mask,b(0x84),b(0xd9e9),w(0xd51b)},".")
    if key~=last then
        record("mark",map,mask,b(0x84),b(0xd9e9),w(0xd51b))
        last=key
    end
end
"""
    end,frames = {"floor5-arts":(2600,[1410,2060,2410,2510]),
                  "tatyana-away":(4000,[1560,1880,2050,2700,3710,3875]),
                  "boy-away":(16600,[1500,2070,3300,3880,4120])}[key]
    rows,after = probe.run("marks-"+key,end,trials.buttons(TALK),body=body,raw=raw,seed=data,
             frames=frames,refresh=field.COLD,observe="stage(n)",
             finish='record("end",w(0xd0a7),b(0xf4fd),b(0xf503),b(0x76))')
    require(data==after,"Cue observation changed battery")
    return rows


def connected(ext,story,julian):
    vm = story.vm
    seed = starts.seed(julian,starts.cases(vm)["boy-open"])
    rows = expedition.run(ext.raw,seed,"walk15",field.COLD,third=True,routes=story.routes)
    require(rows[-2][2]=="hub" and rows[-3][0]=="save","Disconnected walk to Point 3")
    steps = [(int(t),*(int(n,16) for n in values)) for k,t,*values in rows if k=="step"]
    rooms = changes(s[1] for s in steps)
    # The boot approach is fixed through frame 2229, midway through the port.
    require(rooms==[534,594,41,594,907,908,909,910,911,920,921,911,896],"Missing room")
    flags = changes(int(r[2],16) for r in rows if r[0]=="memory")
    pending = changes(int(r[3],16) for r in rows if r[0]=="memory")
    require(flags==[0,*range(32,57,2),120,248] and pending==[0,64,0],"Memory discontinuity")
    events = {s[8] for s in steps if s[7]}
    for key in ["harbor","village","sacrifice","landed","child","chase","follow","bridge",
                "rescue","threat","saved","obtained","reached","lobby"]+[f"dream{i}" for i in range(1,13)]:
        require(3328+vm.labels[key] in events,"Missing event "+key)
    cells = defaultdict(set)
    for route in story.routes:
        cells[896+route["floor"],route["group"]].update(patrols.sweep(route["spawn"],route["path"]*2))
    fights = []
    for t,area,x,y,f,voice,pc,busy,event,actor,hp,n in steps:
        if pc!=0xfea032:
            continue
        require(actor==0x8000+ext.encounters[n]["ids"][0] and hp and (f,voice)==(191,12),
                "Invalid encounter or earlier progress")
        if n!=179:
            require(patrols.distance((x//8,y//8),cells[area,n])<=2,"Contact outside patrol")
        fights.append(dict(frame=t,room=area,group=n,hp=hp))
    require([(f['room'],f['hp']) for f in fights if f['group']==179]==[(921,11600)],"Wanderlust")
    updated = bytes.fromhex(rows[-3][2])
    media.only(seed,updated,1)
    body = traverse.snapshot(updated,1,896,(32,26))
    require(body[starts.PROGRESS-8]&254==248,"Point 3 missing in SRAM")
    keys = trials.buttons("910:936:1up 1140:1430:60a",slot=1)
    cold = retro.play(1610,keys,[900,1610],seed=updated,raw=ext.raw)
    require(cold["save"]==updated,"Continue wrote to media")
    for t,n,x,y in [(900,896,32,26),(1610,911,62,21)]:
        w = cold["ram"][t]
        expect(w,n,191,x,y)
        require(w[0x1f80]==1 and progress(w)==(248,0) and w[0xf501]==200 and
                w[0xf506]==160 and w[0xf507]>>4==12 and w[0xf4b0]>>4==5 and
                count(w,247)==count(w,248)==trials.necklaces(w)==1 and not w[0xdc5a],"Point 3 reentry")
    # Boot the NG+ menu from a fresh copy of the new save. Preserve the source.
    original = media.page(updated,1)
    donor = media.replace(julian,0,media.packet(original,body=media.inspect(original,1)))
    t,keys = media.route(0,0,1)
    fresh = retro.play(t+600,keys,[],seed=donor,raw=ext.raw)["save"]
    media.inspect(media.only(donor,fresh,1),1,0,True)
    result = retro.play(900,trials.buttons("",slot=1),[900],seed=fresh,raw=ext.raw)
    w = result["ram"][900]
    expect(w,592,0,12,58)
    require(result["save"]==fresh and progress(w)==(0,0) and not any(w[0xf501:0xf508]) and
            not w[0xf4da]&32 and not w[0xf4b0]&240 and count(w,248)+w[0xf462]==1 and
            trials.necklaces(w)+w[0xf460]==1 and count(w,247)+w[0xf461]==7,"NG+ reset or ring carryover")
    compatibility.continue_on(ext.stock,fresh,1,592,(12,58))
    return dict(rom=probe.sha(ext.raw),seed=probe.sha(seed),save=probe.sha(updated),plus=probe.sha(fresh),
                rooms=rooms,flags=flags,pending=pending,fights=fights,frames=int(rows[-1][1]),
                inputs=sum(row[0]=="pad" for row in rows),core=cold["binary"],request=cold["request"])


def cues(raw,vm,julian,boss):
    report = {}
    for key,mask,enemy,expected in [("floor5-arts",120,128,[169]),("tatyana-away",28,32,[90,90,8,169])]:
        rows = observe(raw,vm,julian,key)
        marks = [(int(r[1]),*(int(i,16) for i in r[3:])) for r in rows if r[0]=="mark"]
        effects = [(int(r[1]),int(r[2],16)) for r in rows if r[0]=="cue"]
        require([e[1] for e in effects]==expected,"Sound sequence")
        if mask==28:
            a,b = [next(t for t,m,*_ in marks if m==bit) for bit in (4,12)]
            require(31<=b-a<=35 and changes(s[3] for s in marks if 1600<s[0]<1800)==[2,3,0],
                    "Stagger or gesture")
        else:
            require(2 in [s[3] for s in marks] and marks[-1][3]==3,"Courtyard facing")
        visible = changes(m&(mask|enemy) for t,m,*_ in marks if t>effects[-1][0])
        require(visible==[0,mask]*4+[0]+[enemy,0]*4+[enemy],"Partial cast or missing reveal")
        require(any(s[2]==15 and s[0]>effects[-1][0] for s in marks) and any(s[2]==8 for s in marks),"Dimming")
        report[key] = dict(effects=effects,marks=marks)
    rows = observe(raw,vm,julian,"boy-away")
    require(rows[-1][2:]==["38F","78","0","0"],"Incomplete Wanderlust")
    cmds = [r for r in rows if r[0]=="command"]
    proposals = [int(r[8],16) for r in rows if r[0]=="proposal"]
    require(cmds and all(int(r[3],16)==0x80db for r in cmds) and int(cmds[0][6],16)==11600
            and proposals and all(a in boss["attacks"] for a in proposals),"Unexpected Wanderlust action")
    report["wanderlust"] = dict(commands=[int(r[8],16) for r in cmds],proposals=proposals,
                                effects=[int(r[2],16) for r in rows if r[0]=="cue"])
    return report
