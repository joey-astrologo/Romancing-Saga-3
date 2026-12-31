"""Controller replays for the private second relay. Each starts with disposable SRAM."""
from dataclasses import replace
from pathlib import Path

from enhanced.tests import retro
from enhanced.tests.availability import count
from research import require
from . import (bosses, compatibility, expedition, field, ground, patrols,
               route_test, second, starts, traverse, trials, visits)
from .field import probe, media
from .trials import expect, word

TALK = "920a 1050:15300:7a"
REFUSE = "920a 1050:2740:7a 2870down 3000a 3100:3500:60a"
CLAIM = "910up 980a 1080:1550:55a"
SEAL = "910up 1080:1750:60a"
RESUME = "910up 1080:1710:50a"


def verify_ring(w,bag=1,vault=0):
    expect(w,906,63,46,54)
    actual = (count(w,247),w[0xf461],w[0xf506]&224,w[0xdb5a])
    pending = bag==0 and vault==9
    require(actual==(bag,vault,96 if pending else 160,int(pending)) and w[0xd99a]
            and w[0xf4da]&32 and not w[0xf4a2] and not count(w,139),
            f"Ring or workshop state {actual} {w[0xf4da]:02x} {w[0xf4a2]:02x}")


def update_slot(seed,slot,offset,data):
    old = media.page(seed,slot)
    body = bytearray(media.inspect(old,slot))
    body[offset:offset+len(data)] = data
    return media.replace(seed,slot,media.packet(old,slot,body=body))


def victory(v,key,branch,bag=1,vault=0):
    r = v.play(key,key,TALK,[955,1500,3500,15350,16200],save=15400)
    v.block(r[955],branch)
    v.block(r[1500],"dinner")
    require(r[955][0xf48b]>>4==(10 if v.starts[key].identity else 0),"Membership flag")
    v.boss(r[3500],43,8600)
    verify_ring(r[15350],bag,vault)
    verify_ring(v.reload(key,906,63,(46,54)),bag,vault)
    return dict(flag=r[955][0xf48b]>>4,branch=branch,bag=bag,storage=vault)


def inventory(v):
    data = v.saves["ring-pending"]
    w = v.play("still-pending",data,CLAIM,[1620],slot=1)[1620]
    verify_ring(w,0,9)
    free = update_slot(data,1,0x15f,b"\xff\0")
    w = v.play("collect-ring",free,CLAIM,[1680],slot=1)[1680]
    verify_ring(w,1,9)
    source = v.saves["tatyana-away"]
    w = v.play("repeat-ring",source,CLAIM,[1650],slot=1)[1650]
    require(count(w,247)==1 and not w[0xdb5a] and w[0xf506]&224==160,"Double collection")
    for row,vault,expected in [(2,0,(3,0)),(9,8,(9,9))]:
        src = starts.seed(v.julian,replace(v.starts["ring-pending"],vault=vault,family=96))
        src = update_slot(src,0,0x123,bytes((247,row)))
        r = v.play(f"ring-stack-{row}",src,"920a 1130:1550:60a",[1650])[1650]
        require((count(r,247),r[0xf461])==expected and r[0xf506]&224==160,
                f"Ring stack {row}: {count(r,247)} {r[0xf461]} {r[0xf506]}")


def refusal(v):
    key = "family-decline"
    w = v.play(key,"tatyana-away",REFUSE,[2800,3050,3540,4420],save=3600)
    v.block(w[2800],"siblings")
    v.block(w[3050],"run")
    for r in (w[3540],v.reload(key,906,63,(46,54))):
        expect(r,906,63,46,54)
        require(r[0xf506]&224==32 and not r[0xf4da]&32 and r[0xdb5a] and
                not count(r,247),"Refusal changed the reward")
    w = v.play("family-retry-win",v.saves[key],"910up 980a 1110:15800:7a",
               [1020,1650,3620,15900],slot=1)
    v.block(w[1020],"absent2_0")
    v.boss(w[3620],43,8600)
    verify_ring(w[15900])


