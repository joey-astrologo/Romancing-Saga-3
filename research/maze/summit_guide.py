"""Offline checklist for a single immutable cartridge and its separate Mesen profiles."""
from html import escape
from . import fourth_guide

HELP = dict(fourth_guide.HELP)
HELP.update({
    "point4-seal":"Julian on Floor 20. Step north to register Point 4. Try Keep going, then walk south to return to Floor 20.",
    "point4":"Step north in the hub. Choose Point 4 and walk straight north. Press A facing Yama.",
    "summit-seal":"Sarah on Floor 20. Step north and register Point 4. Try Return to entrance, then use the hub relay.",
    "yama":"Press A facing Yama. Check his opening, artwork, escape refusal and turns. Win and watch the memory and Julian’s response.",
    "yama-sarah":"Press A with Sarah leading. Check her name, her response after the memory, and the party on return.",
    "yama-loss":"The opening party has no boost. Lose, Continue from slot 1 and confirm Yama is back at full health.",
    "master-storage":"Win with a full bag. Look for the storage message and one Master Ring in storage.",
    "master-full":"Win with a full bag and nine stored rings. Save in slot 2 and reload. Free a bag slot and step onto Yama’s spot, two steps north. Check the award happens once.",
    "summit-cleared":"Already cleared. Walk north through Yama’s spot to Return to hub. Choose Point 4 again. No blocked path, second fight or extra Ring.",
    "master-claim":"The battle is over and there’s space in the bag. Walk two steps north to claim the Ring. Step away and back to check it only happens once.",
    "summit-early":"One memory is incomplete. Press A. Expect a warning and a trip back to the hub without a battle or reward.",
})


def write(folder,home,report):
    quick = (52,53,48,57)
    extra = (47,51,54,55,56,58,59)
    def row(i):
        key = list(HELP)[i]
        name = f"{i:02}-{key}.command"
        return (f'<label><input type="checkbox" id="test{i}"><span><b>{name}</b>'
                f'{escape(HELP[key])}</span></label>')
    def group(indices):
        return "".join(row(i) for i in indices)
    path = escape(str(folder))
    text = """<!doctype html><html lang="en"><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Phantom Maze · Summit playtest</title>
<style>
*{box-sizing:border-box}body{background:#13111a;color:#eee9e6;font:17px/1.52 system-ui;margin:0}
main{max-width:950px;padding:3.5vw 22px 64px;margin:auto}header{display:flex;gap:25px;align-items:center}
h1,h2{font-family:Georgia,serif;font-weight:400;line-height:1.1;margin:.35em 0}
h1{font-size:clamp(44px,7vw,78px)}h2{font-size:32px;margin-top:1.25em}
small,figcaption,footer{color:#c1b8cc;font-size:14px}header small{letter-spacing:2px;color:#e7bc75}
img{image-rendering:pixelated;width:100%;display:block}header img{width:36%;max-width:324px}
input,button{font:inherit}button{background:#edca8e;color:#181321;border:none;border-radius:5px;cursor:pointer;padding:9px 16px}
#folder{background:#252131;flex:1;min-width:100px;color:#f1e8fc;border:1px solid #514661;padding:8px}
.path{display:flex;gap:8px}label{display:flex;align-items:baseline;gap:12px;padding:14px 0;border-bottom:1px solid #393243}
input[type=checkbox]{width:18px;height:18px;accent-color:#dbbb86;flex:none}b,summary{color:#efca91}
label b{display:block;font:600 16px/1.8 ui-monospace,monospace}input:checked+span{opacity:.62}
summary{cursor:pointer;margin:24px 0}section{display:grid;grid-template-columns:repeat(3,1fr);gap:16px}
figure{margin:0}figcaption{padding:8px 0}footer{margin-top:38px;overflow-wrap:anywhere}
@media(max-width:610px){header{flex-direction:column-reverse;align-items:flex-start}header img{width:100%}section{grid-template-columns:1fr}}
</style><main><header><div><small>PHANTOM MAZE &nbsp; / &nbsp; 8H3a–c</small>
<h1>The summit</h1><p>Start at <b>52-yama.command</b> to go straight into the fight. For the walk from the hub, start at <b>48-point4.command</b>.</p></div>
<img src="route-18300.png" alt="Yama and the party in battle"></header>"""
    text += f"""<h2>Open in Finder</h2><div class="path"><input id="folder" aria-label="Launcher folder" readonly value="{path}">
<button id="copy">Copy path</button></div>
<p>Press <b>⇧⌘G</b> in Finder, paste the path and press Return. Double-click a launcher, then choose <b>Continue → slot 1</b>.
Use slot 2 for your own test save. Quit Mesen before switching. Each launcher has its own saves and a copy of the SNES controls.</p>
<p>For a quick win, select <b>Scattered Petals</b> under Gekkabijin for each fighter and repeat.
The summit party has boosted equipment and level 50 weapon skills. Yama starts at 65,535 HP. Start 54 uses the weaker opening party.</p>
<h2>First pass</h2>{group(quick)}
<p>After the fight, watch the walk through Sinon, the eclipse, the party’s positions and the dialogue pointers. Save in slot 2 after you receive the Ring.
Quit and reopen the same launcher, Continue from slot 2 and check the path north.</p>
<details><summary>Show three reference frames from the playthrough</summary><section>"""
    for n,caption in ((1130,"Hub relay"),(22300,"The eclipse in Sinon"),(23900,"Return to the summit")):
        text += f'<figure><img src="route-{n}.png" alt="{caption}"><figcaption>{caption}</figcaption></figure>'
    text += f"""</section></details><h2>Other routes</h2>{group(extra)}
<details><summary>Earlier starts in the same build</summary>{group(i for i in range(len(HELP)) if i not in quick+extra)}</details>
<h2>Feedback</h2><p>For anything that looks off, note the launcher number, the line of dialogue or attack, and what you pressed. A screenshot helps with clipping or layering.</p>
<footer>Private test · Keep saves with this build. Checklist marks stay in this browser when local storage is available.<br>
{report['rom']}</footer></main>"""
    text += """<script>
const box=document.querySelector('#folder'),copy=document.querySelector('#copy');
copy.onclick=async()=>{box.select();try{await navigator.clipboard.writeText(box.value);copy.textContent='Copied'}
catch{copy.textContent='Press ⌘C'}};
for(const item of document.querySelectorAll('[type=checkbox]')){
 const key=box.value+'/'+item.id;
 try{item.checked=localStorage.getItem(key)==='1'}catch{}
 item.onchange=()=>{try{localStorage.setItem(key,item.checked?'1':'0')}catch{}};
}
</script></html>"""
    (home/"index.html").write_text(text)
