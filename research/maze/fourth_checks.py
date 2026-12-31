"""Point 4 acceptance. Boot disposable SRAM and operate with SNES controller inputs."""
from collections import defaultdict
from dataclasses import replace

from enhanced.tests import retro
from enhanced.tests.availability import count
from research import require
from . import (compatibility, expedition, field, ground, patrols, route_test,
               second_checks as earlier, starts, third_checks as prior, traverse, trials)
from .field import media, probe
from .fourth import CLAIMS, DONE, PENDING, POINT, RETRY, STATE, VOICE
from .third_checks import changes, party, TALK
from .trials import expect, word

ATTACK = ("920a 1050:3685:7a "+" ".join(f"{j}down {j+20}a {j+40}a"
          for j in range(4485,4855,75))+" 4935:17300:7a")


def progress(w):
    return w[VOICE]>>4,w[STATE]&6,w[CLAIMS]&12


def reward(w,bag=1,stored=0,pending=False,retry=False):
    expect(w,916,191,62,50)
    current = (progress(w),count(w,242),w[0xf45c],w[0xdc5a])
    flags = (PENDING if pending else 0)|(RETRY if retry else 0)
    require(current==((12,0 if pending else DONE,flags),bag,stored,int(pending)) and
            w[0xd99a] and not w[0xf4a2] and prior.progress(w)==(248,0) and
            count(w,247)==count(w,248)==trials.necklaces(w)==1,f"Shard or previous rewards {current}")


def victory(v,key,branch,bag=1,stored=0):
    member = key=="woods-member"
    r = v.play(key,key,ATTACK if member else TALK,[900,955,1900,4650,17400,18330],save=17500)
    v.block(r[955],branch)
    v.block(r[1900],"flight")
    v.boss(r[4650],169,12600)
    require(word(r[4650],0xd0a7)==922 and r[4650][0x1306]==180,"Zahhak missing")
    cast = party(r[900])
    for w in (r[17400],v.reload(key,916,191,(62,50))):
        reward(w,bag,stored,key=="shard-pending",key=="woods-retry")
        require(party(w)==cast and (9 in cast)==member,"Changed party")
    return dict(branch=branch,party=cast,bag=bag,stored=stored)


def claims(v):
    data = v.saves["shard-pending"]
    for label,offset,new,bag,stored in [("hold",None,None,0,99),("row",0x15f,b"\xff\0",1,99),
                                       ("space",0x1e6,b"\x02",0,99)]:
        src = earlier.update_slot(data,1,offset,new) if offset else data
        w = v.play("claim-"+label,src,earlier.CLAIM,[1740],slot=1)[1740]
        reward(w,bag,stored,label=="hold")
    w = v.play("again",v.saves["woods-away"],earlier.CLAIM,[1740],slot=1)[1740]
    require(count(w,242)==1 and not w[0xdc5a] and progress(w)==(12,DONE,0),"Duplicate Deathshard")
    return True


def decline(v):
    steps = "920a 1050:2850:7a 3050down 3130a 3210:3750:25a"
    r = v.play("refuse20","woods-away",steps,[3000,3160,3900,4850],save=4000)
    v.block(r[3000],"choice20")
    v.block(r[3160],"decline20")
    for w in [r[3900],v.reload("refuse20",916,191,(62,50))]:
        require(progress(w)==(12,0,4) and not count(w,242) and w[0xdc5a],"Decline gave credit")
    r = v.play("retry20",v.saves["refuse20"],"910up 950a 1080:20200:7a",[1000,4260,20350],slot=1)
    v.block(r[1000],"woodsAway2")
    v.boss(r[4260],169,12600)
    reward(r[20350],retry=True)
    return True


def loss(v):
    r = v.play("loss20","zahhak-loss",TALK,[4040,5150,5410,8430])
    require(not word(r[5150],0xd0a7),"No defeat")
    expect(r[5410],916,191,64,49)
    for w in (r[4040],r[8430]):
        v.boss(w,169,12600)
        require(progress(w)==(12,0,0) and not count(w,242),"Loss gave credit")
    return True


def alternates(v):
    for src,event in [(replace(v.starts["woods-member"],identity=32),"woodsHere"),
                      (replace(v.starts["woods-member"],revisit=True),"woodsHere2"),
                      (v.starts["woods-sarah"],"woodsAway")]:
        r = v.play("alt-"+event,src,TALK,[900,955,1920,4290])
        v.block(r[955],event)
        v.block(r[1920],"flight")
        v.boss(r[4290],169,12600)
        require(party(r[900])==party(r[1920]),"Lost member")
    return True


