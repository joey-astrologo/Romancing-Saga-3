"""Cold Continue plus real controller inputs. No live memory injection."""
from concurrent.futures import ThreadPoolExecutor
from itertools import groupby
import os

import numpy as np
from PIL import Image

from research import OUT,require
from . import allrooms,board,evidence,field,ground,pixels,playtest,split_test,traverse,walktest
from .allrooms import START
from .field import media,probe
from .ground import IDS,HUB,STARTS,point

DEST = OUT/'maze-atlas'


def screen(name,t,room,xy,live,report):
    states = live["state"]
    base = states[max(v["full"] for v in report["loads"] if v["full"]<=t)]
    recent = [(n,(states[n].ox,states[n].oy),live["pose"][n]) for n in range(t,t-6,-1)]
    with Image.open(probe.TEST/name/f"{t}.png") as image:
        rgb = np.asarray(image)[7:231]>>3
    front = room.number==IDS[HUB] and 31<=xy[0]<=33 and 22<=xy[1]<26
    match,_ = pixels.match(rgb,room.reference,(base.left*8,base.top*8+1),recent,front=front)
    return match


def exercise(ext,rooms,tag,data,moves,checks,*,prompt=None):
    keys = media.load_keys(0)
    for t,k in moves:
        keys.update(dict.fromkeys(range(t,t+3),k))
    trial = "atlas-"+tag
    expected = [k for k,_ in groupby(IDS.get(n,592) for n,xy in checks.values())]
    # Inspect the prompt while a return or forward transfer is pending.
    extra = ([1090] if prompt else []) + [t for t,(n,_) in checks.items() if n not in rooms]
    report,live = split_test.replay(ext,rooms,trial,data,keys,expected,
        {t:(n,point(n,xy)) for t,(n,xy) in checks.items() if n in rooms},
        extra=extra,inspect='if n==1090 or n==1520 then record("vm",b(0x76),b(0xd3c1),b(0xd3bf)) end')
    if prompt:
        require(report["vm"][1090]==[1,2,0] and report["vm"][1520][0]==0,
                "Missing field choice or stuck prompt")
    views = {}
    for t,(n,xy) in checks.items():
        if n in rooms:
            views[t] = screen(trial,t,rooms[n],xy,live,report)
        else:
            s = live['state'][t]
            require((s.irq,s.room,s.x,s.y)==(evidence.FIELD,592,96,464),"Forest recovery")
    report["views"] = views
    return report


def start(key,g,rooms,ext,donor,prefix="start-"):
    n = START[key]
    data = traverse.seed(g[n],donor)
    x,y = STARTS[n]
    require(g[n].reached[y-1,x],"First step blocked")
    checks = {900:(n,(x,y)),940:(n,(x,y-1)),990:(n,(x,y))}
    return exercise(ext,rooms,prefix+key,data,[(910,"up"),(960,"down")],checks)


def approach(g,room,xy):
    x,y = xy
    for dx,dy,key in traverse.DIRECTIONS:
        pos = x-dx,y-dy
        if (0<=pos[1]<len(g.reached) and 0<=pos[0]<g.reached.shape[1] and
            g.reached[pos[1],pos[0]] and all(e[:2]!=point(g.name,pos) for e in room.exits)):
            return pos,key
    raise ValueError(f"Isolated action at {xy}")


def transfer(i,route,g,rooms,ext,donor):
    n = route['room']
    pos,direction = approach(g[n],rooms[n],route["cell"])
    data = board.donor(donor,IDS[n],*g[n].check(pos))
    checks = {900:(n,pos),1520:(route["target"],route["arrival"])}
    keys = [(910,direction)]
    if route["prompt"]:
        keys.append((1150,"a"))
    return exercise(ext,rooms,f"travel-{i}",data,keys,checks,prompt=route["prompt"])


