"""Local-only checklist for the 8I2 candidate. All pictures come from replays."""
from html import escape

from research import require
from .aftermath_guide import HELP

NOTES = {
    0:"Press A. Watch the party step out and turn toward the table. The narration that follows should have no speaker tail. Stop when the desert appears.",
    3:"Press A. The solo traveler gets the wider narration window. Check that the text fits and has no speaker tail.",
    14:"Julian starts at the head of the bed, facing down. Press A. Muse should stay asleep. Walk right, then down around the bed and over to Charl. Face him and press A to start his conversation.",
    15:"Talk to Charl. After his explanation, talk to him again and choose “I’ll go with you.” Check all six names, then select a companion and check the remaining list. Once inside the dream, advance to Charl’s turn in battle. His name should be in English above Long Spear.",
    16:"Charl has already explained the dream. Press A for the same choice as in 15. Choose “I’ll go with you” to check the English names, or let Charl go alone. If you wait, leave the house after Muse wakes and walk back in. You should have control immediately, with Muse awake and Charl by the table.",
    17:"The first treasure guard should still be here even after the longest diversion.",
    18:"The second treasure guard should be waiting straight ahead.",
    19:"The same path should now be clear. The other encounter in the room should remain.",
    20:"The third treasure guard should still be here.",
    21:"The third treasure guard should be gone. Walk up to confirm the path is open.",
}


def write(home,report):
    names = list(report["boots"])
    require(len(names)==22,"Unexpected playtest count")
    def item(i):
        note = NOTES[i] if i in NOTES else HELP[i]
        return (f'<label><input type="checkbox" id="case{i}"><span><b>{escape(names[i])}</b>'
                f'{escape(note)}</span></label>')
    def photo(file,caption):
        require((home/file).is_file(),"Missing capture "+file)
        return (f'<figure><img src="{file}" width="256" height="224" alt="{caption}">'
                f'<figcaption>{caption}</figcaption></figure>')
    def pair(a,b):
        return '<div class="pair">'+a+b+'</div>'
    saved = "Your SNES controls were copied." if report["ports"] else "Mesen will use default controls."
    html = f"""<!doctype html>
<html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Inn and quest review · 8I2</title>
<style>
*{{box-sizing:border-box}}body{{background:#10191c;color:#f4edda;margin:0;font:17px/1.55 system-ui}}
main{{max-width:900px;margin:auto;padding:48px 22px}}small,b,a,summary{{color:#ffcf83}}
h1,h2{{font:normal 34px/1.08 Georgia,serif}}h1{{font-size:clamp(44px,7vw,68px);margin:.22em 0}}
h2{{margin:1.2em 0 .45em}}small{{font:bold 13px monospace;letter-spacing:.12em}}
a{{text-underline-offset:4px}}.copy,label{{display:flex;gap:14px}}#path{{flex:1;min-width:0;background:#263338;color:inherit}}
input,button{{border:0;border-radius:4px;padding:.65em;font:inherit}}button{{cursor:pointer;color:#151c1e;background:#ffcf83}}
label{{padding:16px 0;align-items:baseline;border-top:1px solid #395058;cursor:pointer}}
input[type=checkbox]{{flex:none;width:18px;height:18px;accent-color:#90d9c9}}input:checked+span{{opacity:.6}}
b{{display:block;font:600 16px/1.7 monospace;overflow-wrap:anywhere}}summary{{cursor:pointer;padding:14px 0}}
.pair{{display:grid;grid-template-columns:repeat(2,1fr);gap:16px;margin:16px 0}}
figure{{margin:0}}img{{display:block;width:100%;height:auto;image-rendering:pixelated;border:1px solid #425a60}}
figcaption,footer{{font-size:15px;color:#bbcdca;margin-top:.5em}}footer{{border-top:1px solid #395058;padding-top:1rem;overflow-wrap:anywhere}}
@media(max-width:540px){{.pair{{grid-template-columns:1fr}}main{{padding:30px 16px}}}}
</style><main><small>PRIVATE PLAYTEST &nbsp; / &nbsp; 8I2</small>
<h1>The inn and the diversion</h1>
<p>Use <strong>16</strong> to check the dream party list immediately or <strong>15</strong> to hear Charl’s explanation first. You can skip the inn, fourth Gate battle and Maze.</p>
<div class="copy"><input id="path" readonly aria-label="Playtest folder" value="{escape(report['folder'])}">
<button id="copy">Copy path</button></div>
<p>In Finder press ⇧⌘G, paste the path and press Return. Double-click a numbered launcher and choose <strong>Continue → slot 1</strong>. Save to slot 2 and quit Mesen before switching. Each start has its own battery. {saved}</p>
<h2>At the inn</h2>{item(0)}
<details><summary>Compare the same step in both builds</summary>
{pair(photo("turn-old.png","8I1 · Still facing the previous direction"),photo("turn-new.png","8I2 · Turned with the step"))}
</details>{item(3)}
<p>Both narration windows should have a straight top edge. The small triangle at the bottom right still prompts you to continue.</p>
{pair(photo("julian-1978.png","Julian and the party"),photo("thomas-1535.png","Thomas traveling alone"))}
<h2>At Muse’s bedside</h2>{item(14)}
<details><summary>See where Julian starts and where to find Charl</summary>
{pair(photo("sleeping-muse.png","14 · Above Muse, facing down"),photo("charl.png","15 · Below Charl, facing up"))}
</details>{item(15)}{item(16)}
{pair(photo("dream-party-1980.png","First choice · All six party members"),photo("dream-party-2450.png","After choosing Julian and Sarah"))}
<h2>Yang Fan’s diversion</h2>
<p>These saves use the indicated diversion outcomes. Compare the same doorway in each pair. The separate battle tests exercise the timer and the mandatory fight.</p>
{item(17)}
{pair(photo("second-chest-5h.png","5 hours · Second guard present"),photo("second-chest-10h.png","10 hours · Path clear"))}
{item(18)}{item(19)}
{pair(photo("third-chest-10h.png","10 hours · Third guard present"),photo("third-chest-20h.png","20 hours · Path clear"))}
{item(20)}{item(21)}
<details><summary>Other approved scenes and the long route</summary>
{''.join(item(i) for i in range(14) if i not in NOTES)}</details>
<h2>Already checked</h2>
<p>The Fire Fortress shortcut is preserved. The test travels through Fairyville, then moves the party within the jungle to test a butterfly exit. The ordinary route still counts matches and resets on a wrong choice.</p>
<p>For feedback, note the launcher number and what happened. Checkmarks stay in this browser when storage is available.</p>
<footer><a href="report.json">Build and quest evidence</a> · <a href="checks.json">Story replay log</a>
<p>{report["space"]["available"]:,} usable bytes left · Largest gap {report["space"]["largest"]} bytes</p>{report["rom"]}</footer></main>"""
    html += """<script>
const pathBox=document.getElementById("path"),copy=document.getElementById("copy");
copy.onclick=async()=>{pathBox.select();try{await navigator.clipboard.writeText(pathBox.value);copy.textContent="Copied"}
catch{copy.textContent="Press ⌘C"}};
for(const item of document.querySelectorAll('input[type=checkbox]')){
 const key=pathBox.value+'/'+item.id;
 try{item.checked=localStorage.getItem(key)==='1'}catch{}
 item.onchange=()=>{try{localStorage.setItem(key,item.checked?'1':'0')}catch{}};
}
</script></html>"""
    (home/"index.html").write_text(html)
