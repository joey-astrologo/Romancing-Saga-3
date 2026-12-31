"""Offline review for the second relay. Never reference a live battery."""
from html import escape
import re

from enhanced.tests import retro
from research import require
from . import campaign,gallery,map_view,second_checks as tests,starts,trials
from .second_rewards import screen

HELP = dict(campaign.HELP)
HELP.update({
    "map":"Go north to the Sphinx. You can also visit the world map to the south and re-enter.",
    "encounter":"Enter Floor 1 and walk five more steps north. Wait for a passing patrol.",
    "relay":"Step north after the first memory. Keep going leads to Floor 6.",
    "resume":"Step north. Choose Point 1 to arrive on Floor 6, restart on Floor 1 or cancel.",
    "floor6":"Step north and choose Keep going. Follow the first patrols and listen for the new memories.",
    "tatyana-away":"Press A. Watch the family scene without Tatyana in the party. Choose Talk to fight.",
    "tatyana-member":"Press A with Tatyana in reserve. Compare her opening and reaction after victory.",
    "tatyana-alias":"Press A. Her alternate identity should give the same member dialogue.",
    "taotie-retry":"Press A after running away once. The opening changes. Choose Talk to try the fight.",
    "taotie-loss":"Choose Talk with the regular opening party. After a loss reload slot 1 and try again.",
    "ring-storage":"Win with a full bag. Look for the storage message and check the ring later.",
    "ring-pending":"Win with both full. Free a row in the bag and speak to the figure again. No second fight.",
    "seal-low":"Step north at Gate value 4. Read the warning. Try staying here and returning to the hub.",
    "seal-open":"Step north at Gate value 5. Look for the end of trial message. Both options are safe.",
    "point2":"Walk north and check all three destinations. Point 2 returns to Floor 10 near the seal.",
    "floor5-arts":"Press A to start Khalid’s memory. Everyone has Bullrush and Scattered Petals on Gekkabijin, plus Gale Slash and Doppelslasher on the Dragon Scale Blade. Check growth after the fight."
})


def views(folder,home):
    raw = (folder/"shared.sfc").read_bytes()
    for key,steps,times in [
        ("seal-low",tests.SEAL,[980]),("seal-open",tests.SEAL,[1120,1180]),
        ("point2",tests.RESUME,[1110,1270]),("tatyana-member",tests.REFUSE,[1000,2840]),
        ("tatyana-away",tests.TALK,[10650,11400])]:
        launcher = folder/f"{list(HELP).index(key):02}-{key}.command"
        src = (launcher.resolve().parent/"seed.srm").read_bytes()
        data = retro.play(max(times),trials.buttons(steps),[],times,seed=src,raw=raw)
        require(data["save"]==src,"Screen capture changed battery")
        for t in times:
            screen(data,t,home/f"{key}-{t}.png")


SHOTS = [
    ("Approach and threshold",[
        ("tests/threshold-1/905","Floor 1 · Closed"),
        ("tests/threshold-1/927","Floor 1 · Open"),
        ("tests/threshold-8/927","Floor 8 · Open"),
        ("tests/episode-relay/1190","Point 1 · Onward")]),
    ("Courtyard and Dining Room",[
        ("tests/march-khalid-member/1420","Khalid · Approach"),
        ("tests/march-nymph-retry/1550","Khalid · Retry"),
        ("tatyana-member-1000","Tatyana · Member"),
        ("tests/taotie-0/1550","The dining table"),
        ("tests/taotie-0/2210","The siblings"),
        ("tatyana-member-2840","The choice"),
        ("tests/group-178/mapped","Taotie · Action"),
        ("tatyana-away-10650","After the fight")]),
    ("The second checkpoint",[
        ("seal-low-980","Before the fourth closure"),
        ("seal-open-1120","After the fourth closure"),
        ("seal-open-1180","Safe destinations"),
        ("point2-1110","Hub · Resume")]),
    ("Equipment and encounters",[
        ("tests/group-155/mapped","Floor 4 · Returning pair"),
        ("tests/group-165/mapped","Floor 7 · Shared images"),
        ("tests/group-187/mapped","Floor 10 · Action"),
        ("shop","Taotie Pattern · Shop")])
]


HEAD = gallery.HEAD.replace("Mesen field review","Point 2 playtest")+"""
<style>
html{scroll-padding:1rem}body{max-width:1220px}h1{margin-top:.3em}
button,select{cursor:pointer;font:inherit;padding:.4em .75em;color:#f4ddb4;background:#2c2831;
border-radius:.45em;border:1px solid #706252}button:hover,button:focus-visible{border-color:#ffd897}
nav{align-items:center}label{margin-right:1em}summary{cursor:pointer;color:#f1cf92;padding:.6em 0}
svg{display:block;background:#101114;width:100%;height:75vh;image-rendering:pixelated}
details{border-top:1px solid #42424b}circle:hover,circle:focus{stroke:white;stroke-width:3px}
#maps.large svg{height:auto}code{user-select:all;overflow-wrap:anywhere;color:#fde5ba}
table{border-collapse:collapse;width:100%}td{padding:.65em .6em .65em 0;border-top:1px solid #363641}
td:first-child{width:28%;font-variant-numeric:tabular-nums}summary,h3{font-weight:500}
img[alt^="Taotie Pattern"]{top:0;height:100%}.cards{grid-template-columns:repeat(auto-fit,minmax(min(255px,100%),1fr))}
.hide-patrol .patrol,.hide-arrival .arrival,.hide-link .link,.hide-story .story,.hide-fragment .fragment{display:none}
textarea{width:100%;font:inherit;background:#22232b;color:inherit;padding:1rem;border:1px solid #716d79}
</style>
<strong>PHANTOM MAZE　 /　 PRIVATE PLAYTEST　 /　 8H1b</strong>
<h1>The second checkpoint</h1>
<nav><a href="#starts">Quick starts</a><a href="#maps">Maps</a><a href="#screens">Scenes</a>
<a href="battles.html">39 battle pairs</a><a href="#notes">Playtest notes</a><a href="report.json">Test data</a></nav>
<p>Open the folder below in Finder with ⇧⌘G. Double-click <strong>15-floor6.command</strong> and
choose <strong>Continue → slot 1</strong>. Step north and choose <strong>Keep going</strong>.
Use 01 for the whole route or 16 for the Dining Room. Quit Mesen before changing starts.</p>
<p>To replay Khalid’s scene, use <strong>26-floor5-arts.command</strong> and press A.
The party starts at 650 HP and weapon level 26 with four arts equipped and room to learn more.</p>
"""


