"""Project signed cell coordinates and audit static movement and event candidates."""
from collections import defaultdict, deque
import re
import sqlite3
from contextlib import closing

import numpy as np
from PIL import Image, ImageDraw

from research import PRIVATE, checked, require
from .source import attributes, histogram


def project(xy, offset, pitch):
    return tuple((a+b)*pitch for a, b in zip(xy, offset))


def signed(value):
    return value-65536 if value >= 32768 else value


def region(open_cells, seed):
    """Four-neighbour component, without wrapping or simulating a live event."""
    h, w = open_cells.shape
    reached = np.zeros_like(open_cells)
    queue = deque([seed])
    while queue:
        x, y = queue.popleft()
        if 0 <= x < w and 0 <= y < h and open_cells[y, x] and not reached[y, x]:
            reached[y, x] = True
            queue.extend(((x+1, y), (x-1, y), (x, y+1), (x, y-1)))
    return reached


def links(event, actions, exits):
    # GetEventID counts bit 3 even on a disabled entry. GetEventAttr separately
    # skips row zero and bit 15. Only opcode 0x10 indexes the local jump tail.
    points = []
    index = 0
    for y, x in np.argwhere(event != 0).tolist():
        value = int(event[y, x])
        point = dict(xy=[x, y], raw=value, effective=0 if y == 0 or value & 32768 else value & 255)
        if value & 8:
            point["ordinal"] = index
            if index < len(actions):
                op, operand = actions[index]
                point["action"] = [op, operand]
                if op == 16:
                    require(0 <= operand < len(exits), "Local exit out of range")
                    point["exit"] = operand
            index += 1
        points.append(point)
    return points, index


def script_entries():
    db = checked(PRIVATE / "reference/work/rs3.sqlite")
    entries = defaultdict(list)
    with closing(sqlite3.connect(db.resolve().as_uri()+"?mode=ro&immutable=1", uri=True)) as conn:
        for line, command in conn.execute("SELECT line,command FROM events ORDER BY line"):
            match = re.match(r"^mapJump\s+(d40\w+),\s*(\d+),\s*(\d+)", (command or "").strip())
            if match:
                name, x, y = match.groups()
                entries[name].append(dict(line=line, xy=[int(x), int(y)]))
    return entries


def navigation(name, read, floors, table, info, folder, scripts):
    meta, event, code = attributes(read("map/"+name+".atr"))
    record = floors[name]
    w, h = meta["grid"]
    require((w, h) == tuple(record["size"]), "Floor header mismatch")
    dx, dy = meta["offset"]
    left, top, right, bottom = meta["outer"]
    x, y = np.meshgrid(np.arange(w), np.arange(h))
    # Strict interior only. Exact edges depend on map_out, script and player.
    inside = (x > left) & (x < right) & (y > top+4) & (y < bottom)
    bits = table[code]
    walls = ((bits & 0xE0) == 0xE0) | ((bits & 0x840000) == 0x40000)
    candidates = inside & ~walls
    width, height = (n//18 for n in info["canvas"])
    visible = (x+dx >= 0) & (x+dx < width) & (y+dy >= 0) & (y+dy < height)
    by_id = {f["id"]: n for n, f in floors.items()}
    exits = [dict(target=by_id.get(i), id=i, mode=mode, xy=[a, b])
             for i, mode, a, b in record["exits"]]
    inbound = [dict(source=n, slot=i, xy=[a, b]) for n, f in floors.items()
               for i, (j, _, a, b) in enumerate(f.get("exits", [])) if j == record["id"]]
    inbound.extend(scripts)
    actors = [dict(actor, xy=[signed(actor["x"]), signed(actor["y"])]) for actor in record["actors"]]
    points, count = links(event, record["events"], exits)
    linked = {p["exit"] for p in points if "exit" in p}
    for i, jump in enumerate(exits):
        jump["source_cells"] = [p["xy"] for p in points if p.get("exit") == i]
    opened = np.zeros_like(walls)
    for item in inbound:
        comp = region(candidates, item["xy"])
        item["component"] = int(comp.sum())
        opened |= comp
    for item in inbound+points+actors:
        a, b = item["xy"]
        item["pixel"] = project((a, b), (dx, dy), 18)
        item["in_grid"] = 0 <= a < w and 0 <= b < h
        item["in_art"] = 0 <= a+dx < width and 0 <= b+dy < height
        if item["in_grid"]:
            item.update(terrain=int(code[b, a]), candidate=bool(candidates[b, a]),
                        connected=bool(opened[b, a]))
    for door in info["doors"]:
        if door["name"] == "door_d40in_a":
            matches = [p for p in points if p.get("terrain") == 6 and "ordinal" in p]
            require(len(matches) == 1, "Door has no unique trigger")
            px, py = matches[0]["pixel"]
            ax, ay = door["xy"]
            require((px+9-ax, py-ay) == (27, 72), "Door / event anchor")
            door["trigger"] = matches[0]["xy"]
    meta.update(id=record["id"], script=record["script"], events=record["events"],
                edge_events=record["edge_events"], levels=record["levels"],
                actors=actors, exits=exits, triggers=points, inbound=inbound,
                unbound_slots=sorted(set(range(len(exits)))-linked),
                terrain_counts=histogram(code), event_counts=histogram(event),
                terrain_bits={k: int(table[k]) for k in histogram(code)},
                numbered=count, candidates=int(candidates.sum()), connected=int(opened.sum()),
                connected_outside_art=int((opened & ~visible).sum()),
                on_art=int(visible.sum()), unresolved_actions=len(record["events"])-count)
    if name.startswith("d40in"):
        require(count == len(record["events"]) and all(p["in_grid"] and p["in_art"]
                for p in points+inbound+actors), f"Main-route placement {name}")
    for key, data in [("events", event), ("terrain", code)]:
        (folder/(key+".u16")).write_bytes(data.astype("<u2").tobytes())
    # Membership of the inbound component is evidence for the preview only.
    # Raw event and terrain grids, including off-picture data, stay intact.
    rgba = np.zeros((h, w, 4), dtype="u1")
    rgba[walls] = (235, 72, 82, 111)
    rgba[candidates] = (111, 145, 187, 69)
    rgba[opened] = (66, 208, 164, 92)
    rgba[candidates & ((bits & 15) > 0)] = (255, 150, 44, 171)
    full = Image.fromarray(rgba)
    full.save(folder/"grid.png")
    overlay = full.crop((-dx, -dy, width-dx, height-dy)).resize((width*8, height*8), 0)
    overlay.save(folder/"collision.png")
    for key, items, color in [("triggers", points, "#ffc551"), ("exits", inbound, "#83cdff"),
                              ("actors", actors, "#fad5ff")]:
        marks = Image.new("RGBA", overlay.size)
        draw = ImageDraw.Draw(marks)
        for item in items:
            a, b = project(item["xy"], (dx, dy), 8)
            if key == "actors":
                draw.ellipse((a+1, b+1, a+6, b+6), fill=color, outline="#3a2141")
            elif key == "triggers":
                if "exit" not in item:
                    draw.rectangle((a, b, a+7, b+7), outline=color,
                                   width=2 if "ordinal" in item else 1)
            else:
                draw.polygon([(a+4, b), (a+7, b+4), (a+4, b+7), (a, b+4)], fill=color)
        if key == "exits":
            for point in points:
                if "exit" in point:
                    a, b = project(point["xy"], (dx, dy), 8)
                    draw.rectangle((a, b, a+7, b+7), outline="#64c5ff", width=2)
        marks.save(folder/(key+".png"))
    return meta
