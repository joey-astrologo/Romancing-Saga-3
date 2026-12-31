"""Local playtest checklist and unmodified frame captures from the two playable builds."""
from collections import defaultdict
from html import escape
import re

from enhanced.tests import retro
from research import require
from . import map_view, second_guide, starts, third_checks, third_guide, trials
from .second_rewards import screen

HELP = dict(third_guide.HELP)
HELP.update({
    "point3-seal":"Step north after Wanderlust. Keep going enters Floor 16. The other choices return to the entrance or stay on Floor 15.",
    "point3":"Step north in the hub and choose Point 3 for Floor 16. All three earlier memories are complete.",
    "floor16":"Already on Floor 16. Head north to follow the voices.",
    "woods-away":"Press A on Floor 20. The Boy is absent. Choose to help, beat Zahhak, then go north to register Point 4.",
    "woods-member":"Press A. The Boy steps out of the party. Compare his opening and the family’s farewell.",
    "woods-retry":"Press A after a refusal. Check the shorter opening and try the fight.",
    "shard-storage":"Win with a full bag and storage space. Expect one Deathshard in storage.",
    "shard-pending":"Bag and storage are full. Win, save in slot 2, make room in the bag, then talk to the figure again. The reward should appear once without a second fight.",
    "point4-seal":"Step north after collecting the shard. Register Point 4 and choose whether to stay or return.",
    "point4":"At the hub with Point 4 active. Try all the destinations and B to cancel.",
    "zahhak-loss":"Opening party stats for the defeat test. Continue from slot 1 and try again.",
    "woods-sarah":"Sarah leads. Check her name on Continue and in the menu, then press A for her Woodland dialogue.",
})
CHECKS = [
    "33 · Check the controls before changing anything. Press A, then follow the Boy. Watch the bells, the crossing beneath the span and the rescue.",
    "34 · Quit Mesen, open the second launcher and confirm the same controls. Compare the Boy in reserve and the awakened elephant.",
    "39 · Step north and choose Point 3. Check that you land on Floor 16. Watch patrols, voices, stairs and battles on the way to Floor 20.",
    "16, 27 and 29 · Check Bella’s feet, Boris on both legs of his walk, the port exit and Sarah’s English name. Look for clipped text or pointers.",
    "42 or 43 · Press A. Try declining once, then talk again and help. Watch the Woodland staging and the Zahhak fight. Look for one Deathshard.",
    "47 and 48 · Register Point 4, return to the hub, save in slot 2 and Continue. Point 4 should lead back to Floor 20.",
]
PAIRS = [
    ("Dining Room · Bella and the chair","tatyana-away",2050),
    ("Dining Room · Boris approaching the table","tatyana-away",2615),
    ("Port · heading north","boy-open",2120),
    ("Temple · bell and wall","boy-away",2945),
    ("Bridge · passing under the span","boy-away",3695),
    ("Sarah · Continue","sarah",448),
    ("Sarah · party menu","sarah",1150),
]
SCENES = [
    ("Bridge and Woodland",[
        ("boy-away",3730,"Beyond the span"),("woods-away",1710,"The escape"),
        ("woods-away",2600,"On the path"),("woods-away",2860,"The decision"),
        ("woods-away",3270,"The intervention"),("point4",1300,"All four checkpoints")]),
    ("Three native window sizes",[
        ("point4-seal",1460,"Small · stopping point"),("point4-seal",1040,"Medium · registration"),
        ("tatyana-away",2570,"Large · English dialogue")]),
]


TRACKS = [
    # Zoom into the two lower bells. The links still open full frames.
    ("33 · Lower left bell as the Boy passes","boy-away",range(1828,1889,2),1856,"left-bell"),
    ("33 · Lower right bell by the temple door","boy-away",range(3036,3085,2),3060,"right-bell"),
    ("33 · Flight over the bell","boy-away",range(1956,2117,8),2004,""),
    ("33 · Behind the tower","boy-away",range(2700,2791,2),2762,""),
    ("33 · Diagonal stairs and upper landing","boy-away",range(2740,3101,4),2856,""),
    ("42 · Under the tree","woods-away",range(1788,2197,12),1860,""),
]
STAGE_CHECKS = [
    "33 · Press A. Look for a gold tip on each bell below the door as the Boy and his pursuer pass behind them. Watch both wings as the enemy flies down.",
    "33 · Watch the purple-clad figure walk diagonally between the rails, then turn west on the upper grass.",
    "42 · Press A. Both parents should stand clear of the tree through the conversation.",
    "34 and 43 · Optional replays with the Boy in the party. Check your controls after switching launchers.",
    "If still untested · Use 16 for the Dining Room, 29 for Sarah’s name, 39 for Floors 16–20 and 47–48 for Point 4.",
]