def checkpoint(v):
    destinations = [(916,62,21),(912,112,30),(907,11,87),(902,13,77),(897,30,77),(896,32,23)]
    for i,target in enumerate(destinations+[destinations[-1]]):
        answer = "1410b" if i==6 else "".join(f"{1280+80*j}down " for j in range(i))+f"{1280+80*i}a"
        w = v.play("choice4-"+str(i),"point4","910up 1080a "+answer,[2180])[2180]
        expect(w,target[0],191,*target[1:])
        require(progress(w)==(12,6,0) and count(w,242)==1,"Point 4 downgraded")
    for key,steps,n,x,y in [("keep15",earlier.SEAL,912,112,30),("return15",prior.HOME,896,32,26),
            ("stay15","910up 1080a 1300down 1370down 1450a",911,62,21),
            ("back16",earlier.SEAL,912,112,30),("return20",earlier.SEAL,896,32,26),
            ("stay20","910up 1080a 1200a 1400down 1500a",916,62,21)]:
        src = "point3" if key=="back16" else "point4-seal" if key.endswith("20") else "point3-seal"
        r = v.play(key,src,steps,[1930,2820],save=1980)
        for w in [r[1930],v.reload(key,n,191,(x,y))]:
            expect(w,n,191,x,y)
            require(prior.progress(w)==(248,0) and count(w,248)==1 and
                    progress(w)==((12,6,0) if src=="point4-seal" else (0,0,0)),"Relay lost")
    for retry,label in [(False,"noWish"),(True,"stillWishing")]:
        src = replace(v.starts["point4-seal"],fourth=192,revisit=retry)
        r = v.play(label,src,earlier.SEAL,[990,1940])
        v.block(r[990],label)
        expect(r[1940],916,191)
        require(progress(r[1940])==(12,0,4 if retry else 0),"Early registration")
    return destinations


def fragments(v,story):
    seen = set()
    shared = []
    for i,key in enumerate(ground.ROOMS[16:21],16):
        g,r = story.g[key],story.rooms[key]
        for x,y,dest,tx,ty in r.exits:
            if dest!=895+i:
                continue
            src = replace(v.starts["floor16"],number=896+i,x=x,y=y-1)
            w = v.play(f"reverse-{i}",src,"910down",[1400])[1400]
            expect(w,dest,191,tx,ty)
        if i==20:
            continue
        for t in g.nav["triggers"]:
            if "exit" in t:
                continue
            j = t["action"][1]-53
            xy = g.check(t["xy"])
            alias = (key,xy) in story.aliases or (i==18 and xy in story.aliases.values())
            if j in seen and not alias:
                continue
            pos,step = route_test.approach(g,r,t["xy"])
            x,y = g.check(pos)
            for again in (0,1):
                src = replace(v.starts["floor16"],number=896+i,x=x,y=y,fourth=16*(j-1+again))
                name = f"fragment-{i}-{xy[0]}-{xy[1]}-{again}"
                save = alias and xy[1]>=80 and not again
                data = v.play(name,src,"910"+step+" 1060:1810:60a",[980,1830]+([2730] if save else []),
                              save=1900 if save else None)
                if not again:
                    v.block(data[980],f"forest{j}")
                else:
                    require(not data[980][0x76],"Repeated fragment")
                for w in [data[1830]]+([v.reload(name,914,191,xy)] if save else []):
                    expect(w,896+i,191,*xy)
                    require(progress(w)==(j,0,0) and prior.progress(w)==(248,0) and w[STATE]==200,
                            f"Fragment {j}")
            if alias:
                shared.append(xy)
            seen.add(j)
    require(len(shared)==10 and seen==set(range(1,13)),"Fragment coverage")
    return dict(fragments=sorted(seen),shared=shared)


def earlier_choices(v):
    r = v.play("court-refuse","floor5-arts","920a 1050:2165:7a 2280down 2340a 2400:2740:17a",
               [2370,2850])
    v.block(r[2370],"refuse")
    expect(r[2850],901,15)
    require(not trials.necklaces(r[2850]),"Credited refusal")
    r = v.play("dinner-run","tatyana-away","920a 1050:2983:7a 3053down 3113a 3173:3300:17a",[3200,3500])
    v.block(r[3200],"run")
    expect(r[3500],906,63,46,54)
    require(r[3500][0xf506]&224==32 and not count(r[3500],247) and r[3500][0xdb5a],"Dining refusal")
    return True


