"""Generate a standalone local guide from linked rooms and controller evidence."""
from html import escape
from itertools import groupby
import os
from pathlib import Path

import numpy as np
from PIL import Image

from research import require
from . import allrooms,field,ground,traverse
from .allrooms import START

NAMES = {n: (f"Floor {i}" if 1<=i<=20 else "Dining room" if k=="dining" else k.title())
         for i,(k,n) in enumerate(START.items())}
NAMES["field"] = "Sinon Woodlands"


def path(g,r,target,*,start=None):
    """Walk from the direct start, avoiding other automatic transfers."""
    allowed = g.reached.copy()
    for row in r.exits:
        x,y = ground.point(g.name,row[:2],back=True)
        if (x,y)!=target:
            allowed[y,x] = False
    start = start or ground.STARTS[g.name]
    steps = traverse.path(allowed,start,target)
    runs = [(k,len(list(a))) for k,a in groupby(key for key,_ in steps)]
    return [start,*[p for _,p in steps]],runs


def create(folder,bundle,grounds,rooms,routes):
    html = []
    def href(file):
        require(file.is_file(),f"Missing {file}")
        return escape(os.path.relpath(file,folder))
    def frame(tag,t):
        return href(field.probe.TEST/("atlas-"+tag)/f"{t}.png")
    def link(n):
        return f'<a href="#{n}">{NAMES[n]}</a>' if n in START.values() else NAMES[n]
    for i,(key,n) in enumerate(START.items()):
        g,r = grounds[n],rooms[n]
        xy = ground.STARTS[n]
        png = folder/(key+".png")
        # The layout's native RGB555 image, without sprites.
        rgb = r.reference[0]
        Image.fromarray(((rgb<<3)|(rgb>>2)).astype('u1')).save(png)
        photo = frame("start-"+key,900)
        launch = href(bundle/f"{i:02}-{key}.command")
        details = []
        for j,row in enumerate(routes):
            if row["room"]!=n:
                continue
            target = row["cell"]
            points,runs = path(g,r,target)
            points = [ground.point(n,p) for p in points]
            line = " ".join(f"{x*8+4},{y*8+4}" for x,y in points)
            x,y = points[-1]
            a,b = points[0]
            dest = row['target']
            kind = {"warp":"Test checkpoint","local":"Door","test":"Test only"}[row["kind"]]
            label = escape(row["prompt"] or "Walk through")
            text = " · ".join(f"{k} {v}" for k,v in runs)
            prompt = (f'<a href="{frame("travel-"+str(j),1090)}">{label}</a> · A confirms, B cancels'
                      if row["prompt"] else label)
            arrival = frame("travel-"+str(j),1520)
            details.append(f"""<details {'open' if not details else ''}>
              <summary>{kind} → {NAMES[dest]} &nbsp; {target}</summary>
              <p>{prompt}</p>
              <p class="steps">From the start · {text}</p>
              <svg viewBox="0 0 {rgb.shape[1]} {rgb.shape[0]}" role="img" aria-label="Route to {NAMES[dest]}">
                <image href="{png.name}" width="{rgb.shape[1]}" height="{rgb.shape[0]}"/>
                <polyline class="road" points="{line}"/>
                <circle cx="{8*a+4}" cy="{8*b+4}" r="6"/>
                <circle class="exit" cx="{8*x+4}" cy="{8*y+4}" r="6"/>
              </svg>
              <p><a href="{arrival}">Arrival {row['arrival']}</a> · {link(dest)}</p></details>""")
        html.append(f"""<article id="{n}"><header><div><small>START {i:02} · LOGICAL {xy}</small>
          <h2>{NAMES[n]}</h2></div><a href="#top">All starts ↑</a></header>
          <div class="grid"><div><a href="{photo}"><img loading="lazy" alt="{NAMES[n]} in Mesen" src="{photo}"></a>
          <p><a href="{launch}">{i:02}-{key}.command</a> · <a href="{png.name}">Full map</a></p>
          <code>make maze-playtest SCENARIO={key}</code></div><div>{''.join(details)}</div></div></article>""")
    body = TEMPLATE
    body = body.replace("{{menu}}"," ".join(link(n) for n in START.values()))
    body = body.replace("{{bundle}}",escape(os.path.relpath(bundle,Path.cwd())))
    (folder/"index.html").write_text(body.replace("{{rooms}}","\n".join(html)))


TEMPLATE = """<!doctype html>
<html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Phantom Dungeon · Field guide</title>
<style>
*{box-sizing:border-box}
:root{color-scheme:dark;--mint:#87e6c1;--gold:#ffce80}
body{margin:0 auto;padding:2rem 4vw;max-width:1180px;background:#13141b;color:#eeeae3;font:16px/1.55 system-ui}
h1,h2{font:normal clamp(31px,5vw,60px) Georgia,serif;letter-spacing:-.02em;margin:.35em 0}
h2{font-size:34px}p{max-width:77ch;margin:.7em 0}small{letter-spacing:.1em;color:var(--gold)}
a{color:var(--mint);text-underline-offset:4px}a:hover{color:white}
code{font:14px/1.6 ui-monospace,monospace;color:#c7c8d8;overflow-wrap:anywhere}
nav{display:flex;gap:7px;flex-wrap:wrap;margin:1.6rem 0}
nav a{padding:.3rem .7rem;border:1px solid #4a4958;border-radius:5px;text-decoration:none}
article{border-top:1px solid #55505c;margin-top:2.7rem;padding-top:1.3rem}
header{display:flex;align-items:center;justify-content:space-between}
.grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(385px,100%),1fr));gap:1.6rem}
img,svg{image-rendering:pixelated;display:block;width:100%;background:#101015}
svg{max-height:68vh}.road{fill:none;stroke:var(--gold);stroke-width:3;stroke-linejoin:round;stroke-dasharray:5 2}
circle{fill:var(--mint);stroke:#13141b;stroke-width:2}.exit{fill:var(--gold)}
summary{cursor:pointer;font-size:17px;font-weight:600}
details{border:1px solid #40404c;background:#1d1e28;padding:14px;border-radius:7px;margin-bottom:.6rem}
.steps{font-size:14px;color:#c7c8d8}
</style><body id="top">
<small>8G1 &nbsp; / &nbsp; PRIVATE PLAYTEST</small>
<h1>Phantom Dungeon</h1>
<p>Open the numbered command in Finder, then choose <b>Continue → slot 1</b> in Mesen.
Each command keeps its own saves. Use the make command for a fresh start.
Keep all files here. The released game cannot load these maps.</p>
<code>{{bundle}}</code>
<p>Open a route to see the path from the <b style="color:var(--mint)">green start</b> to the
<b style="color:var(--gold)">gold exit</b>. Directions count cells. A confirms a test prompt.
B cancels it. Step away and back to try again. The coordinates match the source viewer.</p>
<p>Story gates are temporary. The five memories have private walking starts and return prompts.
The south exit of the hub ends the test in the opening forest. Save screens still say Sinon Woodlands.</p>
<a href="../maze-preview/index.html">Source viewer</a> · <a href="report.json">Test report</a>
<nav>{{menu}}</nav>
{{rooms}}
</body></html>
"""
