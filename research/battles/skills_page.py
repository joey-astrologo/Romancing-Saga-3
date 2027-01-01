"""Local review with native help tiles, static previews and the original three drills."""
import json

from .help_review import preview


def render(report):
    data = json.dumps(dict(report,render=preview(report)),ensure_ascii=False)
    return PAGE.replace("/*REVIEW*/",data.replace("<",r"\u003c"))


PAGE = r"""<!doctype html>
<html lang="en">
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Enhanced 2.0 · Battle and menu review</title>
<style>
*{box-sizing:border-box}body{background:#10191d;color:#f2efe6;font:16px/1.5 -apple-system,BlinkMacSystemFont,system-ui,sans-serif;margin:0}
main{max-width:1110px;margin:auto;padding:34px 28px 65px}h1,h2,h3,p{margin:0 0 12px}h1,h2{font-family:Georgia,serif;font-weight:400;line-height:1.12;letter-spacing:-.025em}h1{font-size:clamp(32px,5vw,52px)}h2{font-size:34px}h3{font-size:18px;overflow-wrap:anywhere}
.kicker,small{display:block;letter-spacing:.13em;text-transform:uppercase;font-size:12px;font-weight:700;color:#96daca;margin-bottom:9px}.kicker:before{content:"✦";margin-right:9px;color:#ffd08a}
nav{display:flex;flex-wrap:wrap;gap:5px;margin:24px 0 32px;border-bottom:1px solid #374549}
nav a{padding:10px 15px;color:#becaca;border-bottom:3px solid transparent;text-decoration:none}
nav a[aria-current]{border-bottom-color:#ffd08a;color:#ffd08a}
a{color:#a5e6d6;text-underline-offset:3px}strong,b,summary{color:#ffda9e}summary{cursor:pointer}
p{max-width:83ch;color:#cfdbd9}.grid,.pair{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:16px;margin:20px 0}.pair{grid-template-columns:repeat(2,minmax(0,1fr))}
article,details,.well{background:#19262b;border:1px solid #34454a;border-radius:12px;padding:19px;min-width:0}
details{margin:15px 0}details[open] summary{margin-bottom:13px}article p:last-child{margin:0}
img,canvas{image-rendering:pixelated;display:block;width:100%}img{border-radius:5px;margin:0 0 15px;background:#0b1418}
code{font:14px ui-monospace,monospace;overflow-wrap:anywhere;color:#f5dcb3}
input,button,select{font:inherit;max-width:100%;color:#e5eeec;background:#0f181c;border:1px solid #4b6367;border-radius:7px;padding:9px 12px}
button,select{cursor:pointer}button:hover,nav a:hover{background:#34474b}
button.primary{background:#ffda9e;color:#221d14;border-color:#ffda9e;font-weight:600}
button:disabled{opacity:.45;cursor:auto}input[type=range]{accent-color:#ffda9e;width:170px;padding:0;vertical-align:middle}
.controls{display:flex;align-items:end;gap:12px;flex-wrap:wrap;margin:18px 0}
label{color:#b5cfc9;font-size:14px;min-width:0}label>span{display:block;margin-bottom:4px}
input,select,button{font-size:15px}input[readonly]{color:#a7b7b8}
.stretch{flex:1;min-width:180px}.stretch>*{width:100%}.metric{font-size:32px;font-variant-numeric:tabular-nums;margin:8px 0}.meter{height:6px;background:#0d1417;border-radius:6px;overflow:hidden;margin:9px 0}.meter div{height:100%;background:#9cdbcb}
.screen{background:#cfc4a5;border:3px double #867048;padding:8px;margin:10px 0}
.screen canvas{max-width:100%;margin:auto}#art canvas{width:416px}#gearArt{width:384px}#formArt{width:408px}
#art .screen{background:#d7d1b3}
.pill{display:inline-block;background:#203f40;color:#b0efde;border-radius:6px;font-size:13px;padding:3px 9px;margin-right:6px}
table{border-collapse:collapse;width:100%;text-align:left;font-variant-numeric:tabular-nums}th,td{border-bottom:1px solid #405054;padding:7px}th{color:#a6d7cb}.scroll{overflow:auto}.muted,footer{color:#a8b9b9;font-size:14px}footer{margin-top:28px;border-top:1px solid #374549;padding-top:15px}
ol{padding-left:23px}li{margin-bottom:5px}output{font-weight:700;color:#ffda9e}button:focus-visible,a:focus-visible,select:focus-visible,input:focus-visible{outline:3px solid #ffd08a}
@media(max-width:780px){main{padding:24px 15px}.grid,.pair{grid-template-columns:1fr}nav a{flex:1 0 40%;font-size:14px}article{padding:14px}img{max-width:380px}.controls{gap:8px}}
</style>
<main>
<div class="kicker">Romancing SaGa 3 &nbsp; / &nbsp; Enhanced 2.0 &nbsp; / &nbsp; Private review</div>
<h1>Battle and menu review</h1>
<nav aria-label="Review sections">
<a href="#play">01 &nbsp; Playtests</a><a href="#learning">02 &nbsp; Evasions</a><a href="#help">03 &nbsp; Skill help</a><a href="#stats">04 &nbsp; Menu previews</a>
</nav>
<section data-panel="play">
<small>8I3b · Three short battles</small>
<h2>One round per launcher</h2>
<p>These are the original 8I3b practice builds. The other tabs cover the new work without requiring another playthrough.</p>
<div class="controls"><label class="stretch"><span>In Finder press ⇧⌘G and paste this folder</span><input id="path" readonly onclick="this.select()"></label><button id="copy" class="primary">Copy folder</button></div>
<ol><li>Double-click a launcher. Choose <b>Continue → slot 1</b> and let the battle start.</li>
<li>Press <b>Down once</b> in Formation Skill, then <b>A</b>. Confirm the target if asked.</li>
<li>At the HP summary, press <b>A</b> for the next menu. Close Mesen without saving.</li></ol>
<div class="grid">
<article><small>01 · Two spells</small><a href="../battle-playtest/spells-1890.png"><img src="../battle-playtest/spells-1890.png" alt="First Wormhole reply"></a><h3>01-Wormhole.command</h3><p>Each Shadow Bolt should trigger one reply, hitting the caster first and then the other enemy. Watch for both animations and no spell damage to your side.</p></article>
<article><small>02 · Physical attacks</small><a href="../battle-playtest/physical-2620.png"><img src="../battle-playtest/physical-2620.png" alt="Wormhole caster attacking"></a><h3>02-No-spell.command</h3><p>Choose Wormhole again. Expect no reply. Two allies act first. Do the three casters taking their regular turns at the end feel natural?</p></article>
<article><small>03 · Open Delta</small><a href="../battle-playtest/delta-2190.png"><img src="../battle-playtest/delta-2190.png" alt="Reverse Delta attack"></a><h3>03-Reverse-Delta.command</h3><p>Check the Reverse Delta name, selection and attack animation with three active allies. Watch for any pause or graphical glitch.</p></article>
</div>
<p>Both Wormhole rounds should leave one formation point after recovery. The SFC cost label says WP. <a href="../battle-playtest/index.html">Full playtest guide and captures</a></p>
</section>
<section data-panel="learning" hidden>
<small>8I3c · Verified in a disposable battle build</small>
<h2>When can an evasion spark?</h2>
<p>With a fresh counter, the remaster accepts one extra roll whenever learning is possible. Earlier technique sparks then reduce the chance. The prototype uses the SFC battle counter and keeps the original random draw. Learning an evasion leaves the counter alone.</p>
<div class="controls">
<label class="stretch"><span>Enemy attack · hexadecimal ID</span><select id="attack"></select></label>
<label><span>Enemy spark level &nbsp; <output id="lv"></output></span><input type="range" id="level" min="0" max="41" value="3"></label>
<label><span>Prior sparks &nbsp; <output id="n"></output></span><input type="range" id="count" min="0" max="8" value="0"></label>
<button id="reset">First possible roll</button><button id="later">After one spark</button>
</div>
<div id="relation"></div><div class="grid" id="results" aria-live="polite"></div>
<p id="impact"></p>
<p class="muted">Each card counts accepted rolls and matching positions in the SFC random table. Bar scale runs from 0 to 50 accepted bytes. Actual encounters depend on the attack, actor, equipment, available slots and earlier draws. The middle card models the first change alone.</p>
<details open><summary>What changed in Mesen</summary>
<div class="scroll"><table><thead><tr><th>Skull Splitter</th><th>Level</th><th>Prior sparks</th><th>Roll</th><th>8I3b</th><th>8I3c</th></tr></thead><tbody id="observed"></tbody></table></div>
<p class="muted">Links open the test logs. With a full list or an unequipped mastered evasion there was no learning roll. An equipped evasion still dodged. Both Supernova control traces matched before and after.</p>
<p><b>One separate decision</b> &nbsp; A blinded character could still learn the evasion in <a href="before-blind.txt">8I3b</a> and <a href="after-blind.txt">8I3c</a>. The remaster excludes blinded actors earlier, even for an equipped evasion. This prototype retains the original SFC status checks.</p></details>
<details><summary>All 48 linked attacks</summary><div class="scroll"><table><thead><tr><th>Attack</th><th>Evasion</th><th>Difficulty</th><th>First possible level in 8I3b</th><th>With a fresh counter in 8I3c</th></tr></thead><tbody id="attacks"></tbody></table></div><p class="muted">Minimum levels are theoretical. They depend on facing an enemy that can use the attack. The three equipped-only attacks cannot teach an evasion at any normal level.</p></details>
<details><summary>Coverage and limits</summary>
<p>All 256 enemy records agree on 48 equipment links. There are 45 matching learnable attacks for 29 evasions. Headbutt $1D, Hooking Slash $3D and Bonecrusher $4A only use an equipped evasion at normal levels. Four further flag bits have no skill ID. These records are unchanged.</p>
<p>All 21 threshold bands and nine counts were compared mathematically. The 42 emulator runs use controlled SFC inputs. Remaster evidence comes from its tables and code. The random sequence and count history can differ.</p>
<p>Five of 320 original enemy slots have different spark levels in the remaster. Their Phantom Maze versions already use the remaster levels. The original enemy records stay intact.</p></details>
</section>
<section data-panel="help" hidden>
<small>8I5 · English copy review</small>
<h2>Compare the help in the SFC font</h2>
<p>All 103 technique and 42 spell descriptions match the supplied English remaster text after normalizing spaces and line breaks. Start with six descriptions that clarify effects. Four range labels and two copy edits are separate decisions. The full proposal takes 226 pages, down from 229.</p>
<div class="controls"><label><span>Review set</span><select id="set"><option value="new">12 proposals</option><option>Effect</option><option>Range</option><option>Copy</option><option value="all">All 145</option><option>Skill</option><option>Spell</option></select></label>
<label><span>Find in all entries</span><input id="search" type="search" placeholder="Name, effect or number"></label>
<label class="stretch"><span>Technique or spell</span><select id="skill"></select></label>
<button id="prev" aria-label="Previous entry">←</button><button id="next" aria-label="Next entry">→</button></div>
<div id="entry" aria-live="polite"></div><div class="pair" id="art"></div>
<div id="notes"></div>
<details><summary>How to read this comparison</summary>
<p>The original and proposed lines were compiled with the English font and checked through all 145 directory entries. Each page holds two 208 × 16 pixel rows. The background is illustrative. Only the text is rendered from game tiles.</p>
<p>Base prices exclude equipment discounts. The comparison checks damage types, group, area, remote flag, cost and routine. A remote flag describes a targeting rule. It may have little visible effect on a whole group. Conditional behavior and field use still deserve playtesting if edits are selected.</p></details>
</section>
<section data-panel="stats" hidden>
<small>8I5 · Layout studies only</small>
<h2>Two ways to show more information</h2>
<p>These mockups use the project font at native resolution and the current build’s values. Neither menu has been changed in the game.</p>
<div class="pair">
<article><small>Equipment · total armor weight</small><h3>Use the space beside defense</h3>
<label><span>Loadout or individual piece</span><select id="gear"></select></label>
<div class="screen"><canvas id="gearArt" width="128" height="32" aria-label="Defense summary with proposed weight"></canvas></div>
<p id="weight"></p><p class="muted">The summary already adds armor weight. Wt and the number fit in the two 24-pixel spaces it clears beside defense. Keeping the total here leaves item resistances visible. The redraw still needs checking during swaps.</p></article>
<article><small>Formation · active positions</small><h3>A second page of Y help</h3>
<label><span>Formation and party size</span><select id="form"></select></label>
<div class="screen"><canvas id="formArt" width="136" height="32" aria-label="Formation slots and speed in quarter steps"></canvas></div>
<p>Each step is a quarter of speed rounded down. At speed 19, a +2 adds 8 points. Slots follow battle order.</p>
<label><span>Example speed after armor &nbsp; <output id="sval"></output></span><input id="speed" type="range" min="1" max="40" value="19"></label>
<p id="project"></p><p class="muted">All 21 descriptions use both lines already. This extra page would need input, redraw and timing work. Broken formations lose the modifier. The preview excludes other turn-order effects.</p></article>
</div>
<p>My recommendation is to try total weight first and keep this formation reference here unless the extra in-game page feels worth another button press.</p>
</section>
<footer>Private review &nbsp; · &nbsp; <a href="report.json">Verification data</a> &nbsp; · &nbsp; <a href="../../../docs/phase8i5.md">Method and limits</a></footer>
</main>
<script>
'use strict';
const data=/*REVIEW*/;
const $=id=>document.getElementById(id),hex=n=>'$'+n.toString(16).toUpperCase().padStart(2,'0');
const option=(el,str,id)=>el.add(new Option(str,id));
function go(){
 const id=['play','learning','help','stats'].find(i=>location.hash==='#'+i)||'play';
 document.querySelectorAll('section').forEach(s=>s.hidden=s.dataset.panel!==id);
 document.querySelectorAll('nav a').forEach(a=>{
  if(a.hash==='#'+id)a.setAttribute('aria-current','page');else a.removeAttribute('aria-current')
 });
 scrollTo(0,0)
}
$('path').value=data.drills.folder;
$('copy').onclick=async()=>{
 $('path').select();
 try{await navigator.clipboard.writeText($('path').value);$('copy').textContent='Copied'}
 catch{ $('copy').textContent=document.execCommand('copy')?'Copied':'Press ⌘C' }
};
const odds=data.odds;
for(const a of odds.records){
 const row=$('attacks').insertRow(), d=a.difficulty;
 for(const cell of [hex(a.id)+' '+a.attack,hex(a.skill)+' '+a.name,d===255?'Equipped only':d,d===255?'—':Math.max(0,d-8),d===255?'—':Math.max(0,d-9)])row.insertCell().textContent=cell;
}
odds.records.forEach(a=>option($('attack'),hex(a.id)+'  '+a.attack,a.id));
function calc(){
 const a=odds.records.find(r=>r.id===$('attack').value*1),n=+$('count').value,level=+$('level').value;
 $('lv').value=level;$('n').value=n;
 $('relation').textContent=a.name+'   ·   '+(a.difficulty===255?'Equipped only':'Difficulty '+a.difficulty+'   ·   Gap '+(a.difficulty-level));
 const values=odds.grid[Math.min(20,Math.max(0,10+a.difficulty-level))][n];
 $('results').innerHTML=values.map((x,i)=>'<article><small>'+['SFC and 8I3b','Boundary alone','8I3c with counter'][i]+'</small><div class="metric">'+x+' / 256</div><div class="meter"><div style="width:'+x*2+'%"></div></div>'+odds.positions[x]+' of 1,024 positions</article>').join('');
 const c=odds.changes[n];
 $('impact').textContent='At this counter value, comparing all 45 attacks across the 38 original enemy level values gives '+c.more+' combinations with more successful positions, '+c.less+' with fewer and '+c.same+' unchanged. This comparison includes hypothetical pairings.'
}
function example(l,n){$('attack').value=72;$('level').value=l;$('count').value=n;calc()}
$('reset').onclick=()=>example(3,0);$('later').onclick=()=>example(12,1);
for(const k of ['attack','level','count'])$(k).oninput=calc;
example(3,0);
for(const [id,label] of Object.entries({zero:'Too difficult',edge:'First success',outside:'Just outside',next:'Second roll',half:'Half remaining',even:'Equal level',prior:'Reduced chance',round:'Rounded down',last:'Seven sparks',cap:'At the cap',overflow:'Above cap',wide:'Upper bound'})){
 const a=data.observed[id];
 $('observed').insertAdjacentHTML('beforeend','<tr><td>'+label+'</td><td>'+a.level+'</td><td>'+a.count+'</td><td>'+a.draw+'</td>'+a.learned.map((ok,i)=>'<td><a href="'+(i?'after':'before')+'-'+id+'.txt">'+(ok?'Learned':'Miss')+'</a></td>').join('')+'</tr>')
}
function label(canvas,text,x,y,color='#221d16'){
 const ctx=canvas.getContext('2d');ctx.fillStyle=color;
 const [width,pixels]=data.render.lines[text],bytes=atob(pixels);
 if(x+width>canvas.width||y+16>canvas.height)throw Error(text+' outside panel');
 for(let j=0;j<16;j++)for(let i=0;i<width;i++){
  const p=(i>>4)*32+(j>>3)*16+((i>>3)&1)*8+j%8;
  if(bytes.charCodeAt(p)&(128>>(i%8)))ctx.fillRect(x+i,y+j,1,1)
 }
}
const chooser=$('skill');
let list=[];
function show(){
 const r=list[chooser.selectedIndex];
 $('prev').disabled=chooser.selectedIndex<1;
 $('next').disabled=chooser.selectedIndex>=list.length-1;
 $('art').replaceChildren();$('notes').replaceChildren();$('entry').replaceChildren();
 if(!r){$('entry').textContent='No match. Try a shorter search.';return}
 $('entry').innerHTML='<h3></h3><p></p>';
 $('entry').firstChild.textContent=r.name+'   ·   '+r.cost+'   ·   '+(chooser.selectedIndex+1)+' of '+list.length;
 $('entry').lastChild.textContent=r.group+'   /   '+(r.note||'Keep the current wording. No revision proposed.');
 [r.before,r.after].forEach((lines,i)=>{
  const card=document.createElement('article');
  card.innerHTML='<small>'+(i?r.group==='Keep'?'Retained':'Proposed':'Current')+' · '+Math.ceil(lines.length/2)+' page'+(lines.length>2?'s':'')+'</small>';
  for(let j=0;j<lines.length;j+=2){
   const box=document.createElement('div'),c=document.createElement('canvas');
   c.width=208;c.height=32;box.className='screen';c.setAttribute('aria-label',lines.slice(j,j+2).join(' '));
   label(c,lines[j],0,0);if(lines[j+1])label(c,lines[j+1],0,16);
   box.append(c);card.append(box)
  }
  const note=document.createElement('div');note.className='muted';
  note.textContent='Row widths   '+r.widths[i].join(' · ')+' px   /   208 px';
  card.append(note);$('art').append(card)
 });
 const text=document.createElement('p');text.textContent='Remaster English   ·   '+r.source;
 const flags=document.createElement('p');flags.className='muted';
 flags.textContent='Action '+hex(r.id)+'   ·   Routine '+r.routine+'   ·   Channels '+hex(r.channels)+'   ·   Remote flag '+(r.remote?'on':'off')+'   ·   Group flag '+(r.all_flag?'on':'off');
 $('notes').append(text,flags)
}
function fill(){
 const filter=$('set').value,q=$('search').value.toLowerCase().trim();
 list=data.help.rows.filter(r=>(filter==='all'||(filter==='new'&&r.group!=='Keep')||filter===r.group||filter===r.kind)&&[r.name,r.source,r.id,r.note,...r.after].join(' ').toLowerCase().includes(q));
 chooser.replaceChildren();list.forEach(r=>option(chooser,r.id+' · '+r.name,r.id));show()
}
$('set').onchange=()=>{$('search').value='';fill()};
$('search').oninput=()=>{$('set').value='all';fill()};
chooser.onchange=show;
$('prev').onclick=()=>{chooser.selectedIndex--;show()};
$('next').onclick=()=>{chooser.selectedIndex++;show()};fill();
const {armor,forms}=data.stats,byID=id=>armor.find(a=>a.id===id);
const kits=[[97,177,187,192],[144,169,192],[169]];
['Knight’s armor set','Travel gear','Silk Shirt only'].forEach((n,i)=>option($('gear'),n,i));
armor.forEach(a=>option($('gear'),hex(a.id)+' · '+a.name+' · Wt '+a.weight,a.id));
function equipment(){
 const k=+$('gear').value,c=$('gearArt'),rows=(kits[k]||[k]).map(byID);
 const sum=key=>rows.reduce((t,a)=>t+a[key],0);
 c.getContext('2d').clearRect(0,0,128,32);
 label(c,'Phys DEF',9,0);label(c,'Mag DEF',9,16);
 [sum('defense'),sum('magic')].forEach((v,i)=>label(c,String(Math.min(99,v)),64,i*16));
 const wt=sum('weight');
 label(c,'Wt',85,0,'#663114');label(c,String(wt),85,16,'#663114');
 $('weight').textContent=rows.map(r=>r.name+' ('+r.weight+')').join(', ')+'. Total weight '+wt+' lowers speed by '+Math.floor(wt/2)+' before formation bonuses. Other stat bonuses are separate.'
}
$('gear').onchange=equipment;equipment();
forms.forEach(f=>option($('form'),f.name+' · '+f.steps.length+'P',f.id));
function formation(){
 const f=forms.find(f=>f.id===+$('form').value),s=+$('speed').value,c=$('formArt'),ctx=c.getContext('2d');
 ctx.clearRect(0,0,136,32);label(c,'Slot',3,0);label(c,'Speed',3,16);
 const entries=f.steps.map((n,i)=>{
  const x=39+19*i;
  label(c,String(i+1),x+6,0);
  if(n>0){ctx.fillStyle='#165445';for(const [u,v] of data.render.plus)ctx.fillRect(x+u,18+v,1,1)}
  label(c,String(n),x+(n<0?1:7),16,n<0?'#832e25':n?'#165445':'#221d16');
  return s+n*Math.floor(s/4)
 });
 $('sval').value=s;$('project').textContent='Speed by slot   ·   '+entries.join('   /   ')
}
$('form').value=1;$('form').onchange=formation;$('speed').oninput=formation;formation();
window.addEventListener('hashchange',go);go();
</script>
</html>
"""
