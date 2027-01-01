"""Private side-by-side emulator captures. No external resources."""
from html import escape

from research import require


def write(home,report):
    builds = report["builds"]
    counts = [len(builds[tag]["battle"]) for tag in ("control","english","enhanced","quest")]
    require(counts==[8,41,41,41] and all(len(b["camp"])==41 for b in builds.values()),
            "Incomplete name review")
    options = "".join(f'<option value="{i}" {"selected" if i==16 else ""}>{i:02} · {escape(label)}</option>'
                      for i,label in enumerate(report["names"]))
    (home/"index.html").write_text("""<!doctype html>
<html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Party names · English review</title>
<style>
*{box-sizing:border-box}body{margin:0;background:#10191c;color:#f9f1de;font:17px/1.5 system-ui}
main{max-width:1120px;margin:auto;padding:38px 20px}small,figcaption,a{color:#ffcf83}
h1{font:normal clamp(38px,6vw,62px) Georgia,serif;margin:8px 0 20px}
header{display:flex;align-items:center;flex-wrap:wrap;gap:12px;margin:25px 0}
select,button{font:inherit;background:#1e3036;color:inherit;border:1px solid #638189;padding:9px;border-radius:4px}
button{cursor:pointer}button:hover{background:#375360}figure{margin:0}figcaption{padding:7px 0}
section{display:grid;grid-template-columns:1fr 1fr;gap:24px;margin-bottom:26px}
img{width:100%;height:auto;image-rendering:pixelated;display:block;background:#172327}
p{max-width:80ch}b{color:#adedd7}summary{cursor:pointer;padding:12px 0}
@media(max-width:720px){section{grid-template-columns:1fr}header{gap:6px}}
</style><main>
<small>ROMANCING SaGa 3 &nbsp; / &nbsp; PRIVATE PLAYTEST</small>
<h1>Battle command names</h1>
<p>The released English build matched <strong>8 of 41</strong> expected names in this encounter.
The corrected English, Enhanced and quest builds each matched <b>41 of 41</b>.
The count includes aliases and alternate records.</p>
<header><label for="name">Name</label><select id="name">"""+options+"""</select>
<button id="prev">Previous</button><button id="next">Next</button>
<label for="build">Compare with</label>
<select id="build"><option value="english">English candidate</option><option value="enhanced">Enhanced candidate</option>
<option value="quest">Quest playtest</option></select></header>
<section><figure><figcaption>Released English</figcaption><img id="old" alt="Released battle command" src="control/battle-16.png"></figure>
<figure><figcaption id="caption">English candidate</figcaption><img id="fixed" alt="Corrected battle command" src="english/battle-16.png"></figure></section>
<details><summary>Dream selection and camp checks</summary>
<section><figure><figcaption>Initial party</figcaption><img id="six" alt="Six names"></figure>
<figure><figcaption>After the first selection</figcaption><img id="five" alt="Five names"></figure></section>
<p>The camp menu matched every tested name on all four builds. The test changes the saved name index
while retaining the party’s sprites and stats.</p>
<figure><figcaption>Camp menu</figcaption><img id="camp" alt="Camp names"></figure></details>
<p>These are Mesen battle captures. The first five turns use the party selected with Charl.
The test then cycles through name IDs on the last actor. The character art and weapon stay the same.
It checks both the two tile rows in memory and the visible letters.</p>
<p>The test covers the ordinary blue command window. It does not certify every message,
optional event or embedded graphic in a full playthrough. <a href="report.json">Test results and build hashes</a></p>
</main><script>
const byId = id => document.getElementById(id);
const picker = byId('name'), build = byId('build');
function show(){
 const i = +picker.value, dir = build.value;
 byId('old').src = 'control/battle-'+i+'.png';
 byId('fixed').src = dir+'/battle-'+i+'.png';
 byId('caption').textContent = build.selectedOptions[0].textContent;
 byId('six').src = dir+'/picker-1980.png';
 byId('five').src = dir+'/picker-2220.png';
 byId('camp').src = dir+'/camp-'+(1+4*Math.floor(Math.max(0,i-1)/4))+'.png';
}
picker.onchange = build.onchange = show;
byId('next').onclick = () => { picker.selectedIndex = (picker.selectedIndex+1)%picker.length; show(); };
byId('prev').onclick = () => { picker.selectedIndex = (picker.selectedIndex+picker.length-1)%picker.length; show(); };
show();
</script></html>""")
