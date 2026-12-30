"""Assertions over field samples. Timings count master clocks, not host time."""
from collections import defaultdict, namedtuple
from struct import unpack_from

import numpy as np
from PIL import Image

from research import require
from tools.field_maps import bounds
from . import pixels
from .field import DEST, ROUTES, probe

State = namedtuple("State", "clock irq room x y left top dx dy low high display colors ox oy")
MEMORY = {"planes", "chars", "pal", "pose", "view"}
FIELD, MENU = 0xff00b1, 0xc5f3c5


def parse(rows):
    data = defaultdict(dict)
    events = defaultdict(list)
    for tag, f, *values in rows:
        t = int(f)
        if tag in MEMORY:
            data[tag][t] = tuple(bytes.fromhex(v) for v in values)
        elif tag == "state":
            data[tag][t] = State(*(int(v,16) for v in values))
        else:
            require(tag in {"load","page","uploaded","begin","decoded","rti","dma","resume","hdma","span"},
                    f"Unexpected bus use {tag} at {t}")
            events[tag].append((t, *(int(v,16) for v in values)))
    return data, events


def addresses(room):
    area = room.layers[0].size
    one = area*5//2
    two = one+area*2
    end = two+sum(layer.nbytes for layer in room.layers[1:])
    require(end <= 65536, "Field crosses bank 7F")
    return one, two, end


def memory(room, data, n):
    one, two, end = addresses(room)
    height, width = room.layers[0].shape
    dims, alloc = data["view"][n]
    require((dims[4],dims[8]) == (height,width) and unpack_from("<3H", alloc) == (one,two,end),
            "Live layer pointers")
    limits = bounds(room.bounds or (0,0,width-1,height-1))[:4]
    require(unpack_from("<4H",alloc,13) == limits, "Camera limits changed")
    work, = data["planes"][n]
    flags = bytearray(width*height)
    for x, y, *_ in room.exits:
        flags[y*width+x] = 8
    require(work[:len(flags)*2] == flags+(room.terrain or bytes(len(flags))), "Cell or terrain corruption")
    require(work[one:] == b"".join(layer.astype("<u2").tobytes() for layer in room.layers),
            "WRAM differs from the packed plane")
    require(data["chars"][n] == (room.chars(),), "Stale field characters")
    require(data["pal"][n] == (room.palettes,), "Stale CGRAM")
    return limits


def loads(rooms, writes, states, events, shared=None):
    groups = []
    counts = defaultdict(int)
    require(len(events["load"]) == len(events["begin"]) == len(events["decoded"]), "Incomplete loader")
    for entry, start, stop in zip(events["load"], events["begin"], events["decoded"]):
        first, _, _, clock, number = entry
        require(number == start[4] == stop[4] and first < start[0] < stop[0], "Wrong map loader")
        counts[number] += 1
        visible = next(t for t,s in states.items() if t > stop[0] and s.irq == FIELD and s.display == 15)
        high = max(states[t].high for t in range(start[0]+1, stop[0]+2))
        if number in rooms:
            require(stop[5:] == addresses(rooms[number]) and high+1 == stop[7], "7F high water")
        groups.append(dict(room=number, begin=first, full=visible, frames=visible-first,
                           high=high, pointers=stop[5:], decode_clocks=stop[3]-start[3],
                           load_to_decode=stop[3]-clock,
                           color_port_writes=sum(states[t].colors for t in range(first+1,visible+1))))
    windows = [(a,b,label) for a,b,label in writes if a >= 0x400000]
    require(len(windows) == len(events["span"]), "Missing bus audit")
    for (a,b,label), (_,p,count,lo,hi) in zip(windows, events["span"]):
        owners = shared[a] if shared else (int(label.split()[0]),)
        visits = sum(counts[n] for n in owners)
        require(a == p and (not count if not visits else
                lo == a and hi == b-1 and count >= (b-a)*visits), f"Partial read of {label}")
    pages = events["page"]
    ends = events["uploaded"]
    require(len(pages) == len(ends) and len(pages) >= 5*len(groups) and len(pages)%5 == 0,
            "Incomplete graphics reload")
    uploads = []
    for i in range(0,len(pages),5):
        m = pages[i][4]
        for a,b in zip(pages[i:i+5], ends[i:i+5]):
            require(a[4] == b[4] == m and a[5]&128 and b[6]&128, "Unblanked page")
            if m in rooms:
                require(b[5] == 4096, "Unexpected page expansion")
        uploads.append(dict(room=m, frame=pages[i][0], clocks=ends[i+4][3]-pages[i][3],
                            bytes=sum(r[5] for r in ends[i:i+5])))
    return groups, uploads


