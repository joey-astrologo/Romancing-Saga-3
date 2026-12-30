"""Local-only gallery. Every capture opens the original Mesen PNG."""
from .field import DEST

TITLES = {
    "round": ("Hub round trip", "Hub → Floor 11 → hub → ordinary forest. The links are test exits."),
    "meal": ("Dining room", "Julian crosses the chairs toward the kitchen, then back toward the door."),
    "door": ("Doorway", "A fixed door silhouette covers Julian on the way in and out."),
    "arch": ("Southern approach", "Julian passes behind the arrival arch and returns. The black area also occludes him."),
    "fixed": ("Floor 11", "Single layer with four common pages. Open the menu, return and walk west, then east."),
    "seam": ("Page boundary", "Cross the source image seam at logical pixel 800. Walk to the eastern limit and back."),
    "south": ("Camera limits", "From the northern limit to the southern edge and back through the dark corridor."),
    "normal": ("Ordinary forest", "The test image uses the ordinary menu and returns to the same field view."),
    "battle": ("Encounter", "A separate cold run matches the unchanged Enhanced build before, during and after battle."),
}

HEAD = """<!doctype html>
<html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Phantom Dungeon · Mesen field review</title>
<style>
*{box-sizing:border-box}body{margin:0 auto;padding:1.5rem;max-width:1360px;background:#14151b;
color:#f7f1e6;font:16px/1.5 system-ui}h1,h2{font:normal clamp(27px,4vw,43px) Georgia,serif;margin:0}
h2{font-size:30px}p{margin:.45em 0 1em;color:#c6c4cd}a{color:#ebc577;text-underline-offset:4px}
nav{display:flex;gap:10px 18px;flex-wrap:wrap;padding:12px 0}section{border-top:1px solid #46444e;
margin:25px 0;padding-top:18px}.cards{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(285px,100%),1fr));gap:16px}
figure{margin:0;background:#21222b;border:1px solid #383944;border-radius:9px;overflow:hidden}
figure a{display:block;overflow:hidden;position:relative;aspect-ratio:8/7;background:#000}
img{image-rendering:pixelated;display:block;width:100%;position:absolute;top:-3.125%}
.flat{display:none;top:0}figcaption{padding:10px 12px;font-size:14px}small{color:#bcbfce}
label{display:inline-block;cursor:pointer;padding:6px 0;color:#addecf}input{accent-color:#addecf}
figure:has(input:checked) .flat{display:block}strong{color:#addecf;font-weight:600}
</style><body>"""

HEADER = HEAD + """
<strong>PHASE 8G1c &nbsp; / &nbsp; PRIVATE REVIEW</strong>
<h1>Phantom Dungeon in Mesen</h1>
<p>Open a frame for the uncropped capture. The optional flat view is a reconstruction using the
same sprite with foreground priority disabled. All coordinates are in field pixels.</p>"""


def card(name, n, v):
    route = "lab-battle" if name == "battle" else name
    raw = f"../../enhanced/tests/g1c-{route}/{n}.png"
    label = TITLES[name][0]+f" · Frame {n}"
    info, alternate, toggle = "", "", ""
    if "camera" in v:
        x,y = v["camera"]
        info = f"<br><small>Camera ({x}, {y}) · {v['hidden']} of {v['opaque']} sprite pixels hidden</small>"
        if v["hidden"]:
            alternate = f'<img loading="lazy" class="flat" alt="Flat comparison" src="{name}-{n}-flat.png">'
            toggle = '<br><label><input type="checkbox"> Show flat comparison</label>'
    return (f'<figure><a href="{raw}"><img loading="lazy" alt="{label}" src="{raw}">{alternate}</a>'
            f'<figcaption>Frame {n}{info}{toggle}</figcaption></figure>')


def write(cases, battle):
    links = "".join(f'<a href="#{key}">{title}</a>' for key,(title,_) in TITLES.items())
    content = [HEADER, f'<nav id="top">{links}<a href="report.json">Measurements</a></nav>']
    for key,(title,caption) in TITLES.items():
        views = cases[key]["views"] if key in cases else dict.fromkeys(battle,{})
        cards = "".join(card(key,n,v) for n,v in views.items())
        content.append(f'<section id="{key}"><h2>{title}</h2><p>{caption} <a href="#top">Back to top</a></p>'
                       f'<div class="cards">{cards}</div></section>')
    (DEST/"index.html").write_text("\n".join(content)+"\n</body></html>\n")
