"""Run the private field experiment. No cartridge output or production dependency."""
import json
import os
from pathlib import Path

from PIL import Image

from research import require
from . import board, evidence, field
from .field import DEST, probe
from .gallery import write


def check_routes(cases):
    for name in ("meal", "door", "arch"):
        moving = field.ROUTES[name][1]
        for first, length, _ in moving:
            views = [v for n,v in cases[name]["views"].items() if first <= n < first+length]
            require(any(0 < v["hidden"] < v["opaque"] for v in views) and
                    any(v["hidden"] == 0 for v in views), f"{name} failed to cross")
    tour = cases["round"]
    require([r["room"] for r in tour["loads"]] == [885,530,885,592], "Missing return")
    for t,pos in [(1240,[56,328]), (1690,[256,248]), (2150,[96,464])]:
        require(tour["views"][t]["actor"] == pos, "Wrong destination cell")
    for case in ("fixed","normal","normal0"):
        views = cases[case]["views"]
        require(views[900]["sha256"] == views[1320]["sha256"], "Menu return changed the view")
        require(len(cases[case]["uploads"]) == 2, "Expected full graphics reload")
    require(cases["normal"]["views"][900] == cases["normal0"]["views"][900], "Control drift")
    # An idle party member can be at a different point in its animation.
    with Image.open(probe.TEST/"g1c-normal/1070.png") as a, Image.open(probe.TEST/"g1c-normal0/1070.png") as b:
        require(a.size == b.size == (512,478) and
                a.crop((112,0,512,478)).tobytes() == b.crop((112,0,512,478)).tobytes(), "Menu text drift")
    boot = probe.sha((probe.TEST/"g1c-boot/mesen.log").read_bytes())
    require(all(r["log"] == boot for r in cases.values()), "Review changed Mesen warnings")
    xs = [v["camera"][0] for v in cases["seam"]["views"].values()]
    ys = [v["camera"][1] for v in cases["south"]["views"].values()]
    require(min(v["camera"][0] for v in cases["fixed"]["views"].values() if "camera" in v) == 12
            and max(xs) == 756 and min(ys) == 13 and max(ys) == 541, "Missing camera extreme")
    require(xs[0]+256 < 800 and xs[-1]+256 < 800 and any(x < 800 < x+256 for x in xs)
            and len(set(x % 8 for x in xs)) >= 3 and len(set(y % 8 for y in ys)) >= 3, "Seam scroll")


def budget(room):
    first,second,end = evidence.addresses(room)
    return dict(dimensions=list(room.layers[0].shape[::-1]), grid_bytes=first, end=end, spare=65536-end,
                patterns=len(set(int(v)&1023 for layer in room.layers for v in layer.flat)),
                pages=[len(blob) for blob,_ in board.pages(room.pages)],
                layouts=[len(board.native.program(layer)[0]) for layer in room.layers], cgram=len(room.palettes))


def main():
    os.umask(0o077)
    DEST.mkdir(exist_ok=True, parents=True)
    require(DEST.resolve() == Path.cwd()/DEST, "Unexpected lab path")
    seed = field.julian()
    cases, boards = {}, {}
    for overlay in (False, True):
        rooms, game = field.experiment(overlay)
        boards["overlay" if overlay else "single"] = dict(
            sha256=probe.sha(game[0]), rooms={k:budget(v) for k,v in rooms.items()}, writes=game[1])
        for case in (("round","door","arch","meal","normal","normal0") if overlay else
                     ("fixed","seam","south")):
            rows = field.replay(case,game,seed)
            cases[case] = evidence.examine(case,rooms,game[1],rows)
    check_routes(cases)
    control = field.battle(probe.image(), "g1c-stock-battle")
    require(control == field.battle(game[0], "g1c-lab-battle"), "Battle/control mismatch")
    run = json.loads((probe.TEST/"g1c-round/run.json").read_text())
    results = dict(control=probe.sha(probe.image()), emulator=run["key"]["emulator"],
                   seed=probe.sha(seed), boards=boards, cases=cases, battle=control)
    (DEST/"report.json").write_text(json.dumps(results,indent=2,sort_keys=True)+"\n")
    write(cases, control[1])
    print("PASS",sum("camera" in v for case in cases.values() for v in case["views"].values()),
          "full frames and",sum(len(case["loads"]) for case in cases.values()),"loads,",DEST/"index.html")


if __name__ == "__main__":
    main()