def stair_review(raw,previous,julian,vm,home):
    """Show the actual two-frame movement ticks at normal speed, with scrubbing."""
    from . import gallery
    seed = starts.seed(julian,starts.cases(vm)["boy-away"])
    folder = home/"steps"
    folder.mkdir(exist_ok=True)
    frames = list(range(2618,3103,2))
    for prefix,image in (("before",previous),("after",raw)):
        data = retro.play(frames[-1],trials.buttons(third_checks.TALK),[],frames,seed=seed,raw=image)
        require(data["save"]==seed,"Stair review wrote to battery")
        for t in frames:
            screen(data,t,folder/f"{prefix}-{t}.png")
    page = gallery.HEAD.replace("Mesen field review","Temple stairs · 33")+"""
    <style>
    body{max-width:1160px}h1{font-size:2rem;margin:.3rem 0}
    .cards{display:grid;grid-template-columns:1fr 1fr;gap:1rem}
    figure{position:relative}figure div{position:relative;aspect-ratio:256/150;overflow:hidden}
    figure img{top:-8%}figcaption{font-size:1rem}figure:last-child figcaption{color:#addecf}
    .controls{display:flex;align-items:center;gap:1rem;margin:1rem 0}
    button{font:inherit;background:#addecf;color:#142322;border:0;border-radius:5px;min-width:6em;padding:.5rem}
    input{flex:1;min-width:3em;accent-color:#addecf}output{font-variant-numeric:tabular-nums}
    @media(max-width:680px){.cards{grid-template-columns:1fr}body{padding:.75rem}}
    </style>
    <strong>PHANTOM MAZE · 33</strong><h1>Temple stairs</h1>
    <p>Watch his feet as he turns onto the stairs. The revised path crosses between the two rails and exits onto the grass beside the temple.</p>
    <div class="cards">
    <figure><figcaption>Previous walk</figcaption><div><img alt="Previous route" src="steps/before-2856.png"></div></figure>
    <figure><figcaption>Diagonal walk</figcaption><div><img alt="Revised route" src="steps/after-2856.png"></div></figure>
    </div>
    <div class="controls"><button>Play</button><input type="range" aria-label="Emulator frame" min="2618" max="3102" step="2" value="2856"><output>2856</output></div>
    <p>Drag the slider or use the arrow keys to step through the walk. Both recordings use the same inputs.</p>
    <script>
    const slider=document.querySelector('input'), button=document.querySelector('button');
    const views=document.querySelectorAll('img'), frames=new Map();
    const first=+slider.min, last=+slider.max;
    for(let t=first;t<=last;t+=2){
      frames.set(t,['before','after'].map(name=>{
        const image=new Image(); image.src='steps/'+name+'-'+t+'.png'; return image;
      }));
    }
    let tick=null, origin=null;
    function show(t){
      frames.get(t).forEach((frame,i)=>views[i].src=frame.src);
      slider.value=t; document.querySelector('output').textContent=t;
    }
    function pause(){
      cancelAnimationFrame(tick); tick=null; button.textContent='Resume';
    }
    function step(now){
      if(origin===null) origin=now-(+slider.value-first)*1000/60;
      const t=first+2*Math.floor((now-origin)*30/1000);
      show(Math.min(t,last));
      if(t>=last){tick=null; button.textContent='Replay';}
      else tick=requestAnimationFrame(step);
    }
    button.onclick=()=>{
      if(tick!==null){pause();return;}
      if(button.textContent==='Play'||+slider.value===last) show(first);
      origin=null; button.textContent='Pause'; tick=requestAnimationFrame(step);
    };
    slider.oninput=()=>{pause();show(+slider.value);};
    </script></body></html>"""
    (home/"stairs.html").write_text(page)


def bell_views(staged,julian,vm,home):
    # The earlier stair path reaches the right bell on different frames.
    # Give the close-ups their own baseline even at shared slider positions.
    frames = sorted({t for _,_,times,_,focus in TRACKS if focus for t in times})
    seed = starts.seed(julian,starts.cases(vm)["boy-away"])
    d = retro.play(frames[-1],trials.buttons(third_checks.TALK),[],frames,seed=seed,raw=staged)
    require(d["save"]==seed,"Bell review wrote to battery")
    for t in frames:
        screen(d,t,home/f"staged-boy-away-{t}.png")