SCRIPT = """
<script>
const maps=document.getElementById('maps');
function openMap(id){
  const map=document.getElementById(id);
  if(!map || map.tagName!=='DETAILS')return;
  maps.querySelectorAll('details').forEach(other=>other.open=other===map);
  map.scrollIntoView({block:'start'});
}
maps.addEventListener('click',e=>{
  const a=e.target.closest('a');
  if(!a)return;
  const id=a.getAttribute('href').slice(1);
  if(location.hash==='#'+id){e.preventDefault();openMap(id)}
});
addEventListener('hashchange',()=>openMap(location.hash.slice(1)));
openMap(location.hash.slice(1));
maps.querySelectorAll('input').forEach(el=>el.onchange=()=>maps.classList.toggle('hide-'+el.value,!el.checked));
document.getElementById('zoom').onclick=()=>maps.classList.toggle('large');
document.getElementById('copy').onclick=async function(){
  const path=document.getElementById('folder');
  try{await navigator.clipboard.writeText(path.textContent);this.textContent='Copied'}
  catch{const range=document.createRange();range.selectNodeContents(path);const s=getSelection();s.removeAllRanges();s.addRange(range);this.textContent='Press ⌘C'}
};
document.getElementById('download').onclick=()=>{
  const a=document.createElement('a');
  a.href=URL.createObjectURL(new Blob([document.getElementById('memo').value],{type:'text/plain'}));
  a.download='point-2-notes.txt';a.click();setTimeout(()=>URL.revokeObjectURL(a.href),2000);
};
</script></body></html>
"""


def write(folder,g,r,story,report,home):
    require(tuple(HELP)==tuple(starts.cases(story.vm)),"Launcher order changed")
    views(folder,home)
    html = [HEAD,f'<p><code id="folder">{escape(str(folder))}</code> <button id="copy">Copy path</button></p>',
        """<p>Each start has its own battery and profile. Save in slot 2 or 3 to keep the starting point.
        The review party has boosted stats and equipment except in the loss tests. The Mage Ring reward is an extra copy.</p>
        <section id="maps"><h2>Route atlas</h2>
        <p>On Floors 5 and 10, talk to the violet figure south of the pedestal. Resolve the memory and
        claim its reward before returning north. Point 2 ends the trial, including after all four Gates close.
        Select a blue exit to follow it. Hover over a marker to identify it.</p>"""]
    for layer,color,text in [("link","#98e7ff","Exits"),("arrival","#74e2ac","Arrivals"),
                             ("fragment","#f9e68b","Fragments"),("story","#e6aeff","Story"),
                             ("patrol","#ff846b","Patrols")]:
        html.append(f'<label style="color:{color}"><input checked type="checkbox" value="{layer}"> {text}</label>')
    html.append('<button id="zoom">Toggle zoom</button><nav>')
    for i in range(11):
        html.append(f'<a href="#map-{i}">{i or "Hub"}</a>')
    html.append("</nav>")
    html.extend(page.replace("<details ",'<details open ') if i==6 else page
                for i,page in enumerate(map_view.maps(g,r,story,home)))
    html.append('</section><section id="starts"><h2>Quick starts</h2><table>')
    for i,k in enumerate(HELP):
        html.append(f'<tr><td><strong>{i:02} · {k}</strong></td><td>{escape(HELP[k])}</td></tr>')
    html.append('</table></section><section id="screens"><h2>Scene review</h2>')
    for title,shots in SHOTS:
        html.append(f'<h3>{title}</h3><div class="cards">')
        for path,text in shots:
            html.append(f'<figure><a href="{path}.png"><img loading="lazy" src="{path}.png" alt="{text}"></a>'
                        f'<figcaption>{text}</figcaption></figure>')
        html.append("</div>")
    html.append(f"""</section><section id="notes"><h2>Playtest notes</h2>
    <p>Check the door sound, the Courtyard stride and the family scene. Try both choices and revisit
    Point 2. Record any visual issue with the floor and whether it happened during a command or attack.
    Save your notes before closing this page. They stay on this computer.</p>
    <textarea id="memo" rows="7" aria-label="Playtest notes">8H1b · {report['rom'][:12]}
Start and slot
Floor or scene
What I did
What I saw
</textarea><button id="download">Save notes</button></section>""")
    page = "\n".join(html)+SCRIPT
    require(page.count('<polyline ')==80 and page.count('<details ')==11 and
            '#map-11' not in page,"Map coverage")
    for src in re.findall(r'(?:href|src)="([^"]+)"',page):
        if src.startswith("#"):
            require(f'id="{src[1:]}"' in page,"Broken anchor "+src)
        elif src!="report.json":
            require((home/src).is_file(),"Missing evidence "+src)
    (home/"index.html").write_text(page)
