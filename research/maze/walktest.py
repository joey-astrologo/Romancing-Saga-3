"""Reproduce the private 8G1d trial and its ordinary Enhanced controls."""
from itertools import groupby
import json
import os
from pathlib import Path

import numpy as np
from PIL import Image

from enhanced.tests.boards import save_keys
from research import require
from . import board, field, gallery, ground, placement, playtest, traverse, walking
from .field import media, probe
from .traverse import DEST, SCENARIOS


def changes(first, second, frame, bounds=None):
    """Report even bounded animation differences. Fail on anything outside."""
    def read(name):
        with Image.open(probe.TEST/name/f"{frame}.png") as image:
            return np.asarray(image)
    a,b = read(first),read(second)
    require(a.shape==b.shape,"Different screen modes")
    y,x = np.where((a!=b).any(axis=2))
    if not len(x):
        return None
    require(bounds is not None, f"Frame {frame} changed")
    l,t,r,d = bounds
    require(x.min()>=l and x.max()<=r and y.min()>=t and y.max()<=d,
            f"Frame {frame} changed outside {bounds}")
    return dict(frame=frame, pixels=len(x), bounds=list(map(int,[x.min(),y.min(),x.max(),y.max()])))


def combat(raw):
    names = "g1d-normal","g1d-trial"
    stock = field.battle(probe.image(),names[0],detail=True)
    trial = field.battle(raw,names[1],detail=True)
    states,images,hits,party = stock
    require(states==trial[0] and len(hits)==18 and stock[2:]==trial[2:],
            "Changed battle state, party or damage")
    differences = []
    for n,h in sorted(images.items()):
        if h!=trial[1][n]:
            require(13590<=n<=13614,"Changed encounter, victory or return")
            differences.append(changes(*names,n,(152,130,190,171)))
    print(f"Battle matched {len(hits)} hits, {len(party)} party snapshots. "
          f"Floating number differences on {len(differences)} of 25 frames.")
    return dict(hits=hits, states=len(states), party=len(party), frames=len(images),
                popup_differences=differences)


def compare_saves(first, second):
    """Both pages have already passed the journal, CRC and core checks."""
    require(len(first)==len(second)==media.PAGE,"Invalid comparison pages")
    # Random power-on repeats on unmodified Enhanced differ in the lead
    # actor's saved mode bit (FB10) and the resulting two checksums.
    pace = media.HEADER + media.BASE - 5 - 32*24 + 16
    require(first[:media.HEADER]==second[:media.HEADER] and
            first[media.HEADER+2:pace]==second[media.HEADER+2:pace] and
            (first[pace]^second[pace]) in (0,128) and
            first[pace+1:media.CHECK]==second[pace+1:media.CHECK],
            "Save control changed beyond the lead actor mode bit")
    return dict(pace=[first[pace],second[pace]],
                different_bytes=[i for i,(a,b) in enumerate(zip(first,second)) if a!=b])


def controls(raw,seed):
    # Only the ordinary save test drops roaming field objects. NG+ and the
    # encounter run from the original controller route.
    normal = board.donor(seed,592,12,58)
    t,keys = media.route(0,0,1)
    ordinary,plus = [],[]
    for name,rom in (("stock",probe.image()),("test",raw)):
        rows,save = probe.run("g1d-ordinary-"+name,1620,save_keys(0,1),raw=rom,seed=normal,
            refresh=field.COLD,frames=[880,1190],
            observe='if n==880 then record("ctrl",ptr(0x1300),w(0xd0a7),w(0xd9aa),w(0xd9ac)) end')
        require(rows==[["ctrl","880","FF00B1","250","60","1D0"]],"Ordinary Continue")
        ordinary.append(media.only(normal,save,1))
        traverse.snapshot(save,1,592,(12,58))
        rows,save = probe.run("g1d-plus-"+name,t+600,keys,raw=rom,seed=seed,refresh=field.COLD,
            observe=f'if n=={t} then record("new",b(0x1f93),w(0xd0a7),w(0xd9aa),w(0xd9ac)) end')
        require(rows==[["new",str(t),"2","250","60","1D0"]],"NG+ arrival")
        page = media.only(seed,save,1)
        require(media.select(save)[1]==page,"NG+ slot selection")
        body = media.inspect(page,1,0,True)
        require(body[2]==0 and body[261:264]==bytes((80,80,2)) and
                body[-768:-766]==bytes((12,58)),"NG+ saved field")
        plus.append(page)
    names = "g1d-ordinary-stock","g1d-ordinary-test"
    changes(*names,880)
    pose = changes(*names,1190,(48,178,88,251))
    return dict(ordinary=compare_saves(*ordinary), save_sprite=pose,
                plus=compare_saves(*plus),
                battle=combat(raw))


