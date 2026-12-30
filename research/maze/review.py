"""Static staging and comparisons, separate from runtime graphics or live saves."""
import json

import numpy as np
from PIL import Image, ImageChops

from research import require
from .navigation import project
from .viewer import HTML

# These are composition anchors for a scale sprite. They are not spawn instructions.
VIEWS = {"d40in1": (32, 33), "d40in2": (28, 64), "d40in6": (37, 16),
         "d40in12": (8, 41), "d40ev2": (13, 17), "d40ev5": (25, 34)}

# Reviewed mapJump sites in each story sequence. Coordinates live on the
# receiving floor. Never project a return on the memory's own canvas.
RETURNS = {"d40ev1": (20644, 20757), "d40ev2": (21454, 21697),
           "d40ev3": (22186,), "d40ev4": (22380,), "d40ev5": (22912, 23161)}

# Only these movement events launch travel scripts. The other 0C events on
# the route are story cues. IDs index mes_list.bin (Data.GetScriptName).
TRAVEL = {
    3065: ("d40in1", "darkwarp", "Checkpoint selection"),
    3075: ("d40in6", "djump01b", "Floor 6 or hub"),
    3076: ("d40in11", "djump02b", "Floor 11 gate"),
    3077: ("d40in16", "djump03b", "Floor 16 or hub"),
    3078: ("d40in21", "djump04b", "Summit or hub"),
    3139: ("d40in22", "djump05", "Return to hub"),
}
# The map coordinate here is the actor's initial position. Bridge follows a
# choice in Temple, so it has no separate actor on floor 15.
MEMORY_ACTORS = {
    3066: ("d40in6", "dhal000", "Courtyard"),
    3067: ("d40in11", "dtat000", "Dining room"),
    3068: ("d40in16", "dboy000", "Temple"),
    3069: ("d40in21", "dboy010", "Woodland"),
}


