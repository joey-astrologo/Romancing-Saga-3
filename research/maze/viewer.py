"""Static file viewer template. No network requests or private data in source."""

HTML = r"""<!doctype html>
<html lang="en">
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<meta name="color-scheme" content="dark">
<title>Phantom Dungeon · Field review</title>
<style>
*{box-sizing:border-box}
body{margin:0 auto;padding:26px clamp(14px,3vw,54px);max-width:1650px;background:#141619;
color:#e7e2d9;font:15px/1.45 system-ui,sans-serif}
header,nav,section,footer,.line{display:flex;align-items:center;gap:10px 16px;flex-wrap:wrap}
header,footer,.line{justify-content:space-between}
h1{font:normal clamp(28px,4vw,42px)/1.1 Georgia,serif;letter-spacing:-1px;margin:5px 0 15px}
small,figcaption{font:600 12px/1.6 system-ui,sans-serif;text-transform:uppercase;color:#d2b781;letter-spacing:1.5px}
select,button{background:#25282e;color:inherit;border:1px solid #454951;border-radius:6px;padding:7px 10px;font:inherit;cursor:pointer}
button.active,button:hover{color:#ffe1a8;border-color:#b89a62;background:#3a3025}
nav{border-block:1px solid #363a3e;padding:12px 0}
label{cursor:pointer}input{vertical-align:middle;accent-color:#d2b781}
section{padding:12px 0 6px}main{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:12px}
figure{margin:0}figcaption{margin:8px 0}
.frame{position:relative;overflow:hidden;background:#101010;cursor:crosshair;outline:1px solid #383839}
.frame.staging{background:repeating-linear-gradient(135deg,#20262e 0 5px,#272e38 5px 6px)}
.surface,.surface img{position:absolute}.surface img{top:0;left:0;width:100%;height:100%;image-rendering:pixelated}
#original .still{image-rendering:auto}
.mark{position:absolute;display:grid;place-items:center;pointer-events:none}
:where(.mark,#locations button):before{content:"";display:block;width:100%;height:100%;min-width:7px;min-height:7px;
 box-sizing:border-box;box-shadow:0 0 0 1px #151923;border:2px solid #83cdff;background:#15242e80}
.arrival:before{background:#83cdff;transform:rotate(45deg) scale(.72)}
.script:before{border-radius:50%;background:#653f19;border-color:#ffe3a3}
.warp:before{background:#653f19;border-color:#ffe3a3}
.memory:before{border-radius:50%;background:#422b57;border-color:#fad5ff}
.mark[data-stage]:after{content:attr(data-stage);position:absolute;left:calc(100% + 6px);
 white-space:nowrap;background:#141619de;color:#ffe3a3;padding:1px 5px;border-radius:3px;font-size:12px}
.mark[data-stage]:before{box-shadow:0 0 0 2px #171b21,0 0 0 4px #ffe3a347}
.record:before,.slot:before{border:2px dashed #ff9beb}
.mark.record,.mark.slot{z-index:1}
.mark{z-index:2}
.slot:before{transform:rotate(45deg) scale(.85)}
#travel{color:#83cdff;font-weight:600}
#route{color:#d2dce8;font-size:14px}
#locations{display:flex;align-items:center;flex-wrap:wrap;gap:6px}
#locations button{display:flex;gap:8px;align-items:center;font-size:14px;padding:5px 9px}
#locations button:before{width:10px;height:10px}
a{color:#d6bc91}p,footer{color:#b6b8bd}p{margin:8px 0}footer{font-size:13px;padding-top:10px}
#summary{font-variant-numeric:tabular-nums}#caution{color:#e6bb77}
@media(max-width:700px){main{grid-template-columns:1fr}body{padding:14px}}
</style>
<header><div><small>Enhanced 2.0 &nbsp; / &nbsp; Offline art study</small>
<h1>Phantom Dungeon</h1></div><select id="room" aria-label="All rooms"></select></header>
<nav id="picks"></nav>
<section>
<select id="camera" aria-label="Camera"><option value="crop">256 × 224 viewport</option><option value="all">Entire room</option></select>
<select id="variant" aria-label="Conversion"><option value="sfc">Five pages per room</option>
<option value="shared">Four shared pages + one local</option>
<option value="unlimited">Palette only · no tile limit</option>
<option value="revised">Revised memory · 8G1b2</option></select>
<label id="comparison"><input type="checkbox" id="before" checked> Compare with first pass</label>
<label><input type="checkbox" id="scale" checked> Scale figure</label>
<label id="sorting"><input type="checkbox" id="depth" checked> Apply depth</label>
<button id="reset">Recenter</button>
</section>
<section id="layers">
<label id="travel"><input type="checkbox" value="exits"> Exits &amp; arrivals</label>
<label style="color:#ff9beb" id="rawOption"><input type="checkbox" value="raw"> Other records</label>
<label style="color:#83debc"><input type="checkbox" value="collision"> Terrain</label>
<label style="color:#ffc551"><input type="checkbox" value="triggers"> Events</label>
<label style="color:#fad5ff"><input type="checkbox" value="actors"> Actors</label>
<label style="color:#65daff"><input type="checkbox" value="mask"> Foreground</label>
<label style="color:#ffad75"><input type="checkbox" value="loss"> Tile substitutions</label>
</section>
<p id="route" aria-live="polite"></p>
<div id="locations"></div>
<main>
<figure><figcaption id="left">Remaster · staged still</figcaption><div class="frame" id="original"></div></figure>
<figure><figcaption id="caption">SFC · decoded 4bpp</figcaption><div class="frame" id="native"></div></figure>
</main>
<p id="position"></p>
<div class="line"><b id="summary"></b><span id="files"></span></div>
<p id="note"></p><p id="caution"></p>
<footer>Click either image to center a viewport. Hover for cell coordinates and marker details.
Terrain is a static estimate. Green shows regions reached from recorded coordinates, slate other candidates, red walls.</footer>
<footer>Offline stills with illustrative doors and torch frames. Revised memories test one static foreground order.
Movement, actor sorting and lighting remain untested in game. The figure marks scale, not a spawn.</footer>
<script>
"use strict"
const rooms=/*ROOMS*/
const el=id=>document.getElementById(id)
const names={d40in1:"Hub",d40in2:"First floor",d40in6:"Fifth floor",d40in12:"Eleventh floor",
 d40ev5:"Woodland",d40ev2:"Dining room",d40ev1:"Courtyard",d40ev3:"Temple",d40ev4:"Bridge"}
const keys=Object.keys(rooms)
for(const id of keys)el("room").add(new Option(id+"  ·  "+(names[id]|| (id.includes("ev")?"Memory "+id.slice(5):id==="d40in22"?"Summit":"Floor "+(+id.slice(5)-1))),id))
for(const [id,name] of Object.entries(names)){
 const b=document.createElement("button")
 b.textContent=name
 b.dataset.key=id
 b.onclick=()=>{el("room").value=id;select()}
 el("picks").append(b)
}
let crop
const toggles=[...document.querySelectorAll("#layers input")]
const enabled=key=>toggles.some(t=>t.value===key&&t.checked&&!t.disabled)
const raw=p=>p.kind==="slot"||p.kind==="record"
const labels={arrival:"Arrival",exit:"Exit",script:"Scripted arrival",slot:"Unbound arrival",record:"Scene jump record"}
const caption=p=>(p.label||labels[p.kind])+" ("+p.xy.join(", ")+")"
const describe=p=>caption(p)+(!p.visible?" · outside artwork":!p.candidate?" · outside estimated ground":"")
// In the diagram only, leave room for the actual coordinates beyond the image.
// Marker positions, artwork and mouse coordinates share the same origin.
function diagram(r,points,w,h){
 let x=0,y=0,right=w,bottom=h
 for(const p of points)if(!p.visible){
  const [a,b]=p.xy.map((v,i)=>(v+r.offset[i])*8)
  x=Math.min(x,a-16);y=Math.min(y,b-16)
  right=Math.max(right,a+24);bottom=Math.max(bottom,b+24)
 }
 return [x,y,right-x,bottom-y]
}
function center(r,a,b){
 const [w,h]=r.canvas.map(v=>v*4/9)
 if(a<0||b<0||a>=w||b>=h){
  el("camera").value="all"
  draw()
  return
 }
 crop=[Math.min(w-256,Math.max(0,Math.round(a)-128)),Math.min(h-224,Math.max(0,Math.round(b)-112)),256,224]
 el("camera").value="crop"
 draw()
}
function locate(id,xy){
 if(el("room").value!==id){
  el("room").value=id
  configure()
 }
 const r=rooms[id]
 center(r,...xy.map((v,i)=>(v+r.offset[i])*8+4))
}
function routes(id,points){
 const r=rooms[id],details=[],list=el("locations")
 list.replaceChildren()
 const button=(kind,label,note,dest,xy)=>{
  const b=document.createElement("button")
  b.className=kind
  b.textContent=label
  b.title=note
  b.onclick=()=>locate(dest,xy)
  list.append(b)
 }
 if(r.back&&(enabled("exits")||enabled("collision"))){
  if(id==="d40ev4")details.push("A choice in Temple leads here. The actors enter from below the bridge. The script handles the return to Floor 15.")
  else if(id==="d40ev3")details.push("This scene can continue to Bridge or return directly to Floor 15.")
  else details.push("Scripted scene. The story returns the party to the dungeon automatically.")
 }
 if(points.some(p=>!p.visible))details.push(el("camera").value==="all"?
  "The striped margin shows offstage coordinates.":"Choose Entire room to see offstage coordinates.")
 if(points.some(p=>p.kind==="warp"))details.push("Gold squares mark travel events. Available destinations depend on story progress.")
 if(enabled("raw"))details.push("Dashed marks are unconfirmed records.")
 for(const p of points){
  const note=p.notes.join(", ")
  button(p.kind,caption(p)+(p.visible?"":" · offstage"),describe(p)+" · "+note,id,p.xy)
 }
 if(enabled("exits")&&r.back){
  const {room,xy,lines}=r.back
  if(id==="d40ev3"||id==="d40ev4"){
   const other=id==="d40ev3"?"d40ev4":"d40ev3"
   const entry=rooms[other].points.find(p=>p.kind==="script")
   button("script","Show "+names[other],describe(entry),other,entry.xy)
  }
  button("script","Show return on Floor "+(+room.slice(5)-1)+" ("+xy.join(", ")+")",
         room+" · "+lines.map(i=>"L"+i).join(", "),room,xy)
 }
 el("route").textContent=details.join("   ·   ")
 el("route").hidden=!details.length
}
function configure(){
 const r=rooms[el("room").value]
 el("variant").options[1].disabled=!r.shared
 el("variant").options[3].disabled=!r.revised
 if(r.revised)el("variant").value="revised"
 else if(el("variant").value==="revised")el("variant").value="sfc"
 if(!r.shared && el("variant").value==="shared")el("variant").value="sfc"
 el("scale").disabled=!r.view
 crop=null
}
function select(){
 configure()
 if(enabled("exits")||enabled("raw"))el("camera").value="all"
 draw()
}
function draw(){
 const id=el("room").value,r=rooms[id],v=el("variant").value,whole=el("camera").value==="all"
 const w=r.canvas[0]*4/9,h=r.canvas[1]*4/9
 const home=r.view?r.view.box:[w/2-128,h/2-112,256,224]
 const percent=(a,b)=>100*a/b+"%"
 const buttons=el("picks").children
 for(const b of buttons)b.classList.toggle("active",b.dataset.key===id)
 const revised=v==="revised",before=revised&&el("before").checked
 el("comparison").hidden=!revised
 el("position").textContent=""
 el("rawOption").hidden=!r.points.some(raw)
 el("sorting").hidden=!revised||id==="d40ev4"
 el("depth").disabled=!el("scale").checked
 for(const t of toggles){
  if(t.value==="loss")t.disabled=v==="unlimited"||revised
  if(t.value==="mask")t.disabled=!revised||id==="d40ev4"
  if(t.value==="raw")t.disabled=el("rawOption").hidden
 }
 const points=r.points.filter(p=>enabled(raw(p)?"raw":"exits"))
 const [x,y,cw,ch]=whole?diagram(r,points,w,h):crop||home
 routes(id,points)
 for(const panel of ["original","native"]){
  const frame=el(panel), surface=document.createElement("div")
  frame.style.aspectRatio=cw+"/"+ch
  frame.classList.toggle("staging",whole&&(cw>w||ch>h))
  surface.className="surface"
  Object.assign(surface.style,{width:percent(w,cw),height:percent(h,ch),left:percent(-x,cw),top:percent(-y,ch)})
  function add(file){
   const image=new Image()
   image.alt=""
   image.src=file+".png"
   surface.append(image)
   return image
  }
  const left=panel==="original",folder=id+"/revised/"
  if(left)add(id+(before?"/sfc":"/scene")).className=before?"":"still"
  else add(revised?folder+"scene":id+"/"+v)
  if(el("scale").checked && r.view){
   const marker=revised&&el("depth").checked&&!(left&&before)?folder+(left?"source-figure":"figure"):"scale"
   Object.assign(add(marker).style,{left:percent(r.view.sprite[0],w),top:percent(r.view.sprite[1],h),
   width:percent(24,w),height:percent(32,h)})
  }
  for(const t of toggles)if(t.checked&&!t.disabled){
   if(t.value==="exits"||t.value==="raw")continue
   if(t.value==="mask"){
    if(!left||!before)add(folder+(left?"source-mask":"mask"))
    continue
   }
   if(t.value==="loss"&&panel==="original")continue
   add(id+"/"+(t.value==="loss"&&v==="shared"?"shared-loss":t.value))
  }
  for(const p of points)if(p.visible||whole){
   const mark=document.createElement("span")
   mark.className="mark "+p.kind
   if(!p.visible&&p.kind==="script")mark.dataset.stage="Offstage"
   Object.assign(mark.style,{left:percent((p.xy[0]+r.offset[0])*8,w),top:percent((p.xy[1]+r.offset[1])*8,h),
    width:percent(8,w),height:percent(8,h)})
   surface.append(mark)
  }
  frame.replaceChildren(surface)
  function point(e){
   const a=frame.getBoundingClientRect()
   return [x+(e.clientX-a.left)*cw/a.width,y+(e.clientY-a.top)*ch/a.height]
  }
  frame.onmousemove=e=>{
   const [a,b]=point(e)
   const u=Math.floor(a/8)-r.offset[0],z=Math.floor(b/8)-r.offset[1]
   const hits=points.filter(p=>p.xy[0]===u&&p.xy[1]===z)
   el("position").textContent=hits.length?hits.map(p=>describe(p)+" · "+p.notes.join(", ")).join(" / "):
    "Cell ("+u+", "+z+")"+(u<0||z<0||u>=r.grid[0]||z>=r.grid[1]?" · margin":"")
  }
  frame.onclick=e=>center(r,...point(e))
 }
 const variant=v==="shared"?r.shared:v==="unlimited"?[r.exact,0]:[r.tiles,r.loss]
 const stats=revised?r.revised.tiles+" tiles   ·   "+r.revised.planes+" plane"+(r.revised.planes===1?"":"s")+
  (el("scale").checked&&el("depth").checked?"   ·   "+r.revised.hidden+" figure pixels hidden":""):variant[0]+" tiles   ·   "+variant[1]+" changed cells"
 el("summary").textContent=id+"   ·   "+r.grid.join(" × ")+" grid   ·   "+stats+"   ·   "+r.actors+" actors   ·   "+r.events+" numbered events"
 el("left").textContent=before?"SFC · first pass · flat":"Remaster · staged still"
 el("caption").textContent=revised?"SFC · revised memory":v==="unlimited"?"RGB555 · before reduction":v==="shared"?"SFC · shared pages":"SFC · room pages"
 el("files").replaceChildren()
 const links=[["room.json","Room data"],["original.png","Raw art"]]
 if(revised){
  links.push(["revised/scene.png","Result"],["revised/"+(before?"before-after":"viewport")+".png","Native pair"],
             ["revised/comparison.png","Whole room pair"],["revised/editable.json","Edit source"])
  if(id==="d40ev2")links.push(["revised/chairs.png","Chairs ×4"])
 }else{
  links.push([v+".png","Result"])
  if(r.view&&!r.revised&&v==="sfc")links.push(["viewport.png","Native pair"])
 }
 for(const [file,label] of links){
  const a=document.createElement("a")
  a.href=id+"/"+file
  a.textContent=label
  el("files").append("  ",a)
 }
 el("note").textContent=r.layers.join("  →  ")
 el("caution").textContent=r.missing?"The final "+r.missing+" mask bytes are absent. Every referenced chip is complete.":id.includes("ev")?"Memory staging can put actors and events outside the visible room.":""
 if(revised)el("caution").textContent=id==="d40ev4"?"Base layer only. No foreground mask in this room.":
  id==="d40ev5"?"Tree cutouts cast shadows on field 592 grass and paths. Fine foreground edges use an offline stencil.":
  id==="d40ev2"?"Chair backs use a second plane with transparent gaps.":
  "Fine edges use an offline stencil. The game would need a separate way to draw those edges."
}
el("room").onchange=select
el("reset").onclick=()=>{crop=null;draw()}
for(const control of [...toggles,el("scale"),el("camera"),el("variant"),el("before"),el("depth")]){
 control.onchange=()=>{
  if(control.checked&&(control.value==="exits"||control.value==="raw"))el("camera").value="all"
  draw()
 }
}
el("room").value="d40ev5"
select()
</script>
</html>
"""
