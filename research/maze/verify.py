"""Cold read of the private products. Never uses a ROM assembler or emulator."""
from collections import Counter
import json
from struct import unpack_from

import numpy as np
from PIL import Image

from tools.resources.packing import Reader, read_lane
from research import require
from . import OUTPUT, ROOMS, review
from .navigation import script_entries
from .source import alpha, archive, background


def layout(blob):
    """Separate decoder for just the two emitted commands, with the $100 bias."""
    rd = Reader(blob)
    dims = rd.byte()
    fill, end = rd.number(), rd.number()
    require(fill & 1023 >= 256, "Expected literal fill, found stamp")
    fill -= 256
    require(end == len(blob), "Layout length")
    plane = np.full((32*(dims & 15), 32*(dims >> 4)), fill, dtype="<u2")
    while rd.p < end:
        x, y, high = rd.take(3)
        if high & 3 == 3:
            require(high == 43 and rd.byte() == 0, "Expected one-cell rectangle")
            high = rd.byte()
        word = high*256+rd.byte()
        require(x < plane.shape[1] and y < plane.shape[0] and word & 1023 >= 256, "Invalid literal")
        plane[y, x] = word-256
    return plane


def raster(pages, plane, pal, *, with_indices=False):
    """Recover indices by bit arithmetic on the expanded four lanes."""
    rd = Reader(pages)
    tiles = []
    while rd.p < rd.end:
        lanes = [np.frombuffer(read_lane(rd, 1024)[0], "u1").reshape(128, 8) for _ in range(4)]
        tiles.append(sum(((lane[:, :, None] >> np.arange(7, -1, -1)) & 1) << i
                         for i, lane in enumerate(lanes)))
    require(1 <= len(tiles) <= 5, "Invalid page count")
    bank = (plane >> 10) & 7
    require(np.all(bank > 0), "Palette zero")
    values = np.frombuffer(pal, "<u2").reshape(7, 16)
    chars = np.concatenate(tiles)[plane & 1023]
    chars = np.where((plane & 16384)[:, :, None, None], chars[:, :, :, ::-1], chars)
    chars = np.where((plane & 32768)[:, :, None, None], chars[:, :, ::-1, :], chars)
    words = values[bank[:, :, None, None]-1, chars]
    channels = (words.transpose(0, 2, 1, 3).reshape(plane.shape[0]*8, -1, 1) >> [0, 5, 10]) & 31
    rgb = (channels*8+channels//4).astype("u1")
    if with_indices:
        return rgb, chars.transpose(0, 2, 1, 3).reshape(plane.shape[0]*8, -1)
    return rgb


def verify_room(name, read, info):
    folder = OUTPUT/name
    nav = info["navigation"]
    w, h = nav["grid"]
    gw, gh = [v//18 for v in info["canvas"]]
    dx, dy = nav["offset"]
    base = "map/"+name
    # Re-slice the fixed-size source sections, independent of the chunk iterator.
    raw = read(base+".atr")
    area = w*h
    require(len(raw) == 68+area*4 and unpack_from("<4h", raw, 8) == (w, h, dx, dy), "ATR geometry")
    for file, offset in (("events", 40), ("terrain", 56+2*area)):
        require((folder/(file+".u16")).read_bytes() == raw[offset:offset+2*area], "ATR offset")
    events = [(i % w, i//w) for i in range(area) if raw[40+2*i] & 8]
    require(events == [tuple(p["xy"]) for p in nav["triggers"] if "ordinal" in p], "Event order")
    if name.startswith("d40in"):
        require(all(p["connected"] for p in nav["actors"]+nav["triggers"]) and
                nav["connected_outside_art"] == 0, "Main component geometry")
        blocked = [(p.get("source"), p.get("slot"), p["xy"], p["terrain"]) for p in nav["inbound"]
                   if not p["connected"]]
        expected = [("d40in1", 0, [25, 69], 31)] if name == "d40in2" else []
        require(blocked == expected, "Unexpected blocked arrival")
        if name == "d40in2":
            require(any(p.get("line") == 19692 and p["xy"] == [26, 69] and p["connected"]
                        for p in nav["inbound"]), "Check the first scripted arrival")
        for door in info["doors"]:
            matches = [p.get("exit") for p in nav["triggers"] if p["xy"] == door["trigger"]]
            require(matches == [int(name in ("d40in9", "d40in14"))], "Wrong door jump")
    # PNGs store the visible rows upside down. Verify source page seams by
    # indexing every raster pixel with a separate direct slicing implementation.
    from io import BytesIO
    with Image.open(folder/"original.png") as original:
        art = np.asarray(original)
        require(art.shape[:2] == (18*gh, 18*gw), "Canvas size")
        for i in range(info["pages"]):
            part = art[::-1, 2016*i:2016*(i+1)]
            with Image.open(BytesIO(read(base+f"_{i}.jpg"))) as page:
                require(np.array_equal(part, np.asarray(page.convert("RGB"))[:, :part.shape[1]]),
                        "Color UV page mismatch")
    layer = layout((folder/"plane.layout").read_bytes())[:gh, :gw]
    require(layer.tobytes() == (folder/"plane.map").read_bytes(), "Word plane mismatch")
    rebased = layout((folder/"grid.layout").read_bytes())
    side = json.loads((folder/"margins.json").read_text())
    restored = np.full((gh, gw), side["fill"], dtype="<u2")
    for j in range(gh):
        if 0 <= j-dy < h:
            left, stop = max(dx, 0), min(dx+w, gw)
            restored[j, left:stop] = rebased[j-dy, left-dx:stop-dx]
    for x, y, value in side["patches"]:
        require(not (0 <= x < w and 0 <= y < h), "Patch inside grid")
        restored[y+dy, x+dx] = value
    require(np.array_equal(restored, layer), "Clipped scenery")
    pal = (folder/"colors.pal").read_bytes()
    variants = [("sfc", (folder/"pages.rle").read_bytes(), layer)]
    if "common" in info.get("shared", {}):
        variants.append(("shared", (OUTPUT/"common.rle").read_bytes()+(folder/"fifth.rle").read_bytes(),
                         layout((folder/"shared.layout").read_bytes())[:gh, :gw]))
    for key, blob, plane in variants:
        with Image.open(folder/(key+".png")) as image:
            require(np.array_equal(raster(blob, plane, pal), np.asarray(image)), f"{name} {key} pixels")
    if "view" in info:
        with Image.open(folder/"viewport.png") as pair:
            for i, key in enumerate(("source", "sfc")):
                with Image.open(folder/(key+"-view.png")) as panel:
                    require(panel.size == (256, 224) and
                            panel.tobytes() == pair.crop((260*i, 0, 260*i+256, 224)).tobytes(), "Viewport")
    return len(variants)


def verify_travel(rooms, read):
    """Check the route separately from the art. A script can replace a door."""
    # Data.Init (6014) skips empty strings, then GetScriptName indexes from zero.
    names = [s for s in read("mes_list.bin").split(b"\0") if s]
    for event, (_, label, _) in {**review.TRAVEL, **review.MEMORY_ACTORS}.items():
        require(event < len(names) and names[event] == label.encode("ascii"), "Travel script binding")
    scripts = script_entries()
    counts = Counter()
    for name, info in rooms.items():
        nav = info["navigation"]
        points = review.waypoints(name, rooms)
        kinds = Counter(p["kind"] for p in points)
        jumps = [(p["line"], p["xy"]) for p in nav["inbound"] if "line" in p]
        require(jumps == [(p["line"], p["xy"]) for p in scripts[name]], "Script positions changed")
        if name in review.RETURNS:
            index = int(name[5:])-1
            back = review.return_point(name, rooms)
            require(back["room"] == ("d40in6", "d40in11", "d40in16", "d40in16", "d40in21")[index],
                    "Wrong memory return")
            require(kinds["script"] == 1 and not kinds["exit"] and
                    kinds["record"] == (3 if name == "d40ev4" else 0), "Memory travel")
            if name == "d40ev4":
                require(jumps == [(22200, [32, 72])] and back["xy"] == (58, 52), "Bridge sequence")
        else:
            number = int(name[5:])
            direct = [nav["exits"][p["exit"]]["target"] for p in nav["triggers"]
                      if "exit" in p and p["effective"] & 8]
            targets = [f"d40in{number-1}"] if number > 1 else []
            scripted = number in (1, 6, 11, 16, 21, 22)
            if not scripted:
                targets.append(f"d40in{number+1}")
            require(Counter(direct) == Counter(targets) and kinds["exit"] == len(targets)+(number == 1)
                    and kinds["warp"] == int(scripted) and kinds["arrival"]+kinds["script"] > 0,
                    f"Missing travel on {name}")
            require(all(p["visible"] and p["candidate"] for p in points if p["kind"] != "slot"),
                    f"Off-route marker on {name}")
        counts.update(kinds)
    require(counts["memory"] == 4 and counts["warp"] == 6, "Missing event markers")


def main():
    data = json.loads((OUTPUT/"inventory.json").read_text())
    rooms = data["rooms"]
    require(set(rooms) == set(ROOMS), "Missing maps")
    stats = Counter()
    memories = json.loads((OUTPUT/"memories.json").read_text())
    require(set(memories["rooms"]) == {k for k in ROOMS if k.startswith("d40ev")}, "Missing memory")
    with archive() as read:
        verify_travel(rooms, read)
        for name, info in rooms.items():
            nav = info["navigation"]
            stats.update(cells=int(np.prod(nav["grid"])), actors=len(nav["actors"]), exits=len(nav["exits"]),
                         trigger_cells=len(nav["triggers"]), ordinals=nav["numbered"], layers=len(info["layers"]),
                         pages=info["pages"], doors=len(info["doors"]), effects=sum(
                             len(t.get("effects", [])) for t in info["layers"]))
            stats["renders"] += verify_room(name, read, info)
            if name in memories["rooms"]:
                verify_memory(name, read, info, memories["rooms"][name])
                stats["revisions"] += 1
    require((stats["cells"], stats["actors"], stats["exits"], stats["trigger_cells"], stats["ordinals"],
             stats["layers"], stats["pages"], stats["doors"], stats["effects"]) ==
            (246784, 209, 80, 603, 288, 91, 39, 18, 163), "Private inventory drift")
    require({n: r["alpha_unavailable_tail"] for n, r in rooms.items() if r["alpha_unavailable_tail"]} ==
            {"d40in17": 54}, "Unexpected mask damage")
    require({n for n, r in rooms.items() if "view" in r} >=
            {"d40in1", "d40in2", "d40in6", "d40in12", "d40ev2", "d40ev5"},
            "Missing review views")
    print("Verified", len(rooms), "rooms", dict(stats))


def decode_edges(raw, shape):
    """Decode the offline boundary records. These are not a field command."""
    require(len(raw) % 10 == 0, "Partial stencil record")
    h, w = shape
    mask = np.zeros((8*h, 8*w), dtype=bool)
    previous = -1
    for p in range(0, len(raw), 10):
        i = unpack_from("<H", raw, p)[0]
        require(previous < i < w*h, "Stencil order or bounds")
        previous = i
        y, x = divmod(i, w)
        rows = np.frombuffer(raw, "u1", count=8, offset=p+2)
        require(np.any(rows) and not np.all(rows == 255), "Redundant edge")
        mask[y*8:y*8+8, x*8:x*8+8] = (rows[:, None] >> np.arange(7, -1, -1)) & 1
    return mask


def read_scene(folder, stats, shape):
    """Cold reconstruction from layouts, packed pages, RGB555 palette and optional edges."""
    h, w = shape
    pages = (folder/"pages.rle").read_bytes()
    pal = (folder/"colors.pal").read_bytes()
    rows = np.frombuffer(pal, "<u2").reshape(7, 16)
    require(not rows[:, 0].any() and rows.max() < 32768, "Transparent slots or bit 15")
    rgb = np.zeros((8*h, 8*w, 3), dtype="u1")
    high = np.zeros((8*h, 8*w), dtype=bool)
    used = set()
    for i in range(stats["planes"]):
        grid = layout((folder/f"plane{i}.layout").read_bytes())
        require(grid.shape == ((h+31)//32*32, (w+31)//32*32), "Unexpected plane dimensions")
        plane = grid[:h, :w]
        used.update(np.unique(plane & 1023).tolist())
        layer, indices = raster(pages, plane, pal, with_indices=True)
        visible = indices != 0
        require(i > 0 or visible.all(), "Hole in base")
        top = (plane & 0x2000).repeat(8, 0).repeat(8, 1) != 0
        rgb[visible] = layer[visible]
        high[visible] = top[visible]
    require(0 < stats["tiles"] <= 640 and used == set(range(stats["tiles"])), "Invalid shared catalog")
    edges = decode_edges((folder/"edges.bin").read_bytes(), shape)
    require(not (high & edges).any(), "Stencil overlaps high priority")
    return rgb, high | edges


def verify_memory(name, read, info, stats):
    """Sample the original chips directly at pixel centers, including both mask layers."""
    folder = OUTPUT/name/"revised"
    meta, layers = background(read("map/"+name+".bg"))
    chips, missing = alpha(read("map/"+name+"_00.png"), meta["atlas"], meta["alpha_chips"])
    require(missing == 0 and info["canvas"] == meta["canvas"], "Incomplete memory reference")
    w, h = (i//18 for i in meta["canvas"])
    y, x = (2*np.indices((8*h, 8*w))+1)*9//8
    mask = np.zeros(y.shape, bool)
    for key, ids, _ in layers:
        if key in ("bg2", "bg3"):
            i = ids[(y//36)*(w//2)+x//36]
            mask |= (i >= 0) & (chips[i, y % 36, x % 36] >= 128)
    rgb, high = read_scene(folder, stats, (h, w))
    require(stats["planes"] == (2 if name in ("d40ev2", "d40ev5") else 1), "Memory layers")
    cells = mask.reshape(h, 8, w, 8).sum((1, 3))
    mixed = int(np.count_nonzero((cells > 0) & (cells < 64)))
    edited_woods = name == "d40ev5" and stats["edits"] > 0
    edge_bytes = 10*mixed if name in ("d40ev1", "d40ev3", "d40ev5") else 0
    if edited_woods:
        edge_bytes = stats["payload"]["edges.bin"]
    require((folder/"edges.bin").stat().st_size == edge_bytes, "Edge budget")
    require(stats["wram"] <= 65536 and stats["upload"] <= 20480 and stats["cgram"] == 224
            and sum((folder/k).stat().st_size for k in stats["payload"]) == stats["packed"], "Budget drift")
    require(np.array_equal(high, mask) if not edited_woods else (high & mask).any(), "Priority coverage")
    if name == "d40ev5":
        plane = layout((folder/"plane1.layout").read_bytes())[:h, :w]
        _, indices = raster((folder/"pages.rle").read_bytes(), plane,
                            (folder/"colors.pal").read_bytes(), with_indices=True)
        kept = indices > 0
        counts = kept.reshape(h, 8, w, 8).sum((1, 3))
        cutouts = (counts > 0) & (counts < 64)
        require(kept.sum() == stats["scenery_pixels"] and (counts > 0).sum() == stats["scenery_cells"]
                and cutouts.sum() == stats["cutout_cells"], "Scenery counts")
        if not edited_woods:
            require(np.all(kept[mask]) and cutouts.any(), "Woodland silhouettes")
            if not stats["palette_edits"]:
                # Compare visible cutout pixels with the palette-only reference.
                # Interior textures can be shared, but never substitute an edge.
                rim = kept & cutouts.repeat(8, 0).repeat(8, 1)
                with Image.open(folder.parent/"unlimited.png") as source:
                    require(np.array_equal(rgb[rim], np.asarray(source)[rim]), "Woodland edge changed")
    require((int(high.sum()), int(mask.sum()), int((high & mask).sum())) ==
            (stats["front_pixels"], stats["mask_pixels"], stats["mask_overlap"]), "Mask statistics")
    view = stats["view"]
    require(view == info.get("view", view), "Old camera drift")
    left, top, width, height = view["box"]
    x, y = view["sprite"]
    require((width, height) == (256, 224) and
            [x+8, y+24] == [8*(a+b) for a, b in zip(view["cell"], info["navigation"]["offset"])],
            "Invalid framing")
    with Image.open(folder/"scene.png") as scene, Image.open(folder/"priority.png") as priority:
        require(np.array_equal(rgb, np.asarray(scene)) and np.array_equal(high, np.asarray(priority)), name)
    with Image.open(OUTPUT/"scale.png") as image:
        sprite = np.array(image)
    for key, test in [("source-", mask), ("", high)]:
        hidden = test[y:y+32, x:x+24] & (sprite[:, :, 3] > 0)
        figure = sprite.copy()
        figure[hidden, 3] = 0
        with Image.open(folder/(key+"figure.png")) as saved:
            require(np.array_equal(figure, np.asarray(saved)) and stats[key+"hidden"] == hidden.sum(),
                    "Incorrect marker clipping")
    if name == "d40ev2":
        require(stats["hidden"] == 42, "Dining chair overlap changed")
    with Image.open(folder/"before-after.png") as pair, Image.open(folder/"comparison.png") as whole:
        for i in range(2):
            a = left+i*(8*w+4)
            cut = whole.crop((a, top, a+256, top+224))
            require(cut.tobytes() == pair.crop((260*i, 0, 260*i+256, 224)).tobytes(), "Revised framing")
            if i == 0 and "view" in info:
                with Image.open(folder.parent/"sfc-view.png") as before:
                    require(before.tobytes() == cut.tobytes(), "First pass changed")


if __name__ == "__main__":
    main()
