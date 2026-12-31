"""Offline review. Every view comes from the candidate cartridge and disposable inputs."""
from html import escape
import re

from enhanced.tests import retro
from research import require
from . import map_view, second_guide, starts, third_checks, trials
from .second_rewards import screen

HELP = dict(second_guide.HELP)
HELP.update({
    "seal-open":"Step north. Keep going starts the interlude. Return to entrance defers it.",
    "floor5-arts":"Press A. Check Khalid’s turns and the ghosts together. The party has 930 HP, 180 WP and level 48 in five weapon groups. Try Bullrush and Scattered Petals with Gekkabijin, Gale Slash and Doppelslasher with the Dragon Scale Blade.",
    "boy-open":"Step north. Choose Keep going for the full interlude with Julian and six party members. The Boy is absent.",
    "boy-present":"Choose Keep going with the Boy in reserve. Compare his opening and farewell.",
    "sarah":"Choose Keep going as Sarah. Check her conversation and return to Floor 11.",
    "boy-space":"Five members and an empty slot. The interlude should leave the roster unchanged.",
    "floor11":"Start on Floor 11 after the interlude. Head north and follow the voices.",
    "point2-ready":"Walk north and pick Point 2. It takes you straight to Floor 11.",
    "boy-away":"Press A on Floor 15. Follow them to reach the Bridge or wait to try again later.",
    "boy-member":"Press A with the Boy in reserve. Watch him step out. The elephant is awake for this reading.",
    "boy-retry":"Press A after a previous refusal. Check the shorter opening and choose Follow them.",
    "expert-storage":"Win with a full bag. Expect the Expert Ring in storage.",
    "expert-pending":"Win with the bag and storage full. Free a row and talk again to claim the ring once.",
    "point3-seal":"Step north to register Point 3. Stay on Floor 15 or return to the entrance.",
    "point3":"Walk north. Point 3 takes you back near the Floor 15 pedestal. Check the other destinations and B.",
    "wanderlust-loss":"A low-level party for testing defeat. Use Continue and slot 1 to retry.",
})

CHECKS = [
    "26 and 16 · Check hair against the railings, the two knocks, staggered arrivals and the group flashes.",
    "23 and 27 · Confirm the blocked and open seal. Defer once, then resume at Point 2.",
    "27–30 · Compare the Boy’s lines, the port and town scenes, Sarah’s farewell and your roster.",
    "31 · Follow the voices on Floors 11–14. Check doors, patrols and any broken battle art.",
    "33 or 34 · Wait once, retry, then follow. Check the Temple chase, Bridge rescue and Wanderlust.",
    "38 or 39 · Return to the hub and save in slot 2. Continue there and select Point 3.",
]

SHOTS = [
    ("At the rail",[(f"rail-{i}-{side}",f"{label} · {side}") for i,label in
                     [(0,"Hub"),(5,"Floor 5"),(10,"Floor 10"),(15,"Floor 15")] for side in ["behind","front"]]),
    ("Khalid and Tatyana",[("tests/marks-floor5-arts/1410","Courtyard approach"),
         ("tests/marks-floor5-arts/2060","Khalid turns"),("floor5-arts-2630","The reveal"),
         ("tests/marks-tatyana-away/1880","Staggered entrance"),("tests/marks-tatyana-away/2050","Below the rail"),
         ("tests/marks-tatyana-away/3875","Taotie")]),
    ("The interlude",[("boy-open-1410","The Boy"),("boy-open-1920","At the port"),
         ("boy-open-3250","The village"),("sarah-4080","Sarah’s farewell")]),
    ("The third memory",[("boy-member-1000","Party member"),("tests/marks-boy-away/1500","Temple"),
         ("tests/marks-boy-away/3300","Decision"),("tests/marks-boy-away/3880","Bridge"),
         ("tests/group-179/4870","Wanderlust"),("point3-1300","Return menu")]),
]


def views(raw,julian,vm,home):
    cases = starts.cases(vm)
    def capture(key,src,steps,photos):
        data = starts.seed(julian,src)
        d = retro.play(max(photos),trials.buttons(steps),[],photos,seed=data,raw=raw)
        require(d["save"]==data,"Review altered a seed")
        for t in photos:
            screen(d,t,home/(key+(f"-{t}" if key in cases else "")+".png"))
    for i,x,y in [(0,32,23),(5,41,16),(10,46,16),(15,62,16)]:
        for side,at in [("behind",y-3),("front",y)]:
            capture(f"rail-{i}-{side}",starts.Start(896+i,x,at,7),"",[900])
    for key,steps,photos in [("boy-open",third_checks.OPEN,[1410,1920,3250]),
                             ("sarah","910up 1070:3910:7a",[4080]),
                             ("floor5-arts","920a 1050:2510:7a",[2630]),
                             ("boy-member","920a",[1000]),
                             ("point3","910up 1080a",[1300])]:
        capture(key,cases[key],steps,photos)


def cards(shots):
    return '<div class="cards">'+"".join(
        f'<figure><a href="{path}.png"><img loading="lazy" src="{path}.png" alt="{escape(text)}"></a>'
        f'<figcaption>{escape(text)}</figcaption></figure>' for path,text in shots)+"</div>"