def loss(v):
    r = v.play("family-loss","taotie-loss",TALK,[3500,6100,6400,6470,8860])
    require(word(r[6100],0xd0a7)==0,"Missing game over")
    expect(r[6400],906,63,48,53)
    require(not r[6400][0xf4da]&32 and not r[6400][0xf506]&224 and not count(r[6400],247),
            "Loss committed rewards")
    for t in (3500,8860):
        v.boss(r[t],43,8600)


def membership(v):
    for n in (18,*range(33,41)):
        for state,label in [(0,"present"),(32,"present2")]:
            src = replace(v.starts["tatyana-member"],family=state,identity=n)
            w = v.play(f"member-{n}-{state}",src,"920a",[960])[960]
            v.block(w,label)
            require(w[0xf280]==n and w[0xf48b]>>4==10,"Unexpected alias")
    src = starts.seed(v.julian,v.starts["tatyana-member"])
    # Keep a stale identity outside the active count. No inactive party
    # row or saved name can enable the present-member reading.
    src = update_slot(update_slot(src,0,0x110,b"\x05"),0,0x20e,b"\x10")
    w = v.play("dismissed",src,"920a",[960])[960]
    v.block(w,"absent_0")
    require(w[0xf319]==5 and w[0xf48b]>>4==1,"Dismissed fixture")


def relays(v):
    r = v.play("go-on","floor6","910up 1120:1390:60a",[1620])
    expect(r[1620],902,63,13,77)
    for state in (0,32,96):
        src = replace(v.starts["seal-low"],family=state)
        w = v.play(f"silent-{state}",src,SEAL,[980,1900])
        v.block(w[980],"silent_0")
        expect(w[1900],906,63)
    for gate in range(16):
        src = replace(v.starts["seal-low"],gate=gate)
        w = v.play(f"gate-{gate}",src,SEAL,[900,980,1900])
        v.block(w[980],"closed_0" if gate<5 else "cleared")
        expect(w[1900],896,191,32,26)
        require(w[900][0xf4b0]>>4==gate and len({r[0xf4b0] for r in w.values()})==1,
                "Abyss Gate or adjacent flag changed")
    for key,stop in (("seal-low",1250),("seal-open",1190)):
        w = v.play(key,key,f"910up 1080:{stop}:60a 1500down 1610a",[1800,2850])[2850]
        expect(w,906,191,46,21)
        require(not w[0xdb5a],"Completed memory respawned")
    for tag,steps,dest,x,y in [("two",RESUME,906,46,21),
                               ("one","910up 1080a 1250down 1350a",902,13,77),
                               ("reset","910up 1080a 1250down 1350down 1450a",897,30,77),
                               ("cancel","910up 1080a 1250b",896,32,23)]:
        w = v.play("resume-"+tag,"point2",steps,[1720])[1720]
        expect(w,dest,191,x,y)
        require(w[0xf506]&224==160 and w[0xf501]>>4==12,"Progress downgraded")


def floors(v,story):
    seen = set()
    for i,key in enumerate(ground.ROOMS[6:11],6):
        g = story.g[key]
        r = story.rooms[key]
        for x,y,dest,tx,ty in r.exits:
            if dest==896+i or dest not in range(901,907):
                continue
            delta = 1 if dest>896+i else -1
            step = "up" if delta==1 else "down"
            w = v.play(f"door-{i}-{step}",starts.Start(896+i,x,y+delta,63,12),
                       "910"+step,[1330])[1330]
            expect(w,dest,63,tx,ty)
        for trigger in g.nav["triggers"]:
            if 'exit' in trigger or i==10:
                continue
            j = trigger["action"][1]-29
            if j in seen:
                continue
            seen.add(j)
            pos,step = route_test.approach(g,r,trigger["xy"])
            x,y = g.check(pos)
            source = starts.Start(896+i,x,y,63,12,echoes=j-1)
            for again in (0,1):
                src = replace(source,echoes=j-1+again)
                w = v.play(f"echo-{j}-{again}",src,"910"+step+" 1060:1810:60a",[980,1830])
                if not again:
                    v.block(w[980],f"echo{j}a")
                else:
                    require(not w[980][0x76],"Repeated echo")
                require(w[1830][0xf501]>>4==j and not w[1830][0x76] and
                        w[1830][0xf507]>>4==12,f"Echo {j}")
    require(seen==set(range(1,13)),"Missing second memory fragment")


