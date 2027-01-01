"""Cold world-map entry and connected five- or ten-floor play, with no live state edits."""
from dataclasses import replace
from itertools import groupby
from pathlib import Path

from enhanced.tests import retro
from enhanced.tests.boards import save_keys
from research import OUT,require
from tools import survey
from . import ground,field,traverse,trials,starts
from .field import probe,media


def cautious(g,open_cells,a,b,floor,routes):
    """Prefer skirting patrols when walking five late floors on one battery."""
    import heapq
    from . import patrols
    cells = set()
    for r in routes:
        if r["floor"]==floor:
            cells.update(ground.point(g.name,p,True) for p in patrols.sweep(r["spawn"],r["path"]*2))
    near = {(x+u,y+v) for x,y in cells for u,v,_ in traverse.DIRECTIONS}
    cost = {a:0}
    todo = [(0,a)]
    prev = {}
    h,w = open_cells.shape
    while todo:
        t,p = heapq.heappop(todo)
        if p==b:
            seq = []
            while p!=a:
                parent,key = prev[p]
                seq.append((key,p))
                p = parent
            return seq[::-1]
        if t!=cost[p]:
            continue
        for dx,dy,key in traverse.DIRECTIONS:
            x,y = z = p[0]+dx,p[1]+dy
            if 0<=x<w and 0<=y<h and open_cells[y,x]:
                d = t+1+50*(z in cells)+8*(z in near)
                if d<cost.get(z,10**9):
                    prev[z] = p,key
                    cost[z] = d
                    heapq.heappush(todo,(d,z))
    raise ValueError("Unreachable checkpoint")


def directions(second=False,third=False,routes=(),fourth=False):
    rooms = {}
    for i,name in enumerate(ground.ROOMS[1:21 if fourth else 16 if third else 11 if second else 6],1):
        g = ground.read(name)
        start = ground.STARTS[name]
        if i==20:
            legs = [(916,start,(58,41)),(1916,(58,42),(58,8))]
        elif i==15:
            legs = [(911,start,(58,51)),(1911,(58,52),(58,8))]
        elif i==5:
            legs = [(901,start,(37,44)),(1901,(37,43),(37,8))]
        elif i==10:
            legs = [(906,start,(44,45)),(1906,(44,46),(44,8))]
        else:
            dest, = (tuple(e["source_cells"][0]) for e in g.nav["exits"] if e["mode"]==0)
            legs = [(896+i,start,dest)]
        for area,a,b in legs:
            keys = {}
            # Floor 8 has its entrance a single step south of spawn.
            # A walkable exit is not a shortcut through a wall.
            open_cells = g.reached.copy()
            for edge in g.nav["exits"]:
                for x,y in edge["source_cells"]:
                    if (x,y)!=b:
                        open_cells[y,x] = False
            path = cautious(g,open_cells,a,b,i,routes) if i>10 else traverse.path(open_cells,a,b)
            for button,cell in path:
                x,y = ground.point(name,a)
                keys[128*y+x] = button
                a = cell
            if area==916:
                # Talk from two cells away, including the lateral approach.
                for p in ((56,41),(60,41),(58,43)):
                    u,v = g.check(p)
                    keys[128*v+u] = "a"
            if area in (901,906,911,916):
                x,y = ground.point(name,(37,43) if area==901 else (44,46) if area==906 else (58,52) if area==911 else (58,42))
                keys[128*y+x] = "a"
            rooms[area] = keys
    return rooms


def paths(second=False,third=False,routes=(),fourth=False):
    chunks = [f"[{area}]="+probe.lua(keys)
              for area,keys in directions(second,third,routes,fourth).items()]
    return "local paths={"+",".join(chunks)+"}\n"


