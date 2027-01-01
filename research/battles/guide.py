"""Self-contained local review sheet. Only relative paths to the run's evidence."""
from html import escape
from pathlib import Path

from .page import STYLE
from .trials import PHOTOS

CARDS = {
    "spells": (
        "Two spells", "Wormhole",
        "Let both enemies cast Shadow Bolt. Each cast should leave the target unharmed and trigger one reply. "
        "The caster comes first, followed by the other enemy. A hit can do zero damage. "
        "Only the two party members outside the formation spell should act afterward.",
        "Is it clear which enemy triggered each reply? Watch for stray sprites or a long pause.",
        ("Wormhole selected","First reply","Second reply","Next round")),
    "physical": (
        "No spell", "Wormhole",
        "The same two enemies use physical attacks. They can miss. There should be no Wormhole reply. "
        "The two other allies act first, then the three casters take their ordinary turns. "
        "The formation still pays for the order.",
        "Does it feel natural for the casters to act at the end of the round?",
        ("Wormhole selected","Caster taking a turn","Next round")),
    "delta": (
        "Three-person Open Delta", "Reverse Delta",
        "Only Reverse Delta is learned. Select it under Open Delta and confirm an enemy. "
        "The three active characters should perform the combination together.",
        "Check that the command is easy to select and the attack looks right.",
        ("Reverse Delta selected","Combination","Next round")),
}


def render(report):
    path = Path(report["folder"])
    cards = []
    for i,(key,(title,command,action,question,labels)) in enumerate(CARDS.items(),1):
        gallery = "".join(f'<figure><a href="{key}-{n}.png"><img src="{key}-{n}.png" '
                          f'alt="{command} · {text}" width="256" height="239"></a>'
                          f'<figcaption>{text}</figcaption></figure>'
                          for n,text in zip(PHOTOS[key],labels))
        cards.append(f'''<section id="{key}"><small>0{i} &nbsp; / &nbsp; {report["launchers"][key]}</small>
<h2>{title}</h2><p>Choose <strong>{command}</strong>. {action}</p>
<div class="watch">{question}</div>
<div class="gallery" style="--count:{len(labels)}">{gallery}</div>
</section>''')
    links = " ".join(f'<a href="{name}.txt">{name}</a>' for name in report["observed"])
    controls = ("Each session has a separate copy of your SNES controller mappings."
                if report["ports"] else "No saved SNES mappings were found. These sessions use Mesen defaults.")
    return f'''<!doctype html><html lang="en"><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Formation skills · 8I3b</title><style>{STYLE}
header p{{font-size:18px}}h2{{margin:5px 0 12px}}strong{{color:#fff}}
section{{padding:30px 0;margin-top:12px;border-top:1px solid #41525a}}
.watch{{padding:2px 14px;border-left:3px solid #efbe78;color:#ffdfab;margin:15px 0 22px}}
.gallery{{display:grid;grid-template-columns:repeat(var(--count),1fr);gap:12px}}
.gallery img{{height:auto;aspect-ratio:256/239}}figure{{min-width:0}}figcaption{{font-size:14px}}
nav,.links{{display:flex;flex-wrap:wrap;gap:8px 18px;margin:15px 0}}
code{{display:block;overflow-wrap:anywhere;background:#192730;padding:12px;user-select:all}}
li{{padding:3px 0}}a:focus-visible{{outline:3px solid #efbe78}}
@media(max-width:800px){{.gallery{{grid-template-columns:repeat(2,1fr)}}}}
@media(max-width:430px){{.gallery{{grid-template-columns:1fr}}}}
</style><main><header><small>ENHANCED 2.0 &nbsp; / &nbsp; PRIVATE PLAYTEST &nbsp; / &nbsp; 8I3b</small>
<h1>Formation skills</h1>
<p>Three short battles. One round each. Tell me which number you tried and anything that looked or felt off.</p>
<nav><a href="#spells">01 · Two spells</a><a href="#physical">02 · No spell</a>
<a href="#delta">03 · Open Delta</a></nav></header>
<h2>Start here</h2>
<p>Open the <a href="{escape(path.as_uri())}/">launcher folder</a>. In Finder you can also press ⇧⌘G and paste this path.</p>
<code>{escape(str(path))}</code>
<ol><li>Double-click a numbered .command file, then choose <strong>Continue → slot 1</strong>.
You’ll briefly see Muse’s room before battle starts automatically.</li>
<li>Press <strong>Down</strong> once in Formation Skill and confirm with <strong>A</strong>.
Confirm a target if prompted.</li>
<li>At the HP summary, press <strong>A</strong> once. Check the next menu, then close Mesen. No need to save or finish the fight.</li></ol>
<p>The shared cost display says WP. Wormhole uses 2 formation points once. The party recovers 1 point at the round break.
{controls} The practice enemies have 10,000 HP so everyone gets a turn. Keep these isolated practice sessions separate from ordinary saves.</p>
{''.join(cards)}
<details><summary>{len(report["observed"])} verified runs · Evidence</summary>
<p>All 256 enemy rows and 25 combinations of learned and queried variants passed the diagnostic checks.
The three playable images were tested with controller input only. Other tests use controlled conditions.
One reply per incoming cast is a prototype choice. The group tests covered five allies per spell.</p>
<div class="links">{links}</div>
<a href="report.json">Full report</a> · <a href="../battle-review/index.html">Original investigation</a></details>
</main></html>'''