def staged(base, info, fx, folder):
    """A closed door and a still from the torch sheet. No simulated mesh animation."""
    image = base.copy()
    if info["doors"]:
        with Image.open(folder/"doors.png") as overlay:
            image.paste(overlay, mask=overlay)
    for layer in info["layers"]:
        for point in layer.get("effects", []):
            if point["model"] != "fire_purple02":
                continue
            # One representative frame. Placement uses the child X offset and the
            # top of the brazier. Glow size and blend are visual approximations.
            x, y = point["origin"]
            child = fx.models[point["model"]]["objects"][0]
            x += round(child["position"][0]*36)
            y -= round(child["position"][2]*36)
            point["still"] = [x, y]
            glow = fx.images["njm_purple01.png"]
            box = (x-32, y-32, x+32, y+32)
            light = Image.new("RGB", glow.size)
            light.paste(glow, mask=glow)
            image.paste(ImageChops.add(image.crop(box), light.point(lambda v: v//3)), box)
            flame = fx.images["purhonoo1.png"].crop((0, 0, 21, 32))
            image.paste(flame, (x-10, y-17), flame)
    return image


def compare(name, folder, info, rendered, scale):
    """Identical framing on both sides, including the same scale marker."""
    rendered.save(folder/"sfc.png")
    if name not in VIEWS:
        return
    with Image.open(folder/"scene.png") as image:
        source = image.resize(rendered.size, Image.Resampling.LANCZOS)
    w, h = rendered.size
    pair = Image.new("RGB", (w*2+4, h), "#907e64")
    pair.paste(source)
    pair.paste(rendered, (w+4, 0))
    pair.save(folder/"comparison.png")
    xy = VIEWS[name]
    x, y = project(xy, info["navigation"]["offset"], 8)
    require(0 <= x < w and 0 <= y < h, "Scale point off artwork")
    left = min(max(x-124, 0), w-256)
    top = min(max(y-(166 if name == "d40in1" else 116), 0), h-224)
    info["view"] = dict(box=[left, top, 256, 224], cell=list(xy), sprite=[x-8, y-24])
    for label, image in [("source", source), ("sfc", rendered)]:
        cut = image.crop((left, top, left+256, top+224))
        cut.paste(scale, (x-8-left, y-24-top), scale)
        cut.save(folder/(label+"-view.png"))
        if label == "source":
            pair = Image.new("RGB", (516, 224), "#907e64")
            pair.paste(cut)
        else:
            pair.paste(cut, (260, 0))
    pair.save(folder/"viewport.png")


def waypoints(name, records):
    """Separate script positions, linked jumps and raw records. Keep off-art coordinates."""
    nav = records[name]["navigation"]
    scene = name.startswith("d40ev")
    points = {}

    def add(kind, item, note, label=None):
        x, y = item["xy"]
        point = points.setdefault((kind, x, y), dict(kind=kind, xy=[x, y], notes=[],
                                  visible=item["in_art"], candidate=item.get("candidate", False)))
        point["notes"].append(note)
        if label:
            point["label"] = label

    if name == "d40in1":
        # AreaMap.AreaUpdate overrides the global C1 jump after lookup.
        add("arrival", dict(xy=[32, 60], in_art=True, candidate=True),
            "AreaMap.AreaUpdate, method 2017", "World map arrival")

    for item in nav["inbound"]:
        if "line" in item:
            add("script", item, "L"+str(item["line"]))
            continue
        source, slot = item["source"], item["slot"]
        linked = source in records and records[source]["navigation"]["exits"][slot]["source_cells"]
        add("arrival" if linked else "slot", item, f"{source} slot {slot}")
    for item in nav["triggers"]:
        if "exit" in item:
            entry = nav["exits"][item["exit"]]
            # The three ev4 jump cells have no demonstrated role in the scene.
            kind = "exit" if not scene and item["effective"] & 8 else "record"
            add(kind, item, f'to {entry["target"] or entry["id"]} {tuple(entry["xy"])}')
        elif not scene and "action" in item and item["effective"] & 8:
            op, arg = item["action"]
            event = (op << 8) | arg
            if event in TRAVEL:
                room, script, label = TRAVEL[event]
                require(name == room, "Unexpected travel event")
                add("warp", item, f"{script} · event {event}", label)
            elif op == 22:
                add("exit", item, f"StartAreaMap · {arg}", "World map exit")
    for actor in nav.get("actors", []):
        if actor["event"] in MEMORY_ACTORS:
            room, script, label = MEMORY_ACTORS[actor["event"]]
            require(name == room, "Unexpected memory actor")
            add("memory", actor, f"{script} · initial actor position", label+" event")
    return list(points.values())


def return_point(name, records):
    """A scene's return link must land on the receiving floor's own script marker."""
    sites = RETURNS[name]
    jumps = {p["line"]: (floor, tuple(p["xy"]), p["in_art"]) for floor, info in records.items()
             for p in info["navigation"]["inbound"] if p.get("line") in sites}
    destinations = set(jumps.values())
    require(len(jumps) == len(sites) and len(destinations) == 1, "Memory return changed")
    floor, xy, visible = destinations.pop()
    require(floor.startswith("d40in") and visible, "Memory return outside floor artwork")
    return dict(room=floor, xy=xy, lines=sites)


def viewer(folder, records, memories):
    view = {}
    for name, info in records.items():
        nav = info["navigation"]
        m = info["conversion"]
        revised = memories.get(name)
        shared = info.get("shared", {})
        view[name] = dict(exact=m["exact_flip_tiles"],
                          shared=[shared["tiles"], shared["substituted_cells"]] if "tiles" in shared else None,
                          canvas=info["canvas"], view=revised["view"] if revised else info.get("view"),
                          revised={k: revised[k] for k in ("tiles", "hidden", "planes")} if revised else None,
                          grid=nav["grid"], offset=nav["offset"], points=waypoints(name, records),
                          tiles=m["tiles"], loss=m["substituted_cells"], events=nav["numbered"],
                          actors=len(nav["actors"]), doors=len(info["doors"]),
                          exits=len(nav["exits"]), missing=info["alpha_unavailable_tail"],
                          layers=[r["name"] for r in info["layers"]])
        if name in RETURNS:
            view[name]["back"] = return_point(name, records)
    (folder/"index.html").write_text(HTML.replace("/*ROOMS*/", json.dumps(view)))
