"""Controller-only checks after the initial cold Continue on disposable SRAM."""
from collections import deque
from pathlib import Path

import numpy as np
from PIL import Image

from enhanced.tests.boards import save_keys
from research import OUT, require
from . import board, evidence, field, ground, pixels
from .ground import IDS, HUB, FIRST, LARGE, STARTS, point
from .field import media, probe

DEST = OUT/"maze-walk"
SCENARIOS = {"hub":HUB,"floor1":FIRST,"floor11":LARGE}
DIRECTIONS = ((0,-1,"up"),(1,0,"right"),(-1,0,"left"),(0,1,"down"))


def seed(g, julian):
    pos = g.check(STARTS[g.name])
    require(not any(p["xy"] == list(STARTS[g.name]) for p in g.nav["triggers"]),
            "Do not start on an event")
    data = board.donor(julian,IDS[g.name],*pos)
    require(set(media.select(data)) == {0}, "Extra starting slot")
    snapshot(data,0,IDS[g.name],pos)
    return data


def snapshot(data,slot,number,xy):
    page = media.select(data)[slot]
    require(page==media.page(data,slot),"Expected first generation on side A")
    packed = media.inspect(page,slot)
    require(int.from_bytes(packed[262:264],"little")==number and
            tuple(packed[-768:-766])==xy and packed[2]==0,"Wrong saved field")
    return packed


def save_reload(name,raw,data,number,xy,prefix="g1d-"):
    """A real menu write to B, then power up and select B from Continue."""
    _, updated = probe.run(prefix+"save"+name,1620,save_keys(0,1),raw=raw,seed=data,
                           refresh=field.COLD,frames=[945,1190,1510])
    media.only(data,updated,1)
    body = snapshot(updated,1,number,xy)
    rows, again = probe.run(prefix+"reload"+name,1000,media.load_keys(1),raw=raw,seed=updated,
        refresh=field.COLD,frames=[900],observe="""
        if n==900 then record("loaded",b(0x1f80),ptr(0x1300),w(0xd0a7),
            w(0xd9aa),w(0xd9ac),b(0x76),b(0xd2f2)) end""")
    require(updated==again and len(rows)==1 and tuple(int(v,16) for v in rows[0][2:])==
            (1,evidence.FIELD,number,xy[0]*8,xy[1]*8,0,body[261]),"Cold reload failed")
    return dict(slot=1, generation=0, place=body[261], digest=probe.sha(updated))


def path(reached,start,goal):
    """Find a route in source coordinates. Probe every step independently."""
    todo = deque([start])
    previous = {start:None}
    h,w = reached.shape
    while todo:
        x,y = todo.popleft()
        if (x,y)==goal:
            route = []
            p = goal
            while p!=start:
                origin,key = previous[p]
                route.append((key,p))
                p = origin
            return route[::-1]
        for dx,dy,key in DIRECTIONS:
            a,b = x+dx,y+dy
            if 0<=a<w and 0<=b<h and reached[b,a] and (a,b) not in previous:
                previous[a,b] = ((x,y),key)
                todo.append((a,b))
    raise ValueError("Unreachable door")