def route(g):
    door, = g.nav["exits"][0]["source_cells"]
    steps = traverse.path(g.reached,ground.STARTS[g.name],tuple(door))
    return [(key,len(list(run))) for key,run in groupby(k for k,_ in steps)]


def review(reports):
    titles = {"d40in1":"Hub","d40in2":"Floor 1","d40in12":"Floor 11","forest":"Sinon Woodlands"}
    guide = ["Walk north to enter Floor 1, then south to return. The long southern path in the hub leads to Sinon Woodlands.",
             "Walk south to return to the hub or follow the route to the north door.",
             "This separate start keeps the full floor intact. Both doors lead back to the hub for this test."]
    content = [gallery.HEAD + """
<strong>PHASE 8G1d &nbsp; / &nbsp; PRIVATE PLAYTEST</strong>
<h1>Walking the Phantom Dungeon</h1>
<p>Choose Continue, then slot 1. The saves belong only to their own test cartridges.
These temporary doors skip story events. The save menu still says Sinon Woodlands.</p>
<nav id="top"><a href="#hub">Hub</a><a href="#floor1">Floor 1</a><a href="#floor11">Floor 11</a>
<a href="../maze-preview/index.html">Map viewer</a><a href="report.json">Measurements</a></nav>"""]
    for (key,name),note in zip(SCENARIOS.items(),guide):
        info = reports[name]
        content.append(f'<section id="{key}"><h2>{titles[name]}</h2><p>{note}</p>'
                       f'<p><code>MAZE_LEGACY=1 make maze-playtest SCENARIO={key}</code> · '
                       f'{info["connected"]:,} connected cells · <a href="#top">Back to top</a></p>')
        if info["steps"]:
            directions = " · ".join(f"{k.title()} {n}" for k,n in info["directions"])
            content.append(f'<details><summary>Route to north door · {info["steps"]} steps</summary>'
                           f'<p>Count in 8-pixel cells from slot 1. {directions}</p></details><br>')
        content.append('<div class="cards">')
        for n,view in sorted(info["views"].items()):
            src = f"../../enhanced/tests/g1d-walk{name}/{n}.png"
            require(probe.sha((DEST/src).read_bytes())==view["sha256"],"Missing field capture")
            x,y = view["cell"]
            caption = f'{titles[view["map"]]} · ({x}, {y})'
            content.append(f'<figure><a href="{src}"><img loading="lazy" alt="{caption}" src="{src}"></a>'
                           f'<figcaption>{caption} <small>· Frame {n}</small></figcaption></figure>')
        content.append("</div></section>")
    (DEST/"index.html").write_text("\n".join(content+["</body></html>"]))


def main():
    os.umask(0o077)
    require(DEST.resolve()==Path.cwd()/DEST,"Unexpected report directory")
    DEST.mkdir(parents=True,exist_ok=True)
    grounds,rooms,slots,ext,raw,writes = walking.build()
    ledger = placement.report(ext,raw,writes,slots)
    julian = field.julian()
    reports = {}
    for name,g in grounds.items():
        pos = g.check(ground.STARTS[name])
        data = traverse.seed(g,julian)
        saved = traverse.save_reload(name,raw,data,rooms[name].number,pos)
        playtest.confirm_disk(raw,data,name,pos)
        run = traverse.walk(g,data,rooms,ext,raw,writes)
        run.update(art=rooms[name].art,start=ground.STARTS[name],native=pos,offset=ground.OFFSETS[name],
                   connected=int(g.reached.sum()),exits=rooms[name].exits,
                   directions=route(g) if name!=ground.HUB else [],reload=saved,seed=probe.sha(data))
        reports[name] = run
        print(f'{name} passed disk boot, menu, reload and {run["checks"]} field checks')
    direct = traverse.walk(grounds[ground.HUB],traverse.seed(grounds[ground.FIRST],julian),
                           rooms,ext,raw,writes,from_floor=True)
    report = dict(placement=ledger,routes=reports,short_return=direct,controls=controls(raw,julian))
    (DEST/"report.json").write_text(json.dumps(report,indent=2)+"\n")
    review(reports)
    print(f"PASS {DEST}/index.html")


if __name__=="__main__":
    main()