def views(raw,control,julian,vm,old_vm,home,*,polish=False):
    shots = defaultdict(set)
    unchanged = {(key,t) for _,key,t in PAIRS if (key,t)!=("boy-away",2945)}
    for _,key,t in PAIRS:
        shots[key].add(t)
    approved = {}
    for before,image,script in [(True,control,old_vm),(False,raw,vm)]:
        cases = starts.cases(script)
        if polish:
            for _,key,times,_,focus in TRACKS:
                if not before or not focus:
                    shots[key].update(times)
        if not before:
            for _,group in SCENES:
                for key,t,_ in group:
                    shots[key].add(t)
        for key,times in shots.items():
            steps = {"sarah":"910select","boy-open":third_checks.OPEN,
                     "point4":"910up 1080a","point4-seal":"910up 1080a"}.get(key,third_checks.TALK)
            seed = starts.seed(julian,cases[key])
            d = retro.play(max(times),trials.buttons(steps),[],sorted(times),seed=seed,raw=image)
            require(d["save"]==seed,"Review wrote to battery")
            for t in times:
                if polish and (key,t) in unchanged:
                    if before:
                        approved[key,t] = d["video"][t]
                    else:
                        require(approved[key,t]==d["video"][t],f"Approved shot changed at {key} {t}")
                screen(d,t,home/(("old-" if before else "")+f"{key}-{t}.png"))


def comparisons(home):
    html = ['<section id="motion"><h2>Temple and Woodland</h2>',
            '<p>Drag a slider or use its arrow keys to compare the same moment in both builds. '
            'Select a frame to open it at native size.</p>']
    for title,key,times,t,focus in TRACKS:
        baseline,label = ("staged-","First 8H2e") if focus else ("old-","8H2d")
        for n in times:
            for prefix in (baseline,""):
                require((home/f"{prefix}{key}-{n}.png").is_file(),"Missing comparison capture")
        html.append(f'<article data-key="{key}" data-baseline="{baseline}" class="{focus}"><h3>{escape(title)}</h3>'+
                    third_guide.cards([(f"{baseline}{key}-{t}",label),(f"{key}-{t}","8H2e with gold tips")])+
                    f'<label>Frame <output>{t}</output><input type="range" aria-label="{escape(title)}" '
                    f'min="{times.start}" max="{times[-1]}" step="{times.step}" value="{t}"></label></article>')
    html.append("""</section>
    <script>
    document.querySelectorAll('#motion article').forEach(panel=>{
      const slider=panel.querySelector('input');
      slider.oninput=()=>{
        panel.querySelector('output').textContent=slider.value;
        panel.querySelectorAll('figure a').forEach((a,i)=>{
          const src=(i?'':panel.dataset.baseline)+panel.dataset.key+'-'+slider.value+'.png';
          a.setAttribute('href',src);
          a.querySelector('img').setAttribute('src',src);
        });
      };
    });
    </script>""")
    return "\n".join(html)