def batch(tasks,output):
    workers = int(os.getenv("MAZE_JOBS","3"))
    require(1<=workers<=8,"MAZE_JOBS must be from 1 to 8")
    failures = []
    def run(item):
        name,fn,args = item
        try:
            output[name] = fn(*args)
            print("PASS",name,flush=True)
        except Exception as ex:
            print("FAIL",name,ex,flush=True)
            failures.append((name,ex))
    with ThreadPoolExecutor(max_workers=workers) as jobs:
        list(jobs.map(run,tasks))
    if failures:
        raise ValueError(f"{len(failures)} failed, first {failures[0][0]}") from failures[0][1]


def crossing(g,rooms,ext,donor):
    moves,checks,photos,_ = traverse.itinerary(g[HUB],from_floor=True)
    # Finish on the southern walkway just before the private forest prompt.
    marks = {t:checks[t] for t in sorted(photos[:-1])}
    data = traverse.seed(g[ground.FIRST],donor)
    run = exercise(ext,rooms,"crossing",data,[(t,k) for t,_,k in moves if t<max(marks)],marks)
    for t,view in run["views"].items():
        xy = marks[t][1]
        if xy==(39,29):
            require(view['hidden']==view['opaque'],"Crystal priority")
        if xy in ((32,41),(32,50)):
            require(0<view['hidden']<view['opaque'],"Rail priority")
    return run


def obstruction(g,rooms,ext,donor):
    hub = traverse.seed(g[HUB],donor)
    return exercise(ext,rooms,"wall",hub,[(910,"left"),(974,"right")],
                    {900:(HUB,(32,26)),960:(HUB,(32,26)),1040:(HUB,(32,26))})


def precedence(ext,rooms,g,donor,mode):
    return split_test.trial(ext,rooms,g,donor,mode,prefix="atlas-vm-")


def focused(grounds,rooms,ext,donor):
    args = grounds,rooms,ext,donor
    tests = [("crossing",crossing,args),("wall",obstruction,args)]
    for mode in ("cancel","back","invalid"):
        tests.append((mode,precedence,(ext,rooms,grounds,donor,mode)))
    return tests


def disk(key,g,ext,donor):
    n = START[key]
    xy = g[n].check(STARTS[n])
    data = traverse.seed(g[n],donor)
    result = traverse.save_reload(n,ext.raw,data,IDS[n],xy,"atlas-")
    playtest.confirm_disk(ext.raw,data,n,xy)
    return result


def main():
    import json
    from . import circuit,compatibility,footprint,guide
    os.umask(0o077)
    grounds,rooms,routes,ext = allrooms.build()
    donor = field.julian()
    args = grounds,rooms,ext,donor
    runs = {}
    tasks = [(key,start,(key,*args)) for key in START]
    tasks.extend((f"travel-{i}",transfer,(i,route,*args)) for i,route in enumerate(routes))
    batch(tasks+focused(*args),runs)
    saves = {}
    batch([(k,disk,(k,grounds,ext,donor)) for k in START],saves)
    report = dict(rom=probe.sha(ext.raw),base=probe.sha(ext.stock),routes=routes,
                  measurements=footprint.describe(ext),aliases=footprint.references(ext,donor),
                  tests=runs,starts=saves,art={k:r.art for k,r in rooms.items()},
                  circuit=circuit.run(grounds,rooms,routes,ext,donor),
                  exchange=compatibility.controls(grounds,ext,donor),
                  paired=walktest.controls(ext.raw,donor))
    require(len(saves)==len(rooms)==27 and len(routes)==54 and len(runs)==86,"Incomplete coverage")
    DEST.mkdir(exist_ok=True,parents=True)
    data = json.dumps(report,ensure_ascii=False,indent=2,default=int)
    root = playtest.bundle(grounds,ext.raw,donor)
    guide.create(DEST,root,grounds,rooms,routes)
    (DEST/'report.json').write_text(data+"\n")
    print(f"PASS {len(rooms)} rooms, {len(routes)} transfers. {DEST}/index.html")


if __name__=="__main__":
    main()
