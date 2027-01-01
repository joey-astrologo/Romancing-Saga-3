"""A local review sheet of observed results with links to raw Mesen traces."""
from html import escape

STYLE = """
*{box-sizing:border-box}body{margin:0;background:#10181e;color:#e8eeed;font:16px/1.55 system-ui,sans-serif}
main{max-width:1090px;margin:auto;padding:42px 24px 80px}header{border-top:3px solid #ebb662;padding-top:18px}
small,summary{font:600 13px/1.6 ui-monospace,monospace;color:#efbe78;letter-spacing:.08em}
h1{font:500 clamp(38px,7vw,62px)/1.05 Georgia,serif;margin:14px 0}h2{margin:42px 0 8px;font-size:22px}
p{max-width:78ch;margin:8px 0 18px;color:#bed0d5}a{color:#8de1d0;text-underline-offset:3px}
.pair{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:16px}
figure{margin:0;background:#192730}img{display:block;width:100%;image-rendering:pixelated}
figcaption{padding:14px 16px}b{display:block;color:#f1c581}
details{border-top:1px solid #41525a;padding:12px 0}summary{cursor:pointer}
table{width:100%;border-collapse:collapse;text-align:left;font-size:15px}
td,th{padding:9px 12px 9px 0;border-bottom:1px solid #30434c;vertical-align:top}th{color:#abc3ca}
td:first-child{width:24%}td:last-child{font-variant-numeric:tabular-nums;overflow-wrap:anywhere}
@media(max-width:650px){.pair{grid-template-columns:1fr}main{padding:24px 14px}table{font-size:14px}}
"""


def page(results, reference):
    def shot(name, frame, title, caption):
        return (f'<figure><img src="{name}-{frame}.png" width="256" style="height:auto" '
                f'alt="{title}"><figcaption><b>{title}</b>{caption} '
                f'<a href="{name}.txt">Trace</a></figcaption></figure>')

    def pair(*figures):
        return '<div class="pair">' + "".join(figures) + "</div>"

    def row(name, data):
        values = []
        for key, value in data.items():
            if isinstance(value, list):
                value = (" / " if key == "enemy" else " → ").join(map(str, value))
            elif isinstance(value, bool):
                value = "yes" if value else "no"
            values.append(f"{key.replace('_',' ')} {value}")
        return (f'<tr><td><a href="{name}.txt">{name}</a></td>'
                f'<td>{escape(" · ".join(values))}</td></tr>')

    count = len(reference["managed_candidates"])
    return f"""<!doctype html>
<html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>8I3 · Battle review</title><style>{STYLE}</style>
<main><header><small>8I3 &nbsp; / &nbsp; JAPANESE REV 1 &nbsp; / &nbsp; PRIVATE PLAYTEST</small>
<h1>Wormhole and the waiting turn</h1>
<p>{len(results)} Mesen checks passed. These are original Japanese screens with controlled battle
setups. The diagnostic frames show the existing response under a forced condition.
Your two released patches and your saves are unchanged.</p></header>
<h2>1 &nbsp; Selecting Wormhole</h2>
{pair(shot("bolt",1420,"One point available","The second row is Wormhole. The game accepted the order."),
      shot("empty",1420,"Zero points available","The row is still listed. The same input failed to arm it."))}
<h2>2 &nbsp; The same Shadow Bolt lands either way</h2>
{pair(shot("bolt",1726,"Armed · 930 → 597 HP","The enemy kept all 10,000 HP. One formation point remained before recovery."),
      shot("disabled",1726,"Disarmed control · 930 → 597 HP","The test cleared only the armed bit after the order was accepted."))}
<h2>3 &nbsp; What the dormant counter does</h2>
<p>None of 256 enemy records sets the bit the SFC checks. In these two diagnostic runs the
test supplied that bit for one read. The party took no damage. Only the attacker lost 30 HP.</p>
{pair(shot("first",1845,"Lower enemy casts","Only the lower enemy receives the reply."),
      shot("second",1845,"Upper enemy casts","Only the upper enemy receives the reply."))}
<p>Two replies spent two points in the <a href="twice.txt">three-point test</a>.
The remaster code instead lists two points on selection, tests attack attributes and
expands the reply to targetable enemies. {count} of 256 enemy rows pass the static attribute
and exclusion checks. Actual gameplay also depends on the attack reaching the check.</p>
<h2>4 &nbsp; Three-person Open Delta</h2>
{pair(shot("reverse",1390,"Only Reverse Delta learned","The expected second entry is missing."),
      shot("crescent",1390,"Only Flying Crescent learned","Reverse Delta appears. This comparison tests the unlock list only."))}
<h2>What needs a decision</h2>
<p>For Enhanced, start with the Open Delta unlock and a remaster-style Wormhole trial.
Check point use, multiple enemies and a turn with no qualifying hit before accepting it.
Keep shield and evasion balance separate. No replay of the Maze is needed.</p>
<details><summary>ALL {len(results)} CHECKS AND RAW TRACES</summary>
<p>FP shows start, end and next round. Enemy HP follows slot order. Deferred attacks
show points at first dispatch, second dispatch and end. Slot sets are hexadecimal.
Each trace starts with the event and decimal frame followed by hexadecimal data.</p>
<table><thead><tr><th>Case</th><th>Observed values</th></tr></thead>
<tbody>{"".join(row(k,v) for k,v in results.items())}</tbody></table></details>
<p><a href="report.json">Evidence and reference offsets</a></p>
</main></html>"""