def write(folder,g,r,story,report,home,*,polish=False):
    require(tuple(HELP)==tuple(starts.cases(story.vm)),"Missing launcher help")
    head = second_guide.HEAD.split("<strong>PHANTOM")[0].replace("Point 2 playtest","Point 4 playtest")
    phase = "8H2e · Diagonal stairs" if polish else "8H2d"
    title = "Temple and Woodland playtest" if polish else "Through the Woodland to Point 4"
    link = '<a href="stairs.html">Watch the stairs</a><a href="#motion">Compare movement</a>' if polish else ""
    html = [head,"""<style>
    .tag{letter-spacing:.14em;text-transform:uppercase;color:#dec292;font-size:.8em}
    .focus{border-left:3px solid #86d8bb;padding:1em 1.25em;background:#20252b;margin:.8em 0}
    .focus p:last-child{margin:0}#todo label{display:block;padding:.42em 0}input{accent-color:#90dec8}
    #todo label:has(:checked){color:#89baaf}details:target summary{color:white}
    img:not([src^="tests/"]){top:0}img[src*="sarah-"]{height:100%}
    .pairs{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(420px,100%),1fr));gap:1.25rem}
    .pairs .cards{grid-template-columns:1fr 1fr;gap:6px}.pairs h3{margin:.25em 0}
    td{vertical-align:top;overflow-wrap:anywhere}h3{color:#e7ca96}
    #motion .cards{grid-template-columns:1fr 1fr}
    #motion .left-bell img{transform:scale(4);transform-origin:0% 63%}
    #motion .right-bell img{transform:scale(4);transform-origin:40% 63%}
    #motion label{display:flex;gap:.5rem;align-items:center;margin:.5rem 0 1.5rem}
    #motion input{flex:1;min-width:0;cursor:pointer}#motion output{font-variant-numeric:tabular-nums}
    </style>""",f"""<div class="tag">Phantom Maze · Private playtest · {phase}</div>
    <h1>{title}</h1>
    <nav><a href="#todo">Checklist</a>{link}<a href="#maps">Atlas</a><a href="#starts">51 starts</a>
    <a href="#scenes">Scene gallery</a><a href="#battles">19 battles</a>
    <a href="#notes">Notes</a><a href="report.json">Test data</a></nav>
    <div class="focus"><p>Start with <strong>33-boy-away.command</strong> or <strong>34-boy-member.command</strong>.
    Choose Continue → slot 1 and press A. For the new floors, open <strong>39-point3.command</strong>,
    step north and choose Point 3. Jump straight to the Woodland with <strong>42</strong>.</p>
    <p>Quit Mesen before switching starts. Each one has its own copy of the SNES controls and saves.
    Save in slot 2 or 3 to keep slot 1 ready for replays. This build stops at Point 4.</p></div>
    <p>In Finder, press ⇧⌘G and paste the folder path.</p>""",
    f'<code id="folder">{escape(str(folder))}</code> <button id="copy">Copy path</button>',
    '<section id="todo"><h2>What to check</h2>']
    for text in STAGE_CHECKS if polish else CHECKS:
        html.append(f'<label><input type="checkbox"> {escape(text)}</label>')
    html.append("</section>")
    if polish:
        html.append(comparisons(home))
    html.append("""<section id="maps"><h2>Route atlas</h2>
    <p>Choose a floor or click a blue exit. Hover over a marker for details. Red lines show patrols.
    Speak to the figure at each memory and collect the reward before using the pedestal to the north.
    The memory scenes play automatically between choices and battles.</p>""")
    for layer,color,label in [("link","#98e7ff","Exits"),("arrival","#74e2ac","Arrivals"),
            ("fragment","#f9e68b","Fragments"),("story","#e6aeff","Story"),("patrol","#ff846b","Patrols")]:
        html.append(f'<label style="color:{color}"><input type="checkbox" value="{layer}" checked> {label}</label>')
    html.append('<button id="zoom">Toggle zoom</button><nav>')
    html.extend(f'<a href="#map-{i}">{i or "Hub"}</a>' for i in range(21))
    html.append('</nav>')
    html.extend(page.replace("<details ",'<details open ') if i==16 else page
                for i,page in enumerate(map_view.maps(g,r,story,home)))
    html.append("""</section><section id="starts"><h2>Quick starts</h2>
    <p>Starts 26–39, 41–48 and 50 have 930 HP and four mastered sword arts.
    Use Gekkabijin for Bullrush and Scattered Petals or the Dragon Scale Blade for Gale Slash and Doppelslasher.</p><table>""")
    for i,k in enumerate(HELP):
        html.append(f'<tr><td><strong>{i:02} · {k}</strong></td><td>{escape(HELP[k])}</td></tr>')
    html.append('</table></section><section id="scenes"><h2>Before and after</h2><p>Previous and current SFC builds with matching inputs. Select any frame to enlarge it.</p><div class="pairs">')
    for title,key,t in PAIRS:
        html.append(f'<div><h3>{title}</h3>'+third_guide.cards([(f'old-{key}-{t}',"Previous"),
                    (f'{key}-{t}',"Current")])+"</div>")
    html.append("</div>")
    for title,group in SCENES:
        html.append(f'<h3>{title}</h3>'+third_guide.cards([(f"{key}-{t}",label) for key,t,label in group]))
    html.append("""</section><section id="battles"><h2>Battle review</h2>
    <p>Each pair shows the command menu and first stable action view. Groups 103 and 251 use smaller
    graphics to fit the SFC battle area. Watch for missing tiles during attacks or after a defeat.</p><div class="pairs">""")
    for row in sorted(report["renders"],key=lambda d:(d["floor"],d["group"])):
        n = row["group"]
        label = "Zahhak" if n==180 else f"Group {n}"
        path = f"tests/group-{n}/"
        html.append(f'<div><h3>Floor {row["floor"]} · {label} · {row["allocated"]}/20 blocks</h3>'+
                    third_guide.cards([(path+str(row["command"]),"Command"),(path+"mapped","Action")])+"</div>")
    html.append(f"""</div></section><section id="notes"><h2>Playtest notes</h2>
    <p>Download your checklist and notes before closing. All data stays on this computer.</p>
    <textarea id="memo" rows="6" aria-label="Playtest notes">{phase} · {report['rom'][:12]}
Start and slot
Floor or scene
What I did
What I saw
</textarea><button id="download">Save notes</button></section>""")
    script = second_guide.SCRIPT.replace("point-2-notes","point-4-notes").replace(
        'const a=document.createElement', '''const checks=[...document.querySelectorAll("#todo input")].map(
          el=>(el.checked?"[x] ":"[ ] ")+el.parentNode.textContent.trim()).join("\\n");
        const a=document.createElement''').replace("value],{type:","value,'\\n',checks],{type:")
    page = "\n".join(html)+script
    require(page.count('<polyline ')==178 and page.count('<details ')==21 and '#map-21' not in page,
            "Atlas coverage")
    for src in re.findall(r'(?:href|src)="([^"]+)"',page):
        if src.startswith("#"):
            require(f'id="{src[1:]}"' in page,"Broken anchor "+src)
        elif src!="report.json":
            require((home/src).is_file(),"Missing evidence "+src)
    (home/"index.html").write_text(page)
