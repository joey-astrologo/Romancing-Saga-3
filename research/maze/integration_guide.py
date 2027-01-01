"""Private playtest guide. Keep the original launcher numbers stable."""
from . import integration, summit_guide

HELP = dict(summit_guide.HELP)
for name,key in zip(integration.LEADS,integration.KEYS):
    if key not in HELP:
        HELP[key] = f"Press A with {name} leading. Check the name and the party’s response after the memory."
HELP["lance"] = ("Ask Anna about the dream serum and say Yes. Walk left and down to exit. "
                 "Use X outdoors to reach the regional map, then X again to zoom out. "
                 "Choose the Pidona region and look for Phantom Maze near Pidona. All four gates are closed.")


def write(folder,home,report):
    from html import escape
    from research import require
    keys = list(HELP)
    require(set(HELP)==set(report["seeds"]),"Missing instructions")
    def checks(group):
        rows = []
        for key in group:
            n = keys.index(key)
            path = f"{n:02}-{key}.command"
            require((folder/path).is_file(),"Missing "+path)
            rows.append(f'<label><input id="s{n}" type="checkbox"><span><b>{path}</b>'
                        f'{escape(HELP[key])}</span></label>')
        return "".join(rows)
    first = ("yama-sarah","yama-katarina","summit-cleared")
    rest = tuple(k for k in integration.KEYS if k not in first)
    more = ("lance","point4","yama-loss","master-full","master-storage","master-claim","summit-early")
    old = [k for k in keys if k not in first+rest+more]
    text = """<!doctype html>
<html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Phantom Maze • Finale review</title>
<style>
*{box-sizing:border-box}body{background:#101419;color:#efece5;margin:0;font:17px/1.55 system-ui}
main{max-width:960px;margin:auto;padding:40px 22px}header{display:grid;grid-template-columns:1.4fr 1fr;gap:2em;align-items:center}
small{color:#ffcb81;font:bold 13px monospace;letter-spacing:2px}h1,h2{font:normal 36px/1.1 Georgia,serif}
h1{font-size:clamp(48px,6vw,72px);margin:.22em 0}h2{margin:1em 0 .35em}
header img,figure img{width:100%;image-rendering:pixelated}header img{border:1px solid #526061}
code,b,summary{color:#ffd597}summary{cursor:pointer;padding:1em 0}details{border-bottom:1px solid #38454f}
label{display:flex;align-items:baseline;gap:1em;padding:14px 0;border-top:1px solid #38454f}
b{display:block;font:600 16px/1.8 monospace}input[type=checkbox]{width:18px;height:18px;accent-color:#83d3b0;flex:none}
input:checked+span{opacity:.62}button,input{font:inherit;border:0;border-radius:5px;padding:.5em .8em}
button{cursor:pointer;color:#1b1a17;background:#ffd597;font-weight:600}
.path{display:flex;gap:.6em}.path input{flex:1;min-width:0;background:#2a333d;color:#f5f2ea}
figure{margin:0}aside{display:grid;gap:1em;grid-template-columns:repeat(3,1fr)}
figcaption,footer{font-size:14px;color:#bbc6cc}footer{overflow-wrap:anywhere;margin-top:2em}
@media(max-width:660px){aside,header{grid-template-columns:1fr}header img{max-width:340px}b{overflow-wrap:anywhere}}
</style><main>
<header><div><small>PHANTOM MAZE &nbsp; / &nbsp; 8H3d</small>
<h1>After Yama</h1>
<p>Start with <code>53-yama-sarah.command</code> for the sound check. You can go straight to the fight.
The eight leads share Sarah’s memory. The conversation back at the summit depends on who’s there.</p></div>
<img src="route-22300.png" alt="The party in the Sinon memory"></header>"""
    text += f"""
<h2>Open in Finder</h2>
<div class="path"><input id="folder" aria-label="Launcher directory" readonly value="{escape(str(folder))}">
<button id="copy">Copy path</button></div>
<p>Press ⇧⌘G in Finder and paste this path. Double-click a launcher and choose Continue → slot 1.
Use slot 2 for a new save. Quit Mesen before switching. Each start has its own battery and a copy of your SNES controls.</p>
<h2>Three quick checks</h2>
<p>Press A facing Yama. Choose Scattered Petals under Gekkabijin for each fighter and repeat.
The fast starts have 930 HP and level 50 weapon skills. Yama has 65,535 HP.</p>
{checks(first)}
<p>Listen for three quiet pauses during the baby scene. The eclipse effect should still play.
Katarina has a short response. Check that nobody disappears early, then look for one Master Ring.
Save, quit and reload the same launcher to check the clear flag.</p>
<details><summary>Five more leads</summary>{checks(rest)}</details>
<details><summary>From Lance, the relay, or a full inventory</summary>{checks(more)}</details>
<details><summary>Earlier test starts</summary>{checks(old)}</details>
<h2>Where to look</h2>
<aside>"""
    for n,label in ((1130,"Point 4 in the hub"),(18300,"Yama’s battle"),(23900,"The return conversation")):
        require((home/f"route-{n}.png").is_file(),"Missing reference frame")
        text += f'<figure><img src="route-{n}.png" alt="{label}"><figcaption>{label}</figcaption></figure>'
    text += f"""</aside><p>If anything looks off, note the launcher number and the exact line or attack.
A short clip is especially helpful for a sound or flicker.</p>
<footer>Private playtest · Keep each save with this build. Checkmarks stay in this browser when local storage is available.
<br>{report['rom']}</footer></main>"""
    text += """<script>
const pathBox=document.getElementById('folder'),copy=document.getElementById('copy');
copy.onclick=async()=>{pathBox.select();try{await navigator.clipboard.writeText(pathBox.value);copy.textContent='Copied'}
catch{copy.textContent='Press ⌘C'}};
for(const box of document.querySelectorAll('[type=checkbox]')){
 const key=pathBox.value+'/'+box.id;
 try{box.checked=localStorage.getItem(key)==='1'}catch{}
 box.onchange=()=>{try{localStorage.setItem(key,box.checked?'1':'0')}catch{}};
}
</script></html>"""
    (home/"index.html").write_text(text)