def itinerary(g, *, from_floor=False):
    name = g.name
    if name==HUB:
        # Include a head-on wall at the hub, the blocked registry cell at
        # Floor 1's entry, the south return, and a walk back into stock 592.
        moves = [(910,15,"left"),(975,27,"up"),(1290,3,"left"),
                 # Visit the torch east of the arch and come back.
                 (1400,13,"up"),(1450,85,"right"),(1610,85,"left"),(1740,29,"down")]
        checks = {900:(HUB,(32,26)),960:(HUB,(32,26)),1250:(FIRST,(26,69)),
                  1360:(FIRST,(26,68)),1440:(FIRST,(26,66)),1580:(FIRST,(37,66)),
                  1730:(FIRST,(26,66)),2090:(HUB,(32,24))}
        # After the Floor 1 return, cross the southeast crystal in both
        # directions and walk under both bridge rails before reaching 592.
        if from_floor:
            moves = [(910,1,"down")]
            checks = {900:(FIRST,STARTS[FIRST]),1290:(HUB,(32,24))}
        cursor = (32,24)
        photos = list(checks)
        t = max(checks)+50
        for dest in ((32,29),(42,29),(32,29),(32,61)):
            for key,xy in path(g.reached,cursor,dest):
                moves.append((t,3,key))
                checks[t+11] = (HUB,xy)
                if xy in ((37,29),(39,29),(41,29),(32,39),(32,41),(32,43),(32,50),(32,52)):
                    photos.append(t+11)
                t += 12
                cursor = xy
        checks[t+300] = (None,(12,58))
        route = [897,896,592] if from_floor else [896,897,896,592]
        return moves, checks, photos+[t+300], route
    door, = g.nav["exits"][0]["source_cells"]
    steps = path(g.reached,STARTS[name],tuple(door))
    moves = [(910+i*12,3,k) for i,(k,_) in enumerate(steps)]
    checks = {900:(name,STARTS[name])}
    checks.update({921+i*12:(name,xy) for i,(_,xy) in enumerate(steps)})
    last = max(checks)
    checks[last+310] = HUB,(32,24)
    photos = sorted(set([900,last-24,last-12,last+310]+
                        [921+12*(len(steps)*i//6) for i in range(1,6)]))
    return moves,checks,photos,[IDS[name],IDS[HUB]]


def observer(ext,writes,full):
    windows,guards = [],[]
    for a,b,_ in writes:
        if a < 0x400000:
            continue
        if a in ext.users:
            users = sorted(ext.users[a])
            require(1<=len(users)<=len(IDS),"Unexpected page consumers")
            windows.append("{"+",".join(map(str,[a,b,*users]))+"}")
        guards.append(f"guard({a}-2,{a}-1) guard({b},{b}+1)")
    pre = "local windows={"+",".join(windows)+"}\nlocal full="+probe.lua(dict.fromkeys(full,"full"))+"\n"
    body = Path(field.__file__).with_suffix(".lua").read_text()
    return pre+body+"""
local function guard(a,z)
    local function hit(addr) record("guard",addr) end
    hook(a,hit,z,emu.callbackType.read)
    hook(a,hit,z)
end
hook(0xc03c8e,function() record("selected",w(0xd0a7),ptr(0xb7),w(0xba)) end)
"""+'\n'.join(guards)


def selection(rows,expected,ext,raw):
    selected = [r for r in rows if r[0]=="selected"]
    require(len(selected)==len(expected),"Directory visit count")
    for row,number in zip(selected,expected):
        room,p,q = (int(v,16) for v in row[2:])
        if number in ext.records:
            a = ext.index+2*(number-ground.BASE)
            bank = ext.index & ~65535
            require(q-(p&65535)==len(ext.records[number]),"Wrong continuation")
        else:
            require(0<=number<ground.BASE,"Undeclared room")
            a = 0x380500+2*number
            bank = 0xf80000
        require(room==number and p==bank+int.from_bytes(raw[a:a+2],"little") and
                q==int.from_bytes(raw[a+2:a+4],"little"),"Wrong bank or directory")
    return [r for r in rows if r[0]!="selected"]


def walk(g,data,rooms,ext,raw,writes, *, from_floor=False):
    # Both starts take the same crossing through the hub after arrival.
    require(not from_floor or g.name==HUB,"Return route needs hub terrain")
    moves,checks,photos,expected = itinerary(g,from_floor=from_floor)
    full = [t for t in photos if checks[t][0] is not None]
    keys = media.load_keys(0)
    for t,length,key in moves:
        keys.update(dict.fromkeys(range(t,t+length),key))
    name = "g1d-short-return" if from_floor else "g1d-walk"+g.name
    rows,save = probe.run(name,max(photos)+5,keys,seed=data,raw=raw,
                          body=observer(ext,writes,full),frames=photos,refresh=field.COLD,
                          observe="observeField(n)",finish="finishField()")
    require(save==data,"Walking changed SRAM")
    live,events = evidence.parse(selection(rows,expected,ext,raw))
    states = live["state"]
    numbered = {r.number:r for r in rooms.values()}
    windows = [r for r in writes if r[0] in ext.users]
    loads,uploads = evidence.loads(numbered,windows,states,events,ext.users)
    require([v["room"] for v in loads]==expected,"Unexpected map transition")
    timings = evidence.timing(states,events)
    for number,stats in timings["rooms"].items():
        if number in numbered:
            require(stats["high"] < evidence.addresses(numbered[number])[2],
                    "Field write beyond the allocated planes")
    for t,(key,xy) in checks.items():
        number = IDS[key] if key else 592
        x,y = point(key,xy) if key else xy
        state = states[t]
        require((state.irq,state.room,state.x,state.y)==(evidence.FIELD,number,x*8,y*8),
                f"Lost route {name} at {t}, expected {key} {xy}, got {state}")
    views = {}
    for t in photos:
        key,xy = checks[t]
        source = probe.TEST/name/f"{t}.png"
        views[t] = dict(map=key or "forest",cell=xy,sha256=probe.sha(source.read_bytes()))
        if not key:
            continue
        evidence.memory(rooms[key],live,t)
        ref = rooms[key].reference
        base = states[max(v["full"] for v in loads if v["full"]<=t)]
        recent = [(n,(states[n].ox,states[n].oy),live["pose"][n]) for n in range(t,t-6,-1)]
        with Image.open(source) as image:
            screen = np.asarray(image)[7:231]>>3
        on_dais = key==HUB and 31<=xy[0]<=33 and 22<=xy[1]<26
        match,_ = pixels.match(screen,ref,(base.left*8,base.top*8+1),recent,front=on_dais)
        if key==HUB:
            hidden = match["hidden"]
            if xy==(39,29):
                require(hidden==match["opaque"],"Crystal lost priority")
            elif xy in ((32,41),(32,50)):
                require(0<hidden<match["opaque"],"Railing lost priority")
            elif on_dais:
                require(hidden==0,"Rear railing covers Julian")
        views[t].update(match)
    require(set(live["planes"])==set(full) and set(live["view"])==set(photos),
            "Missing or extra field sample")
    return dict(views=views,steps=len(checks)-2 if g.name!=HUB else None,
                checks=len(checks),loads=loads,uploads=uploads,timing=timings)
