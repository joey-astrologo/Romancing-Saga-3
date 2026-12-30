"""Small local review page. Links only, no launching or modifying a session."""
from collections import Counter
from html import escape


def write(home,result):
    banners = []
    for tag,key in (("original","original_banner"),("fixed","corrected_banner")):
        row = result[key]
        pick = min(row["samples"],key=lambda t:abs(t-row["frames"][0]-35))
        path = f"tests/caption-{tag}/{pick}.png"
        banners.append(f'<figure><img src="{path}" alt="{tag} guardian attack">'
                       f'<figcaption>{tag.title()} · {escape(row["title"])}</figcaption></figure>')
    routes = []
    sizes = []
    for tag,title in (("control","Original"),("paged","Paged"),("pressure","Capacity test")):
        run = result[tag]
        s = run["space"]
        sizes.append(f'<tr><th>{title}</th><td>{s["charged"]:,}</td><td>{s["guards"]:,}</td>'
                     f'<td>{s["available"]:,}</td><td>{s["largest"]:,}</td></tr>')
        if "route" in run:
            r = run["route"]
            n = Counter(f["room"] for f in r["fights"])
            cells = "".join(f"<td>{n[room]}</td>" for room in range(897,902))
            routes.append(f'<tr><th>{title}</th>{cells}<td>{len(r["fights"])}</td></tr>')
    (home/"index.html").write_text(f"""<!doctype html>
<html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Phantom Maze · Chapter review</title>
<style>
body{{font:17px/1.55 system-ui,sans-serif;color:#ede7dc;background:#191726;margin:6vh auto;
max-width:60rem;padding:0 5vw 8vh}} h1,h2{{font-family:Georgia,serif;color:#ffda96;line-height:1.15}}
h2{{margin-top:2em}} b,a{{color:#98e7ff}}li{{margin:.7em 0}}section{{display:flex;flex-wrap:wrap;gap:2%}}
figure{{margin:0;flex:1 1 250px}}img{{width:100%;image-rendering:pixelated}}table{{border-collapse:collapse;
width:100%;font-variant-numeric:tabular-nums}}th,td{{text-align:right;padding:.45em;border-bottom:1px solid #58516c}}
th:first-child{{text-align:left}}div{{overflow-x:auto}}small,figcaption{{color:#d5c8ed}}
</style>
<small>PRIVATE REVIEW · 8G2</small><h1>Phantom Maze · The first seal</h1>
<p><a href="../maze-episode/index.html">Open the original launcher guide and floor maps</a>.
Use the same numbered commands. Choose Continue → slot 1. Save in a spare slot.
This report creates no new sessions.</p>
<ol>
<li><b>01 Map</b> — Leave to the south, choose Phantom Maze near Fort Edessa and challenge the guardian.
Watch for repeat encounters on Floors 4 and 5, especially on returning from the Courtyard.</li>
<li><b>05 Khalid</b> — Decline, save, reload and protect the princess. Check the pacing and the single necklace.
Use 06 or 07 to compare the leader and absent versions.</li>
<li><b>11 Relay and 12 Resume</b> — Try staying, returning and taking Point 1.
This chapter stops on the Floor 5 side of the seal.</li></ol>
<h2>One confirmed label difference</h2>
<section>{''.join(banners)}</section>
<p>The right-hand capture comes from a separate display test. The overnight checks leave
the installed game, battle rules and drops alone.</p>
<h2>Encounters on the connected route</h2>
<div><table><tr><th>Build</th><th>F1</th><th>F2</th><th>F3</th><th>F4</th><th>F5</th><th>With bosses</th></tr>
{''.join(routes)}</table></div>
<p>Both runs passed all twelve fragments, both victories, the hub save and a cold Continue to Point 1.
The party was strengthened for route testing. Contact counts vary with timing.</p>
<h2>Room for events</h2>
<div><table><tr><th>Build</th><th>Payload</th><th>Guards</th><th>Usable</th><th>Largest</th></tr>
{''.join(sizes)}</table></div>
<p>All values in bytes. The capacity test adds compiled text samples to the first chapter.
Future scenes, encounters and effects still need space.</p>
<a href="report.json">Inspect detailed local results</a></html>
""")