def timing(states, events):
    periods = {states[t].clock-states[t-1].clock for t in states if t-1 in states}
    require(periods <= {357364,357368}, "Skipped video frame")
    vblanks = {r[0]:r for r in events["rti"]}
    traffic = defaultdict(list)
    for row in events["dma"]:
        if row[4] in (0xff0137,0xff0198,0xff01ce,0xff032d):
            traffic[row[0]].append(row)
    finish = defaultdict(list)
    for row in events["resume"]:
        finish[row[0]].append(row)
    samples = []
    for t, transfers in traffic.items():
        if t not in vblanks or t < 510:
            continue
        _, line, h, clock, start, display, *_ = vblanks[t]
        require([r[4] for r in transfers] == [r[4] for r in finish[t]], "Field DMA resume")
        require(all(r[3]+r[7]*8 <= end[3] <= clock for r,end in zip(transfers,finish[t])), "DMA clock order")
        if display != 15 or states[t].irq != FIELD:
            continue
        require(225 <= transfers[0][1] <= line <= 261 and all(r[10]&128 for r in transfers),
                "Visible transfer or late field interrupt")
        by_port = defaultdict(int)
        for r in transfers:
            by_port[r[6]] += r[7]
        require(by_port[4] == 544 and set(by_port) <= {4,0x18,0x22}, "Field DMA destination")
        samples.append((t,sum(by_port.values()),by_port[0x18],by_port[0x22],
                        finish[t][-1][1:3], (line,h), clock-start, states[t].colors))
    require(samples, "No full-brightness field VBlanks")
    per_room = {}
    for number in sorted({states[t].room for t,*_ in samples}):
        ticks = [row for row in samples if states[row[0]].room == number]
        active = [states[t] for t,*_ in ticks]
        scroll = sum(states[t][-2:] != states[t-1][-2:] for t,*_ in ticks if t-1 in states)
        per_room[number] = dict(samples=len(active), scroll_changes=scroll,
                                peak=max(row[1] for row in ticks), high=max(s.high for s in active),
                                resume=max(row[4] for row in ticks), rti=max(row[5] for row in ticks),
                                service=max(row[6] for row in ticks),
                                hdma=sorted({v for t,v in events["hdma"]
                                             if t in vblanks and states[t].room == number}))
    return dict(rooms=per_room, periods=sorted(periods), samples=len(samples),
                peak=max(r[1] for r in samples), vram=max(r[2] for r in samples),
                cgram=max(r[3] for r in samples), resume=max(r[4] for r in samples),
                rti=max(r[5] for r in samples), service=max(r[6] for r in samples),
                direct_color_peak=max(r[7] for r in samples),
                channels=sorted({r[5] for t,*_ in samples for r in traffic[t]}))


def examine(case, rooms, writes, rows):
    data, events = parse(rows)
    states = data["state"]
    groups, uploads = loads(rooms, writes, states, events)
    report = dict(loads=groups, uploads=uploads, timing=timing(states,events), views={})
    source = probe.TEST/("g1c-"+case)
    report["log"] = probe.sha((source/"mesen.log").read_bytes())
    loc, _, shots, checks = ROUTES[case.removesuffix("0")]
    require(set(data["view"]) == set(shots) and set(data["planes"]) == set(checks), "Missing check")
    require((states[900].room, states[900].x, states[900].y) == (loc[0],loc[1]*8,loc[2]*8), "Arrival")
    for t in checks:
        limits = memory(rooms[states[t].room], data, t)
        report.setdefault("limits", {})[states[t].room] = limits
    for number, measured in report["timing"]["rooms"].items():
        if number in rooms:
            require(measured["high"] < addresses(rooms[number])[2], "Steady write past 7F planes")
    refs = {}
    for n in shots:
        state = states[n]
        number = state.room
        record = dict(room=number, irq=state.irq, actor=[state.x,state.y])
        report["views"][n] = record
        file = source/f"{n}.png"
        record["sha256"] = probe.sha(file.read_bytes())
        menu = n == 1070 and case in ("fixed","normal","normal0")
        require(state.irq == (MENU if menu else FIELD), f"{case} view {n}")
        if state.irq != FIELD or number not in rooms:
            continue
        with Image.open(file) as image:
            screen = np.asarray(image)[7:231] >> 3
        if number not in refs:
            refs[number] = pixels.reference(number)
        first = states[max(g["full"] for g in groups if g["full"] <= n)]
        origin = first.left*8, first.top*8+1
        recent = [(t,(states[t].ox,states[t].oy),data["pose"][t]) for t in range(n,n-6,-1)
                  if t in data["pose"] and states[t].room == number]
        detail, flat = pixels.match(screen,refs[number],origin,recent)
        record.update(detail)
        if detail["hidden"]:
            Image.fromarray(flat*8+flat//4).save(DEST/f"{case}-{n}-flat.png")
    return report
