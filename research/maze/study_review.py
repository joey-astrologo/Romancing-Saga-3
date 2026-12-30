"""Local, self-contained diagnostic plots from the study, without artwork."""
from collections import Counter
from itertools import groupby

from . import ground


def diagram(floor,routes,walks,landing,radius):
    name = ground.ROOMS[floor]
    room = ground.read(name)
    dx,dy = ground.OFFSETS[name]
    y,x = room.reached.nonzero()
    left,top = int(x.min())+dx-3,int(y.min())+dy-3
    width,height = int(x.max()-x.min())+6,int(y.max()-y.min())+6
    paths = []
    for row,cells in groupby(zip(y,x),key=lambda p:p[0]):
        for _,items in groupby(enumerate(cells),key=lambda v:v[1][1]-v[0]):
            row_cells = [p[1] for _,p in items]
            paths.append(f"M{row_cells[0]+dx-.5} {row+dy}h{len(row_cells)}")
    out = [f'<svg viewBox="{left} {top} {width} {height}" role="img" aria-label="Floor {floor} patrol and encounter plot">',
           f'<path stroke="#31435b" d="{"".join(paths)}"/>']
    for p in routes:
        x,y = p["spawn"]
        points = " ".join(f"{a},{b}" for a,b in [p["spawn"]]+p["path"])
        out.append(f'<g class="path"><title>Group {p["group"]} · script {p["script"]:03X} · '
                   f'spawn ({x}, {y})</title><polyline points="{points}"/>'
                   f'<circle cx="{x}" cy="{y}" r=".55"/></g>')
    x,y = room.check(ground.STARTS[name])
    out.append(f'<path fill="white" d="M{x-1} {y+1}l1 -2 1 2z"><title>Entry ({x}, {y})</title></path>')
    if floor==5:
        x,y = landing
        out.append(f'<path fill="none" stroke="#f6c760" stroke-dasharray=".6 .6" stroke-width=".2" '
                   f'd="M{x} {y-radius}l{radius} {radius} -{radius} {radius} -{radius} -{radius}z"/>'
                   f'<circle cx="{x}" cy="{y}" r="1.1" fill="#f6c760"><title>Courtyard return ({x}, {y})</title></circle>')
    rows = []
    for tag,label in (("control","Playtest"),("paged","Paged")):
        fights = [f for f in walks[tag]["contacts"] if f["room"]==896+floor]
        counts = Counter(tuple(f["cell"]) for f in fights)
        for (x,y),n in counts.items():
            out.append(f'<circle class="{tag}" cx="{x}" cy="{y}" r="{.75 if tag=="control" else 1.1}">'
                       f'<title>{label} · {n} at ({x}, {y})</title></circle>')
        for f in fights:
            x,y = f["cell"]
            star = " *" if f["flags"]==31 else ""
            rows.append(f'<tr class="{tag}"><td>{label}{star}</td><td>{f["frame"]:,}</td>'
                        f'<td>{x}, {y}</td><td>{f["group"]}</td><td>{f["nearest"]}</td></tr>')
    note = ('<p><b>Gold dot</b> · Courtyard return. The diamond reaches the closest patrol. '
            'An asterisk marks battles after the memory.</p>' if floor==5 else '')
    return (f'<section id="floor{floor}"><div>{"".join(out)}</svg></div><div>'
            f'<h2>Floor {floor} · {len(routes)} patrols</h2>{note}'
            '<table><thead><tr><th>Run</th><th>Frame</th><th>Cell</th><th>Group</th><th>Gap</th></tr></thead>'
            f'<tbody>{"".join(rows)}</tbody></table>'
            '<p>Gap counts horizontal and vertical steps from the sampled cell to the nearest route '
            'for that group. Multiple fights can share a dot.</p></div></section>')


STYLE = """
*{box-sizing:border-box}body{margin:auto;padding:3vw;max-width:1100px;background:#0c1420;color:#f0f4fa;
font:16px/1.5 system-ui,sans-serif}h1,h2{line-height:1.2;margin:.6em 0}h1{font-size:clamp(28px,4vw,42px)}
p{max-width:78ch;color:#b6c9da}a,b,small{color:#f6c760}small{letter-spacing:.12em}
svg{width:100%;height: min(68vh,640px);display:block}section{margin-top:18px;padding:16px;border-radius:14px;
display:none;background:#162234;grid-template-columns:1.25fr 1fr;gap:20px}
table{border-collapse:collapse;font-size:14px;font-variant-numeric:tabular-nums;width:100%}
td,th{text-align:right;border-bottom:1px solid #30465f;padding:.32em}td:first-child,th:first-child{text-align:left}
.control td:first-child{color:#ff9c86}.paged td:first-child{color:#e3b1ff}
circle.control{fill:#ff9c86;stroke:#1d0e0a;stroke-width:.18}
circle.paged{fill:none;stroke:#e3b1ff;stroke-width:.38}
.path{fill:#52e5d6;stroke:#52e5d6;stroke-width:.24}.path:hover{stroke:white;stroke-width:.55}
polyline{fill:none;stroke-linejoin:round}label{cursor:pointer;margin-right:10px;display:inline-block;padding:6px}
input{accent-color:#52e5d6}input:checked+label{color:white}input:not(:checked)+label{color:#97abbf}
input[type=radio]:checked+label{background:#215963;border-radius:6px}
#paths:not(:checked)~section .path,#control:not(:checked)~section .control,#paged:not(:checked)~section .paged{display:none}
@media(max-width:740px){section{grid-template-columns:100%;padding:10px}svg{height:56vh}table{font-size:13px}}
"""


def render(result):
    idle = result["idle"]
    radius = idle["back"]["floor_distance"]
    css = "".join(f"#f{i}:checked~#floor{i}{{display:grid}}" for i in range(1,6))
    tabs = "".join(f'<input type="radio" name="floor" id="f{i}" {"checked" if i==5 else ""}>'
                   f'<label for="f{i}">Floor {i}</label>' for i in range(1,6))
    plots = "".join(diagram(i,[a for a in result["routes"] if a["floor"]==i],result["walks"],
                             idle["back"]["landing"],radius) for i in range(1,6))
    return f"""<!doctype html><html lang="en"><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Phantom Maze · Patrol study</title><style>{STYLE}{css}</style>
<body><small>PHANTOM MAZE &nbsp; / &nbsp; PRIVATE STUDY</small>
<h1>Where enemies catch up</h1>
<p>After the Courtyard, the nearest remaster patrol passes <b>{radius} cells</b> from the landing.
Standing still in the playtest triggered a battle after <b>{idle["back"]["to_contact"]} frames</b>
on refusal and <b>{idle["won"]["to_contact"]} frames</b> after victory.</p>
{tabs}<br>
<input type="checkbox" id="paths" checked><label for="paths">Route lines · remaster</label>
<input type="checkbox" id="control" checked><label for="control">Solid dots · playtest</label>
<input type="checkbox" id="paged" checked><label for="paged">Rings · paged test</label>
{plots}
<p>White triangle marks entry. Hover on a route for its script and spawn. The lines follow static
orders on the walkable grid. Dots and rings mark two separate SFC walks, excluding bosses.
Neither walk measures contact rates in the remaster.</p>
<a href="report.json">Open private measurements</a></body></html>
"""


def write(home,result):
    temp = home/"index.tmp"
    temp.write_text(render(result),encoding="utf-8")
    temp.replace(home/"index.html")