def connected(ext,story,julian):
    seed = starts.seed(julian,starts.cases(story.vm)["point3"])
    # A party using only basic attacks can lose a real battle. Only replay
    # an observed defeat with untouched SRAM. Keep every trace and require
    # an uninterrupted victory with all the original checks below.
    defeats = []
    for pause in (680,674,676,682):
        rows = expedition.run(ext.raw,seed,f"walk20-{pause}",field.COLD,fourth=True,
                              routes=story.routes,pause=pause)
        if rows[-2][0]!="result" or rows[-2][2:]!=["loss"]:
            break
        battle = next((r for r in reversed(rows) if r[0]=="step" and r[7]=="FEA032"),None)
        require(battle and rows[-3][0]=="save" and bytes.fromhex(rows[-3][2])==seed,
                "Unexpected reset or changed save on the way to Point 4")
        defeats.append(dict(pause=pause,room=int(battle[2],16),group=int(battle[-1],16),
                            frame=int(rows[-2][1])))
    require(rows[-2][2]=="hub" and rows[-3][0]=="save","Disconnected walk to Point 4")
    steps = [(int(t),*(int(n,16) for n in values)) for k,t,*values in rows if k=="step"]
    rooms = changes(s[1] for s in steps)
    require(rooms==[912,913,914,915,916,922,916,896],"Missing room")
    marks = changes([int(n,16) for n in row[2:]] for row in rows if row[0]=="wood")
    require(marks==[[i*16,200,0] for i in range(13)]+
            [[192,200,8],[192,204,8],[192,204,0],[192,206,0]],"Woodland state discontinuity")
    events = {s[8] for s in steps if s[7]}
    for key in ["woods","woodsAway","meadow","flight","choice20","help","safe","return20",
                "shard","gotShard","register","endTrial","lobby"]+[f"forest{i}" for i in range(1,13)]:
        require(3328+story.vm.labels[key] in events,"Missing event "+key)
    cells = defaultdict(set)
    for route in story.routes:
        cells[896+route["floor"],route["group"]].update(patrols.sweep(route["spawn"],route["path"]*2))
    fights = []
    for t,area,x,y,f,voice,pc,busy,event,actor,hp,n in steps:
        if pc!=0xfea032:
            continue
        require(actor==0x8000+ext.encounters[n]["ids"][0] and hp and (f,voice)==(191,12),
                "Invalid encounter or earlier progress")
        if n!=180:
            require(patrols.distance((x//8,y//8),cells[area,n])<=2,"Contact outside patrol")
        fights.append(dict(frame=t,room=area,group=n,hp=hp))
    require([(f['room'],f['hp']) for f in fights if f['group']==180]==[(922,12600)],"Zahhak")
    updated = bytes.fromhex(rows[-3][2])
    media.only(seed,updated,1)
    body = traverse.snapshot(updated,1,896,(32,26))
    require(body[starts.PROGRESS-4]==206,"Point 4 missing in SRAM")
    keys = trials.buttons("910:936:1up 1140:1430:60a",slot=1)
    cold = retro.play(1610,keys,[900,1610],seed=updated,raw=ext.raw)
    require(cold["save"]==updated,"Continue wrote to media")
    for t,n,x,y in [(900,896,32,26),(1610,916,62,21)]:
        w = cold["ram"][t]
        expect(w,n,191,x,y)
        require(w[0x1f80]==1 and prior.progress(w)==(248,0) and progress(w)==(12,6,0) and
                w[0xf506]==160 and w[0xf507]>>4==12 and w[0xf4b0]>>4==5 and
                count(w,242)==count(w,247)==count(w,248)==trials.necklaces(w)==1 and
                not w[0xdc5a],"Point 4 reentry")
    original = media.page(updated,1)
    donor = media.replace(julian,0,media.packet(original,body=media.inspect(original,1)))
    t,keys = media.route(0,0,1)
    # This opening reaches the forest earlier than the ordinary control.
    # Save at the landing before the first wandering wolf reaches Julian.
    keys = {n-(195 if n>=t+50 else 0):k for n,k in keys.items() if n>=t+50 or n<t-195}
    fresh = retro.play(t+455,keys,[],seed=donor,raw=ext.raw)["save"]
    media.inspect(media.only(donor,fresh,1),1,0,True)
    result = retro.play(900,trials.buttons("",slot=1),[900],seed=fresh,raw=ext.raw)
    w = result["ram"][900]
    expect(w,592,0,12,58)
    require(result["save"]==fresh and prior.progress(w)==(0,0) and progress(w)==(0,0,0)
            and not any(w[0xf501:0xf508]) and not w[0xf4da]&32 and not w[0xf4b0]&240 and
            count(w,248)+w[0xf462]==1 and trials.necklaces(w)+w[0xf460]==1 and
            count(w,247)+w[0xf461]==7 and count(w,242)+w[0xf45c]==1,"NG+ reset or carryover")
    # A wolf can touch the party before frame 900 on the Enhanced control.
    control = retro.play(870,trials.buttons("",slot=1),[870],seed=fresh,raw=ext.stock)
    require(control["save"]==fresh and compatibility.status(control["ram"][870])==
            (0xff00b1,592,96,464,0,1),"Enhanced control did not resume the ordinary NG+ slot")
    return dict(rom=probe.sha(ext.raw),seed=probe.sha(seed),save=probe.sha(updated),plus=probe.sha(fresh),
                rooms=rooms,states=marks,fights=fights,frames=int(rows[-1][1]),pause=pause,defeats=defeats,
                inputs=sum(row[0]=="pad" for row in rows),core=cold["binary"],request=cold["request"])


def dinner(v):
    key = "tatyana-away"
    r = v.play(key,key,TALK,[955,1500,4550,16800,17700],save=16880)
    v.block(r[955],"absent")
    v.block(r[1500],"dinner")
    v.boss(r[4550],43,8600)
    earlier.verify_ring(r[16800])
    earlier.verify_ring(v.reload(key,906,63,(46,54)))
    return True