def run(raw,seed,tag="original",refresh=False,*,second=False,third=False,routes=(),fourth=False,pause=0):
    folder = OUT.resolve()/"maze-expedition"/tag
    folder.mkdir(exist_ok=True,parents=True)
    script = folder/"walk.lua"
    keys = trials.buttons(trials.TRAVEL+" 1840:2150:1up 2200a")
    save = {t-890:k for t,k in save_keys(0,1).items() if t>=890}
    body = Path(__file__).with_suffix('.lua').read_text()
    if third:
        keys = trials.buttons("910up 1060:2230:7a")
        body = "local third=true\n"+body
    if fourth:
        keys = trials.buttons("910up 1060:1400:7a")
        body = f"local fourth=true\nlocal pause={int(pause)}\n"+body
    if second:
        body = "local second=true\n"+body
    script.write_text((probe.ROOT/"tests/mesen/routes.lua").read_text()+paths(second,third,routes,fourth)+
                      "local approach="+probe.lua(keys)+"\nlocal menu="+probe.lua(save)+"\n"+
                      body)
    trace = survey._capture(raw,script,folder,fixture=True,seed=seed,scenario="walk-"+tag,
                            timeout=950,refresh=refresh)
    return [line.split() for line in trace.splitlines()]


def starter(julian,vm):
    """Reproduce the 01 map packet without opening a personal or playtest save."""
    seed = starts.seed(julian,starts.cases(vm)["map"])
    page = media.page(seed,0)
    body = bytearray(media.inspect(page,0))
    # The walking phase of the lead actor varies with the opening. Choose
    # the standing frame used by the first review session before sealing.
    body[starts.ACTORS+16] &= 127
    return media.replace(seed,0,media.packet(page,body=body))