def sword_start(v):
    """Use the equipped greatsword arts, then commit and reload the result in slot 2."""
    key = "floor5-arts"
    commands = " ".join(f"{t}down {t+20}down {t+40}a {t+60}a" for t in range(3000,3500,100))
    steps = f"920a 1060:2760:60a {commands} 3460:8040:7a"
    r = v.play(key,key,steps,[900,970,2990,8050,8950],save=8100)
    expect(r[900],901,7,43,52)
    v.block(r[970],"member")
    v.boss(r[2990],91,4500)
    loaded = v.reload(key,901,31,(41,51))
    party = range(0xf000,0xf300,128)
    for w in (r[900],r[8050],loaded):
        require(all(w[0xf50a+i//8] & (128>>(i%8)) for i in starts.SWORD_ARTS),"Lost mastery")
        for a in party:
            require(set(starts.SWORD_ARTS)<=set(w[a+55:a+63]) and
                    w[a+71:a+75:2]==bytes([26,17]),"Missing sword loadout")
    require(all(word(r[900],a+22)==650 and r[900][a+37]==26 and 255 in r[900][a+55:a+63]
                for a in party),"No room for growth or sparks")
    require(trials.necklaces(loaded)==1 and any(word(loaded,a+22)>650 for a in party)
            and any(loaded[a+37]>26 for a in party),"Missing prize or growth after reload")


def story_cases(v,story):
    cases = [("tatyana-away","absent_0"),("tatyana-member","present"),
             ("tatyana-alias","present"),("taotie-retry","absent2_0"),
             ("ring-storage","absent_0",0,1),("ring-pending","absent_0",0,9)]
    tasks = [(key[0],victory,(v,*key)) for key in cases]
    tasks += [(fn.__name__,fn,(v,)) for fn in (refusal,loss,membership,relays,sword_start)]
    tasks.append(("second-doors",floors,(v,story)))
    results = {}
    route_test.batch(tasks,results)
    inventory(v)
    return results


def taotie(raw,seed,index):
    # Pin just the starting position in the native random stream. The
    # battle, eligibility, all competing columns and grant code still run.
    body = Path(bosses.__file__).with_suffix(".lua").read_text()+"""
hook(0xc2e0a8,function()
    assert(b(0x1306)==178)
    local mem=emu.memType.snesWorkRam
    emu.write(0x914,%d,mem)
    emu.write(0x915,0,mem)
    record("start",w(0x914))
end)
"""%index
    screens = [985,1370,1550,2210,2640,2740,3090,3200,3330,3800] if not index else []
    body += """
local seen={}
local function dinner(n)
    if w(0xd0a7)~=919 or ptr(0x1300)~=0xff00b1 or n<6000 then return end
    if b(0xda1a)~=0 and b(0xda5a)~=0 and b(0xda9a)~=0 and not seen.family then
        seen.family=n
        record("family",n)
    end
end
"""
    rows,after = probe.run(f"taotie-{index}",15500,trials.buttons(TALK),body=body,
        frames=screens,seed=seed,raw=raw,refresh=field.COLD,observe="dinner(n)",
        finish='record("home",w(0xd0a7),b(0xf506),b(0xf4da),hex(0xf32a,64),b(0x76))')
    require(seed==after and rows[-1][0]=="home","Incomplete reward tape")
    _,_,room,family,recipe,items,busy = rows[-1]
    bag = bytes.fromhex(items)
    expected = {0:[],16:[232],31:[116],73:[214]}[index]
    prizes = [int(r[2],16) for r in rows if r[0]=="prize"]
    rolls = [int(r[4],16) for r in rows if r[0]=="roll"]
    proposals = [int(r[8],16) for r in rows if r[0]=="proposal"]
    require((room,family,recipe,busy)==("38A","A0","20","0") and
            [r[0] for r in rows].count("family")==1 and [r[0] for r in rows].count("start")==1
            and prizes==expected and sorted(i for i in bag[::2] if i!=255)==sorted([246,247]+expected)
            and rolls==[232,116,214][:len(rolls)] and len(rolls)=={0:3,16:1,31:2,73:3}[index]
            and proposals and set(proposals)<={8,16,42,229,123,38,142,152},
            f"Drop {index}: {rows[-1]} {proposals} {prizes} {rolls}")
    return dict(proposals=proposals,rolls=rolls,prizes=prizes,screens=screens,
                restored=next(int(r[1]) for r in rows if r[0]=="family"))


def connected(ext,story,julian,previous=None):
    from collections import defaultdict
    cells = defaultdict(set)
    for route in story.routes:
        points = list(map(tuple,route["path"]))
        cells[896+route["floor"],route["group"]].update(
            patrols.sweep(tuple(route["spawn"]),points*2))
    source = expedition.starter(julian,story.vm)
    rows = expedition.run(ext.raw,source,"walk10",field.COLD,second=True)
    report = expedition.milestones(rows,story.vm,ext.encounters,patrols=cells)
    updated = bytes.fromhex(rows[-3][2])
    media.only(source,updated,1)
    body = traverse.snapshot(updated,1,896,(32,26))
    require(body[starts.PROGRESS]==191 and body[starts.VOICES]>>4==12,"Uncommitted progress")
    keys = trials.buttons("910:936:1up 1140:1430:60a",slot=1)
    cold = retro.play(1570,keys,[900,1570],seed=updated,raw=ext.raw)
    require(cold["save"]==updated,"Cold read changed the expedition")
    for t,n,x,y in [(900,896,32,26),(1570,906,46,21)]:
        w = cold["ram"][t]
        expect(w,n,191,x,y)
        require(w[0x1f80]==1 and w[0xf507]>>4==12 and w[0xf501]==200 and w[0xf506]==160
                and w[0xf4da]==32 and count(w,247)==trials.necklaces(w)==1
                and not any(w[0xf460:0xf462]) and not w[0xd9da if t==900 else 0xdb5a],
                "Lost checkpoint state")
    # Give the restart a free destination in a disposable copy.
    original = media.page(updated,1)
    donor = media.replace(julian,0,media.packet(original,body=media.inspect(original,1)))
    t,keys = media.route(0,0,1)
    fresh = retro.play(t+600,keys,[],seed=donor,raw=ext.raw)["save"]
    media.inspect(media.only(donor,fresh,1),1,0,True)
    # A nearby patrol can start combat at frame 800. Sample after the
    # field is live. Compare the roster and spawn before random movement.
    reload = retro.play(900,trials.buttons("",slot=1),[660,720,900],seed=fresh,raw=ext.raw)
    w = reload["ram"][720]
    expect(w,592,0,12,58)
    # The review fixture had one Mage Ring equipped on each of six actors.
    require(reload["save"]==fresh and not any(w[0xf501:0xf508]) and not w[0xf4da]&32
            and trials.necklaces(w)+w[0xf460]==1 and count(w,247)+w[0xf461]==7,"NG+ carryover")
    control = retro.play(900,trials.buttons("",slot=1),[660,720,900],seed=fresh,raw=ext.stock)
    expect(control["ram"][720],592,0,12,58)
    require(control["save"]==fresh and trials.state(w)==trials.state(control["ram"][720]) and
            w[0xf000:0xf300]==control["ram"][720][0xf000:0xf300] and
            all(reload["ram"][660][p:p+4]==control["ram"][660][p:p+4]
                for p in range(0xd9aa,0xddaa,64)),"Opening field or party diverged after NG+")
    report["opening900"] = [trials.state(t["ram"][900]) for t in (control,reload)]
    if previous is not None:
        prior = retro.play(900,trials.buttons("",slot=1),[660,720,900],seed=fresh,raw=previous)
        require(prior["save"]==fresh and all(trials.state(w)==trials.state(prior["ram"][t]) and
                w[0xd99a:0xdd9a]==prior["ram"][t][0xd99a:0xdd9a] for t,w in reload["ram"].items()),
                "NG+ opening changed since Point 2")
        report["previous900"] = trials.state(prior["ram"][900])
    report.update(seed=probe.sha(source),save=probe.sha(updated),rom=probe.sha(ext.raw),
                  reload={t:trials.state(w) for t,w in cold["ram"].items()},
                  plus=probe.sha(fresh),core=cold["binary"],request=cold["request"])
    return report


def door(raw,g,julian,floor):
    from PIL import Image,ImageChops
    xy, = (e["source_cells"][0] for e in g.nav["exits"] if e["mode"]==0)
    x,y = g.check(xy)
    src = starts.seed(julian,starts.Start(896+floor,x,y+1,7))
    tag = f"threshold-{floor}"
    rows,after = probe.run(tag,1120,trials.buttons("920up"),seed=src,raw=raw,
        frames=[905,927,935,1100],refresh=field.COLD,body="""
hook(0xc0e9fb,function()
    if frame>905 and frame<940 then record("cue",emu.getState()["cpu.a"]&255) end
end)
hook(0xff1a8c,function()
    if frame>905 and frame<940 then record("panel",emu.getState()["cpu.a"]&255) end
end)
""",finish='record("room",w(0xd0a7))')
    require(src==after and rows==[["cue","920","53"],["panel","920","DF"],
            ["room","1120",f"{897+floor:X}"]],f"Door {floor} {rows}")
    with Image.open(probe.TEST/tag/"905.png") as old, Image.open(probe.TEST/tag/"927.png") as new:
        box = ImageChops.difference(old.convert("RGB"),new.convert("RGB")).getbbox()
        require(box and box[2]-box[0]>=23 and box[3]-box[1]>=39,f"Panel {floor} {box}")
    return dict(cue=83,change=box,position=(x,y))


def motion(raw,vm,julian,key):
    src = starts.seed(julian,starts.cases(vm)[key])
    rows,after = probe.run("march-"+key,1730,trials.buttons("920a 1060:1400:60a"),
        seed=src,raw=raw,refresh=field.COLD,frames=[1295,1420,1550],observe="""
if n>=1150 and w(0xd0a7)==918 then
    local group={}
    for i=1,6 do group[i]=w(0xd9aa+64*i) end
    record("walk",w(0xd93f),w(0xd941),table.unpack(group))
end""")
    changes = []
    for _,t,u,v,*pos in rows:
        x,*others = [int(a,16) for a in pos]
        if not changes and x!=32:
            continue
        require(u==v=="0" and others==[x-16,x-32]+[320-x]*3,"March separation or camera drift")
        if not changes or changes[-1][1]!=x:
            changes.append((int(t),x))
    require(src==after and [x for t,x in changes]==list(range(32,129)) and
            all(t-u==3 for (t,_),(u,_) in zip(changes[2:],changes[1:])),f"Judder {key}")
    return dict(first=changes[1][0],last=changes[-1][0],steps=len(changes)-1)


def polish(ext,story,julian):
    tasks = [(f"door-{i}",door,(ext.raw,story.g[ground.ROOMS[i]],julian,i)) for i in second.DOORS]
    tasks += [(k,motion,(ext.raw,story.vm,julian,k)) for k in ("khalid-member","nymph-retry")]
    results = {}
    route_test.batch(tasks,results)
    return results


def lead(v,index):
    """Keep each native opening party and leader, borrowing just the review landing."""
    _,opening = media.start(index,raw=v.ext.raw)
    actor = media.ACTORS[index]
    party = media.inspect(media.page(opening,0),0)
    size = party[0x110]
    for key,variant in [("tatyana-away","absent"),("taotie-retry","absent2"),("seal-low","closed")]:
        template = starts.seed(v.julian,v.starts[key])
        source = visits.relocate(opening,template)
        def flags(body):
            goals = media.inspect(media.page(template,0),0)
            for pos in [starts.PROGRESS-4,starts.PROGRESS+1,0x233]:
                body[pos] = goals[pos]
        source = visits.revise(source,flags)
        w = v.play(f"{key}-hero-{actor}",source,"910up" if variant=="closed" else "920a",[970])[970]
        label = f"{variant}_{actor}"
        v.block(w,label if label in v.vm.labels else variant+"_0")
        require(w[0xf319]==size and w[0xf000:0xf000+128*size:128]==party[2:2+41*size:41],
                "Changed party on "+key)
    return actor
