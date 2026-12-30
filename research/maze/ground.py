"""Convert audited logical movement layers for the isolated walking trial."""
from dataclasses import dataclass
from itertools import groupby
import json

import numpy as np

from research import require
from tools.resources import layouts
from tools.resources.packing import Reader
from . import OUTPUT, ROOMS, navigation

BASE = 896
IDS = {key: BASE+i for i, key in enumerate(ROOMS)}
HUB, FIRST, LARGE = "d40in1", "d40in2", "d40in12"
TRIAL = (HUB, FIRST, LARGE)
# Keep all source coordinates logical. The SNES reserves the north four
# rows. A margin also keeps Julian and the art above door 1 in the frame.
OFFSETS = {HUB:(0, 0), FIRST:(4, 8), LARGE:(4, 8)}
STARTS = {HUB:(32, 26), FIRST:(26, 69), LARGE:(7, 79)}
# Extend Floor 9 east by a native 32-cell block. Its lit edge runs past
# column 95, and shifting it west would cut the walkable component.
WIDTHS = {"d40in10":128}
for i,xy in enumerate(((26,69),(54,69),(26,69),(83,69),(37,69),(9,69),(46,37),
                       (24,19),(8,69),(44,69),(7,79),(103,79),(7,15),(19,79),
                       (58,79),(108,22),(108,79),(8,79),(58,36),(58,79),(32,60)),1):
    STARTS[ROOMS[i]] = xy
    OFFSETS[ROOMS[i]] = (0,0) if i==21 else ({4:3,8:3,10:2}.get(i,4),8)
for name in ROOMS[22:]:
    OFFSETS[name] = (0,0)
STARTS.update(zip(ROOMS[22:],((18,58),(13,17),(17,12),(32,59),(25,34))))
OFFSETS["d40ev3"] = (4,0)
SOURCE = {0:0, 6:0x80000, 30:0xe0, 31:0xf0}
PLATFORM = 36
PROPERTIES = {**SOURCE, PLATFORM:0x800}


def point(name, xy, back=False):
    dx, dy = OFFSETS[name]
    sign = -1 if back else 1
    return xy[0]+sign*dx, xy[1]+sign*dy


def place(data, shape, offset, fill):
    """Project a rectangular array. No silent clipping or wrap."""
    h, w = shape
    dx, dy = offset
    y, x = np.nonzero(data != fill)
    require(np.all((x+dx >= 0) & (x+dx < w) & (y+dy >= 0) & (y+dy < h)),
            "Nonempty margin outside target")
    result = np.full(shape, fill, data.dtype)
    result[y+dy, x+dx] = data[y, x]
    return result


def stream(grid):
    """Use maximal equal runs. The decoder alternates fill and selected ID."""
    require(grid.ndim == 2 and 0 < grid.size <= 65535 and
            set(np.unique(grid)) <= PROPERTIES.keys(), "Unsupported terrain")
    fill = int(grid.flat[0])
    runs = [(int(v), sum(1 for _ in g)) for v,g in groupby(grid.flat)]
    other = runs[1][0] if len(runs)>1 else 31 if fill != 31 else 0
    fields = dict(fill=fill, start_skip=True, alternate=other, runs=[])
    expected = fill
    for value, size in runs:
        if value != expected:
            require(value != fill, "Invalid terrain transition")
            fields["runs"].append(dict(change=value))
            other = value
        fields["runs"].append(dict(count=size, wide=size>=255))
        expected = other if value == fill else fill
    return fields


def cells(grid, exits):
    marks = [dict(x=x,y=y,size=[1,1],mask=8,compact=True) for x,y,*_ in exits]
    require(all(0<=p["x"]<grid.shape[1] and 0<=p["y"]<grid.shape[0] and
                grid[p["y"], p["x"]] in (0,6,PLATFORM) for p in marks), "Blocked trigger")
    blob = layouts.pack_cells(dict(flags=marks, **stream(grid)),grid.size)
    rd = Reader(blob)
    parsed = layouts.read_cells(rd, grid.size)
    require(rd.p == len(blob) and parsed["flags"] == marks, "Terrain extent or flags")
    alt, fill = parsed["alternate"], parsed["fill"]
    current = fill if parsed["start_skip"] else alt
    decoded = bytearray()
    for run in parsed["runs"]:
        if "change" in run:
            current = alt = run["change"]
        else:
            decoded.extend(bytes([current])*run["count"])
            current = fill if current != fill else alt
    require(decoded == grid.tobytes(), "Terrain round trip")
    return blob