def write(folder,g,r,story,report,home):
    require(tuple(HELP)==tuple(starts.cases(story.vm)),"Check launcher names")
    head = second_guide.HEAD.split("<strong>PHANTOM")[0].replace("Point 2 playtest","Point 3 playtest")
    html = [head,"""<style>
    .tag{letter-spacing:.14em;text-transform:uppercase;color:#dec292;font-size:.8em}
    .focus{border-left:3px solid #86d8bb;padding:1em 1.25em;background:#20252b;margin:.8em 0}
    .focus p:last-child{margin:0}#todo label{display:block;padding:.38em 0}
    input{accent-color:#90dec8}#todo label:has(:checked){color:#89baaf}
    details:target summary{color:white}img:not([src^="tests/"]){top:0}
    .pair{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(300px,100%),1fr));gap:1.2rem}
    .pair .cards{grid-template-columns:1fr 1fr;gap:4px}.pair h3{margin-bottom:.35em}
    td{vertical-align:top}td:first-child{overflow-wrap:anywhere}h3{color:#e7ca96}
    </style><div class="tag">Phantom Maze   /   Private playtest   /   8H2b</div>
    <h1>Beyond the fourth Gate</h1>
    <nav><a href="#todo">Checklist</a><a href="#maps">Atlas</a><a href="#starts">41 starts</a>
    <a href="#scenes">Scenes</a><a href="#battles">21 battles</a><a href="#notes">Notes</a>
    <a href="report.json">Test data</a></nav>
    <div class="focus"><p><strong>Start with 27-boy-open.command</strong> · Continue → slot 1.
    Step north and choose <strong>Keep going</strong> for the Boy’s interlude. All four Gates are closed.</p>
    <p>For a shorter test, use <strong>31</strong> for Floor 11, <strong>33</strong> for the memory on Floor 15,
    or <strong>38</strong> for Point 3. The trial ends at this pedestal.</p></div>
    <p>Copy this folder into Finder with ⇧⌘G. Quit Mesen before switching starts.
    Each has its own saves. Use slot 2 or 3 for your progress and keep slot 1 for replays.</p>""",
    f'<code id="folder">{escape(str(folder))}</code> <button id="copy">Copy path</button>',
    '<section id="todo"><h2>What to check</h2>']
    for text in CHECKS:
        html.append(f'<label><input type="checkbox"> {escape(text)}</label>')
    html.append("""</section><section id="maps"><h2>Route atlas</h2>
    <p>Choose a map or click a blue exit. Hover for details. The thin red lines show the full patrol paths.
    Green marks arrivals. At a memory, speak to the figure and claim
    the reward before walking north to the pedestal. The Temple and Bridge are scripted scenes.</p>""")
    for layer,color,label in [("link","#98e7ff","Exits"),("arrival","#74e2ac","Arrivals"),
            ("fragment","#f9e68b","Fragments"),("story","#e6aeff","Story"),("patrol","#ff846b","Patrols")]:
        html.append(f'<label style="color:{color}"><input type="checkbox" value="{layer}" checked> {label}</label>')
    html.append('<button id="zoom">Toggle zoom</button><nav>')
    html.extend(f'<a href="#map-{i}">{i or "Hub"}</a>' for i in range(16))
    html.append('</nav>')
    html.extend(page.replace("<details ",'<details open ') if i==11 else page
                for i,page in enumerate(map_view.maps(g,r,story,home)))
    html.append('</section><section id="starts"><h2>Quick starts</h2><p>Starts 26–39 have the four sword arts. The two early losses and start 40 use regular stats.</p><table>')
    for i,k in enumerate(HELP):
        html.append(f'<tr><td><strong>{i:02} · {k}</strong></td><td>{escape(HELP[k])}</td></tr>')
    html.append('</table></section><section id="scenes"><h2>Scene review</h2>')
    for title,shots in SHOTS:
        html.append(f'<h3>{title}</h3>'+cards(shots))
    html.append("""</section><section id="battles"><h2>Battle review</h2>
    <p>Each pair shows the command menu and the next rendering phase. Select a frame for full size.
    Group 192 shares graphics between identical enemies. Group 248 uses smaller pictures for the trio.</p>
    <div class="pair">""")
    for row in sorted(report["renders"],key=lambda d:(d["floor"],d["group"])):
        n = row["group"]
        path = f"tests/group-{n}/"
        label = "Wanderlust" if n==179 else f"Group {n}"
        html.append(f'<div><h3>Floor {row["floor"]} · {label} · {row["allocated"]}/20 blocks</h3>'+
                    cards([(path+str(row["command"]),"Command"),(path+"mapped","Action")])+"</div>")
    html.append(f"""</div></section><section id="notes"><h2>Playtest notes</h2>
    <p>Download your checklist and notes before closing. All data stays on this computer.</p>
    <textarea id="memo" rows="6" aria-label="Playtest notes">8H2b · {report['rom'][:12]}
Start and slot
Floor or scene
What I did
What I saw
</textarea><button id="download">Save notes</button></section>""")
    script = second_guide.SCRIPT.replace("point-2-notes","point-3-notes").replace(
        'const a=document.createElement', '''const checks=[...document.querySelectorAll("#todo input")].map(
          el=>(el.checked?"[x] ":"[ ] ")+el.parentNode.textContent.trim()).join("\\n");
        const a=document.createElement''').replace("value],{type:","value,'\\n',checks],{type:")
    page = "\n".join(html)+script
    require(page.count('<polyline ')==132 and page.count('<details ')==16 and '#map-16' not in page,
            "Atlas coverage")
    for src in re.findall(r'(?:href|src)="([^"]+)"',page):
        if src.startswith("#"):
            require(f'id="{src[1:]}"' in page,"Broken anchor "+src)
        elif src!="report.json":
            require((home/src).is_file(),"Missing evidence "+src)
    (home/"index.html").write_text(page)