def milestones(rows,vm,groups,*,patrols=None):
    require(len(rows)>=3 and rows[-1][0]=="DONE" and rows[-2][0]=="result" and
            rows[-2][2:]==["hub"] and rows[-3][0]=="save" and
            rows[-3][1]==rows[-2][1]==rows[-1][1],"Unfinished expedition")
    steps = [(int(t),*(int(x,16) for x in values)) for kind,t,*values in rows if kind=="step"]
    require(all(len(s)==12 for s in steps) and all(a[0]<b[0] for a,b in zip(steps,steps[1:])),
            "Malformed step trace")
    def changes(i):
        return [k for k,_ in groupby(s[i] for s in steps)]
    second = getattr(vm,"second",False)
    rooms = [896,897,898,899,900,901,918,901]
    bosses = [(176,896,7200),(177,918,4500)]
    if second:
        rooms += [902,903,904,905,906,919,906]
        bosses.append((178,919,8600))
        flags = [tuple(int(x,16) for x in row[2:]) for row in rows if row[0]=="progress"]
        def sequence(i):
            return [k for k,_ in groupby(r[i] for r in flags)]
        require(sequence(0)==[0,96,160] and sequence(1)==[0]+list(range(8,201,16))
                and sequence(2)==[0] and sequence(3)==[0,32],"Second chapter discontinuity")
    require(changes(1)==rooms+[896],"Disconnected room sequence")
    require(changes(4)==[1,3,7,79,31,63]+([191] if second else [])
            and changes(5)==list(range(13)),"Story discontinuity")
    require(steps[-1][2:4]==(256,208) and steps[-1][6:8]==(0xff00b1,0),"Hub not active")
    seen = {s[8] for s in steps if s[7]}
    labels = ["sphinx","accept","guardian","arrival_0","member","scene","protect","princess",
              "prize","oath2","item","relay","return","lobby"]+[f"voice{i}a" for i in range(1,13)]
    if second:
        labels += ["checkpoint","family","absent_0","meal","dinner","siblings","confront",
                   "truth","home","ring","bag","cleared","closed_0","back"]
        labels += [f"echo{i}a" for i in range(1,13)]
    missing = [k for k in labels if 0xd00+vm.labels[k] not in seen]
    require(not missing,f"Missing events {missing}")
    fights = []
    for t,area,x,y,flags,voice,pc,busy,event,actor,hp,number in steps:
        if pc!=0xfea032:
            continue
        require(number in groups and actor==0x8000+groups[number]['ids'][0] and hp>0,
                f"Invalid group {number} at frame {t}")
        fights.append(dict(frame=t,room=area,cell=[x//8,y//8],group=number,
                           leader=actor&8191,hp=hp,flags=flags))
    require([(f["group"],f["room"],f["hp"]) for f in fights if 176<=f["group"]<=178]==
            bosses,"Boss coverage")
    contacts = [f for f in fights if not 176<=f["group"]<=178]
    if patrols is None:
        require({f["room"] for f in contacts}==set(range(897,902)),"Battle coverage")
    else:
        # With fixed routes a player can avoid an entire floor of encounters.
        # Require genuine contact with the correct route on every observed fight.
        require(contacts,"No patrol contacts")
        for f in contacts:
            x,y = f["cell"]
            cells = patrols[f["room"],f["group"]]
            f["nearest"] = min(abs(x-u)+abs(y-v) for u,v in cells)
            require(f["nearest"]<=2,"Encounter outside patrol")
    return dict(frames=int(rows[-1][1]),rooms=changes(1),flags=changes(4),voices=changes(5),
                fights=fights,events=labels,inputs=sum(row[0]=="pad" for row in rows))


def connected(ext,vm,julian,tag,*,patrols=None):
    source = starter(julian,vm)
    rows = run(ext.raw,source,tag,field.COLD)
    report = milestones(rows,vm,ext.encounters,patrols=patrols)
    updated = bytes.fromhex(rows[-3][2])
    media.only(source,updated,1)
    body = traverse.snapshot(updated,1,896,(32,26))
    require(body[starts.PROGRESS]==63 and body[starts.VOICES]>>4==12,"Uncommitted progress")
    keys = trials.buttons("910:936:1up 1140:1430:60a",slot=1)
    cold = retro.play(1570,keys,[900,1570],seed=updated,raw=ext.raw)
    require(cold['save']==updated,"Cold read wrote to media")
    for t,n,x,y in [(900,896,32,26),(1570,901,41,17)]:
        w = cold['ram'][t]
        trials.expect(w,n,63,x,y)
        require(w[0x1f80]==1 and w[0xf507]>>4==12 and trials.necklaces(w)==1 and
                not w[0xf460] and not w[0xf4a2] and not w[0xd9da if t==900 else 0xdc5a],
                f"Stale boss, reward or progress after Continue {trials.state(w)}")
    report.update(seed=probe.sha(source),save=probe.sha(updated),rom=probe.sha(ext.raw),
                  reload={t:trials.state(w) for t,w in cold["ram"].items()},
                  core=cold["binary"],request=cold["request"])
    return report


def retries(v):
    # A loss must reach the title and admit another full-HP attempt with
    # no boss credit and no SRAM write. The two retries use normal power.
    for k,start,steps,times,enemy,hp,flags in [
        ("guardian","loss",trials.CHALLENGE+" 7400:8200:7a",(1550,7400,7700,8000),252,7200,1),
        ("memory",replace(v.starts["khalid-member"],strong=False),trials.WISH+" 6100:8200:7a",
         (2900,6100,6400,7750),91,4500,7)]:
        ram = v.play("retry-loss-"+k,start,steps,times)
        first,lost,reload,last = (ram[t] for t in times)
        require(not trials.word(lost,0xd0a7),"No observed defeat")
        trials.expect(reload,896 if enemy==252 else 901,flags)
        for w in (first,last):
            v.boss(w,enemy,hp)
            require(w[0xf505]==flags and not trials.necklaces(w),"Loss gave credit")
    # Refuse, save in game, cold boot slot 2, change the answer and win.
    r = v.play("decline-save","khalid-member",trials.DECLINE,[2680,3500],save=2710)
    trials.expect(r[2680],901,15,41,51)
    seed = v.saves["decline-save"]
    v.reload("decline-save",901,15,(41,51))
    r = v.play("decline-win",seed,trials.WISH,[960,1400,2900,9100],slot=1)
    v.block(r[960],"member2")
    v.block(r[1400],"scene")
    v.boss(r[2900],91,4500)
    trials.expect(r[9100],901,31,41,51)
    require(trials.necklaces(r[9100])==1 and not r[9100][0xf460],"Retry reward")