@dataclass
class Ground:
    name: str
    nav: dict
    grid: np.ndarray
    reached: np.ndarray

    def check(self, xy):
        x, y = xy
        h, w = self.reached.shape
        require(0<=x<w and 0<=y<h and self.reached[y,x], f"Unsafe {self.name} arrival {xy}")
        return point(self.name, xy)


def read(name):
    folder = OUTPUT/name
    nav = json.loads((folder/"room.json").read_text())["navigation"]
    raw = np.fromfile(folder/"terrain.u16", "<u2").reshape(nav["grid"][::-1])
    require(all(SOURCE.get(int(k)) == v for k,v in nav["terrain_bits"].items())
            and set(np.unique(raw)) <= SOURCE.keys(), "Unknown terrain semantics")
    # Same strict interior as the offline review. A closed perimeter prevents
    # leaking into unused clear cells through the engine's diagonal deflection.
    l, t, r, b = nav["outer"]
    y,x = np.indices(raw.shape)
    inside = (x>l) & (x<r) & (y>t+4) & (y<b)
    source = np.where(inside, raw, 31).astype("u1")
    reached = navigation.region(source < 30, STARTS[name])
    require(reached.sum() == nav["connected"] and
            all(reached[p["xy"][1],p["xy"][0]] for p in nav["actors"]+nav["triggers"]),
            f"Disconnected actor or action in {name}")
    shape = len(raw), WIDTHS.get(name,raw.shape[1])
    grid = place(source, shape, OFFSETS[name], 31)
    expected = place(reached, shape, OFFSETS[name], False)
    actual = navigation.region(grid < 30, point(name, STARTS[name]))
    require(np.array_equal(expected, actual) and not actual[:4].any() and
            not actual[:,:2].any() and not actual[-2:].any() and not actual[:,-3:].any(),
            "Native walk bounds cut the component")
    if name==HUB:
        # SFC terrain 36 only raises sprite priority on the warp platform.
        # Keep the north approach behind the rail.
        dais = (x>=31) & (x<=33) & (y>=22) & (y<26) & actual
        require(dais.sum()==10 and not grid[dais].any(),"Hub platform changed")
        grid[dais] = PLATFORM
        require(np.array_equal(navigation.region((grid<30) | (grid==PLATFORM), STARTS[name]),actual),
                "Platform changed the reachable area")
    return Ground(name, nav, grid, reached)


def links(grounds):
    """Bind only the three test endpoints and the south exit back to the forest."""
    hub, first, large = (grounds[n] for n in TRIAL)
    slot = hub.nav["exits"][0]
    require(slot["target"] == FIRST and slot["xy"] == [25,69] and not slot["source_cells"]
            and first.grid[point(FIRST, slot["xy"])[::-1]] == 31, "Recheck unused hub slot")
    script, = (r for r in first.nav["inbound"] if r.get("line")==19692)
    require(tuple(script["xy"]) == STARTS[FIRST] and script["terrain"]==0 and
            first.grid[point(FIRST, script["xy"])[::-1]]==0, "First-floor script changed")
    ret = first.nav["exits"][1]
    require(ret["target"] == HUB and ret["source_cells"] == [[26,70]] and
            ret["xy"] == [32,24], "First-floor return changed")
    require([p["xy"] for p in hub.nav["triggers"]] == [[32,23],[32,61]] and
            hub.nav["triggers"][0]["action"] == [11,249],
            "Hub action coordinates changed")
    # Exiting the test area uses the original Julian forest. Both doors
    # and the Floor 11 back edge return to the hub until more floors exist.
    to_hub = (IDS[HUB], *hub.check(ret["xy"]))
    exits = {HUB: ((*hub.check((32,23)), IDS[FIRST], *first.check(script["xy"])),
                   (*hub.check((32,61)), 592,12,58))}
    for g in (first,large):
        points = sorted((p["xy"] for p in g.nav["triggers"] if "exit" in p),
                        key=lambda p:(p[1],p[0]))
        require(len(points)==2, "Unexpected door count")
        exits[g.name] = tuple((*g.check(xy), *to_hub) for xy in points)
    return exits
