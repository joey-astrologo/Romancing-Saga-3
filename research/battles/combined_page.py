"""Local review notes and captures for a single three-slot Mesen session."""
from html import escape
from pathlib import Path

from .guide import CARDS
from .page import STYLE


def render(report):
    def figures(name,frames):
        html = []
        for frame,title in frames:
            url = f"{name}-{frame}.png"
            html.append(f'<figure><a href="{url}"><img src="{url}" alt="{title}"></a>'
                        f'<figcaption>{title}</figcaption></figure>')
        return '<div class="shots">'+"".join(html)+'</div>'

    def check(key,title,text):
        return (f'<label><input id="{key}" type="checkbox"><span><strong>{title}</strong>'
                f'<span>{text}</span></span></label>')

    def gallery(title,*groups):
        return f'<details><summary>{title}</summary>{"".join(groups)}</details>'

    tests = []
    for i,(key,(title,cmd,action,question,labels)) in enumerate(CARDS.items(),1):
        frames = report["rounds"][key]["photos"]
        tests.append(check(key,f"0:0{i} &nbsp;·&nbsp; {cmd} &nbsp;·&nbsp; {title}",
                           f"{action} {question}")+gallery("Round captures",figures(key,zip(frames,labels))))
    launcher = Path(report["launcher"])
    controls = ("Your SNES controller settings were copied into this private session."
                if report["ports"] else "No saved SNES controller settings were found. Mesen defaults apply.")
    return f"""<!doctype html>
<html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Julian · Enhanced 2.0 playtest</title><style>{STYLE}
main{{max-width:960px}}header p{{font-size:18px}}h1{{font-size:clamp(35px,6vw,58px)}}
h2{{font:400 31px Georgia,serif;color:#ffdb9c}}strong{{color:#fff}}
label{{display:flex;gap:14px;padding:18px 0 12px;cursor:pointer;border-top:1px solid #37464f}}
label span span{{display:block;color:#c3d2d6;margin-top:6px;max-width:77ch}}
input{{width:20px;height:20px;accent-color:#8de1d0;flex:none}}
input:checked+span strong{{color:#8de1d0}}label:has(input:checked){{background:#13262b}}
.shots{{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,275px),1fr));gap:12px;margin:15px 0}}
figcaption{{font-size:14px;padding:9px 13px;color:#eac98f}}details{{border:0;padding:0 0 15px 38px}}
summary{{letter-spacing:0;color:#8de1d0}}.intro{{display:grid;grid-template-columns:3fr 2fr;gap:24px;align-items:center}}
.intro img{{border-radius:4px}}.launch{{padding:11px 16px;background:#8de1d0;color:#09252b;border-radius:5px;
display:inline-block;font-weight:650;text-decoration:none}}button{{font:inherit;background:transparent;color:#8de1d0;border:0;cursor:pointer;text-decoration:underline;text-underline-offset:4px}}code{{display:block;font-size:13px;
overflow-wrap:anywhere;user-select:all;padding:10px 0}}nav{{display:flex;gap:22px;flex-wrap:wrap;align-items:center;
padding:12px 0;margin:18px 0 0;border-block:1px solid #41525a}}output{{color:#f6cf91;margin-left:auto}}
kbd{{font:600 14px system-ui;padding:1px 6px;border-radius:4px;background:#2a3c49;color:white}}
footer{{margin-top:28px;padding-top:15px;border-top:1px solid #41525a}}:focus-visible{{outline:3px solid #f9c57d}}
@media(max-width:650px){{.intro{{grid-template-columns:1fr}}.intro figure{{max-width:390px}}nav{{gap:12px}}
details{{padding-left:0}}output{{width:100%}}}}
</style><main><header><small>ENHANCED 2.0 &nbsp; / &nbsp; PRIVATE PLAYTEST &nbsp; / &nbsp; 8I3b · 8I3c · 8I5</small>
<h1>Equipment and formation skills</h1>
<div class="intro"><div><p>Open <strong>Play.command</strong>. Choose <strong>Continue → 0:01</strong>.
Julian starts beside Charl. Stay in this room. No conversation or dungeon travel is needed.</p>
<a class="launch" href="{escape(launcher.parent.as_uri())}/">Open launcher folder</a> <button id="copy">Copy folder path</button>
<code id="folder">{escape(str(launcher.parent))}</code>
<small>Finder · ⇧⌘G · Paste the folder path</small><p>{controls} The three practice slots are disposable. No saving required.</p></div>
<figure><img src="start-380.png" alt="Julian’s three slots on the Load screen">
<figcaption>0:01 · Spells &nbsp; / &nbsp; 0:02 · Physical &nbsp; / &nbsp; 0:03 · Delta</figcaption></figure></div>
<nav><a href="#menus">Menus</a><a href="#rounds">Practice rounds</a><a href="#verified">Verified</a>
<output id="progress" aria-live="polite"></output></nav></header>
<section id="menus"><h2>First, open the menu</h2>
<p>Press <kbd>Select</kbd>. You only need to check these menus once. Use <kbd>B</kbd> to back out of a screen.</p>
{check("equipment","Equipment → Julian","Look for Wt 10 beside the defenses. Select Knight’s Armor. While browsing, the red and blue defense changes take its place. Cancel to see 10 again. Equip Leather Armor for 6. Try R for Ellen’s 7 and L to return.")}
{gallery("Armor and comparisons",figures("armor",[(1300,"Knight’s Armor · 10"),(1580,"Leather Armor preview"),(1670,"Second page"),(2070,"Leather Armor · 6"),(2240,"Ellen · 7")]),figures("remove",[(2890,"All four armor slots empty · 0")]))}
{check("skills","Skills → Julian → Forget","From Sword, press Up and A to browse the equipped skills. Highlight Flash Arrow and Headsplitter. Let the second page appear. Press B to leave without forgetting anything.")}
{gallery("Technique help",figures("arts",[(1520,"Flash Arrow · group and blindness"),(1600,"Headsplitter · strength"),(1710,"Headsplitter · skeletons")]))}
{check("spells-menu","Spells → Julian, then Ellen","Read Water of Life, Lunar Light and Glamor Glow. Press R in the spell list for Ellen’s Earth Heal. Watch for clipping or a leftover page after switching.")}
{gallery("Spell help",figures("magic",[(1350,"Water of Life · levels 15 and 30"),(1480,"Lunar Light · level 20"),(1640,"Glamor Glow · charm"),(1810,"Earth Heal · levels 15 and 30")]))}
</section><section id="rounds"><h2>Three rounds, one per slot</h2>
<p>Close the menus. Press <kbd>R</kbd> in the starting room. In <strong>Formation Skill</strong>, press
<kbd>Down</kbd> once and confirm with <kbd>A</kbd>. Confirm a target if prompted.
At the HP summary, press <kbd>A</kbd> and check the next menu. Stop there.</p>
<p>Reset the game in Mesen and choose <strong>Continue</strong> with the next time below.
Press <kbd>R</kbd> in the room again. The practice enemies have extra HP to last a full round.</p>
{''.join(tests)}</section>
<footer id="verified"><small>AUTOMATED CHECKS</small>
<p>No need to grind for an evasion. The build uses the remaster’s learning roll with the original SFC eligibility rules.
The evasion and ordinary technique checks covered {2*len(report["learning"])} Mesen starts.
All {report["help_entries"]} help entries were read back. Six effects changed. Formation speed stays out.</p>
<p><a href="report.json">Verification report</a> · <a href="start-880.png">Starting position</a></p></footer>
</main><script>
const copyButton=document.getElementById('copy');
copyButton.onclick=async()=>{{
 const folder=document.getElementById('folder');
 try {{
   await navigator.clipboard.writeText(folder.textContent);
   copyButton.textContent='Copied';
 }} catch(e) {{
   const range=document.createRange();
   range.selectNodeContents(folder);
   window.getSelection().removeAllRanges();
   window.getSelection().addRange(range);
   copyButton.textContent='Press ⌘C to copy';
 }}
}};
const boxes=Array.from(document.querySelectorAll('input[type=checkbox]'));
const prefix='rs3-combined-'+{repr(report["practice"][:12])}+'-';
function update() {{
 document.getElementById('progress').textContent=boxes.filter(b=>b.checked).length+' of '+boxes.length+' checked';
}}
for(const box of boxes) {{
 try {{box.checked=localStorage.getItem(prefix+box.id)==='yes'}} catch(e) {{}}
 box.addEventListener('change',()=>{{
   try {{localStorage.setItem(prefix+box.id,box.checked?'yes':'no')}} catch(e) {{}}
   update();
 }});
}}
update();
</script></html>"""
