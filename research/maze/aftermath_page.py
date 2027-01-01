"""Local HTML review card. No external assets, analytics or save access."""
from html import escape
from .aftermath_guide import HELP


def write(home,report):
    names = list(report["boots"])
    def group(*ids):
        return "".join(f'<label><input type="checkbox" id="case{i}"><span><b>{names[i]}</b>'
                       f'{escape(HELP[i])}</span></label>' for i in ids)
    controls = "Copied your SNES controller mappings." if report["ports"] else "Mesen is using default controls."
    html = f"""<!doctype html><html lang="en"><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>After the fourth Gate · Private playtest</title>
<style>
*{{box-sizing:border-box}}body{{margin:0;background:#10171b;color:#f0efe8;font:17px/1.55 system-ui}}
main{{max-width:960px;margin:auto;padding:40px 22px}}header,aside{{display:grid;grid-template-columns:1.25fr 1fr;gap:2rem;align-items:center}}
small,b,summary,a{{color:#ffcf89}}small{{letter-spacing:.18em;font:600 13px monospace}}
h1,h2{{font:normal 34px/1.1 Georgia,serif;margin:1em 0 .35em}}h1{{margin:.28em 0;font-size:clamp(45px,6vw,70px)}}
figure{{margin:0}}img{{display:block;width:100%;image-rendering:pixelated;border:1px solid #465658}}
figcaption,footer{{color:#b9cacc;font-size:14px;margin:.5em 0}}footer{{margin-top:2rem;overflow-wrap:anywhere}}
.copy,label{{display:flex;gap:1em}}label{{padding:15px 0;align-items:baseline;border-top:1px solid #3c4b53;cursor:pointer}}
b{{display:block;font:600 16px/1.7 monospace;overflow-wrap:anywhere}}input,button{{font:inherit;border:0;padding:.55em .75em;border-radius:5px}}
#folder{{background:#273339;color:inherit;flex:1;min-width:0}}button{{background:#ffcf89;color:#121818;font-weight:600;cursor:pointer}}
input[type=checkbox]{{flex:none;width:18px;height:18px;accent-color:#90d9c9}}input:checked+span{{opacity:.6}}
details{{border-bottom:1px solid #405054}}summary{{padding:1em 0;font-weight:600;cursor:pointer}}
aside{{grid-template-columns:repeat(3,1fr);gap:1em;align-items:start}}
@media(max-width:650px){{header,aside{{grid-template-columns:1fr;gap:.65em}}img{{max-width:380px}}}}
</style><main><header><div><small>PRIVATE PLAYTEST &nbsp; / &nbsp; 8I1</small><h1>After the fourth Gate</h1>
<p>Start with Julian, Sarah, solo Thomas and the mayor. The first three go straight to the scene in Lance. No Maze replay needed.</p></div>
<img src="lead-0-0-6-1800.png" alt="Six party members gathering at the inn"></header>
<h2>Open the launchers</h2><div class="copy"><input id="folder" aria-label="Playtest folder" readonly value="{escape(report['folder'])}">
<button id="copy">Copy path</button></div>
<p>Press ⇧⌘G in Finder, paste the path and press Return. Double-click a numbered file. Choose <strong>Continue → slot 1</strong>.
Use slot 2 to save progress. Quit Mesen before switching. Each start has a separate battery and profile. {controls}</p>
<h2>Four quick checks</h2>{group(0,2,3,8)}
<p>For the payment test, the purse starts at 8,250 and the reserve at 45,000. Expect 10,000 and 53,250 afterward.
Either other choice ends the dispute without payment. Reload slot 1 for another answer.</p>
<details><summary>Three more mayor situations</summary>{group(9,10,11)}</details>
<details><summary>Five more dream variants</summary>{group(1,4,5,6,7)}</details>
<details><summary>Last fight and Maze checkpoint</summary>{group(12,13)}</details>
<h2>What to watch</h2><aside>
<figure><img src="lead-0-0-6-2700.png" alt="Julian crossing the sand"><figcaption>Can you read the warning comfortably?</figcaption></figure>
<figure><img src="lead-0-0-6-3510.png" alt="The vision"><figcaption>Do the pauses, light and sound feel right?</figcaption></figure>
<figure><img src="payment-1260.png" alt="The mayor’s three choices"><figcaption>Is the compensation clear?</figcaption></figure></aside>
<p>After waking, walk south. If anything looks odd, note the launcher number and the last line you saw.
The dream uses the SFC field engine in place of the remaster movie.</p>
<footer>Private test saves only · Checkmarks stay in this browser when storage is available.<br>
<a href="checks.json">Replay results</a> · <a href="report.json">Build and quest evidence</a><br>{report["rom"]}</footer></main>"""
    html += """<script>
const field=document.querySelector('#folder'),copy=document.querySelector('#copy');
copy.onclick=async()=>{field.select();try{await navigator.clipboard.writeText(field.value);copy.textContent='Copied'}
catch{copy.textContent='Press ⌘C'}};
for(const box of document.querySelectorAll('input[type=checkbox]')){
 const key=field.value+'/'+box.id;
 try{box.checked=localStorage.getItem(key)==='1'}catch{}
 box.onchange=()=>{try{localStorage.setItem(key,box.checked?'1':'0')}catch{}};
}
</script></html>"""
    (home/"index.html").write_text(html)
