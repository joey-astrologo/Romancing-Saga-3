"""Private, opt-in Phantom Maze chapter and Mesen review. No patch exporter."""
import argparse
from html import escape
import json
import os

from PIL import Image

from research import OUT,require
from . import allrooms,dialogue,episode,field,footprint,gallery,ground,playtest,starts,trials,walktest
from .field import probe

DEST = OUT/"maze-episode"
HELP = {
    "anna":"Press A. Ask Anna about the dream serum. Answer Yes and finish the conversation.",
    "map":"Walk south to the world map. From Fort Edessa move up, then slightly right. Choose Phantom Maze.",
    "sphinx":"Press A to challenge the guardian or turn back. After victory, walk north.",
    "floor1":"Step north from the hub for the first visit and opening dialogue.",
    "encounter":"Step north into Floor 1 and let the first symbol approach.",
    "khalid-member":"Press A to see the memory with Khalid in the party.",
    "khalid-lead":"Press A as Khalid.",
    "khalid-away":"Press A with Khalid absent.",
    "nymph-retry":"Press A after previously refusing. Protect the princess to fight.",
    "full-bag":"Win with a full bag. Check storage for the necklace.",
    "full-storage":"Win with both full. Free a bag slot and speak again to claim the necklace.",
    "relay":"Step north. Activate the first checkpoint and return to the hub or stay.",
    "resume":"Step north. Choose Point 1, start from the beginning or cancel.",
    "anna-before":"Talk to Anna just before the Muse threshold. The extra topic should be missing.",
    "loss":"Challenge the Sphinx with the original low-level opening party."
}


def budget(ext):
    space = footprint.describe(ext)
    text = dialogue.measure()
    remaining = sum(text['all'][k]-text['episode'][k] for k in ('shared','directory'))
    # Only a sizing exercise. Reserve one row per other symbol script, even
    # when they might share formations. Count a guard pair per future reading.
    costs = dict(dialogue=remaining,symbols=(74-18)*32,bosses=4*(32+25),
                 guards=(text['all']['unique']-text['episode']['unique'])*4)
    left = space['available']-sum(costs.values())
    require(space['available']>=95000 and space['largest']>=12000 and left>0,
            "Recheck remaining script budget")
    return dict(space=space,encoding=text,projection=costs,remaining_before_logic=left)


def maps(grounds,rooms,story):
    from . import map_view
    return map_view.maps(grounds,rooms,story,DEST)


def check_sessions(folder,report):
    tested = {row["seed"] for row in report.get("trials",{}).values()}
    seeds = {}
    seen = set()
    for i,key in enumerate(HELP):
        launcher = folder/f"{i:02}-{key}.command"
        path = launcher.resolve().parent
        info = json.loads((path/"session.json").read_text())
        battery = path/info["live"]
        frozen = path/"seed.srm"
        require(path.parent==folder and info["scenario"]==key and
                (path/info["cartridge"]).samefile(folder/"shared.sfc") and
                info["rom"]==report["rom"] and (path/"profile").resolve() in battery.resolve().parents and
                str(path/"profile") in launcher.read_text(),"Wrong launcher "+key)
        for file in (battery,frozen):
            require(file.stat().st_ino not in seen and probe.sha(file.read_bytes())==info["seed"],
                    "Shared or mismatched save "+key)
            seen.add(file.stat().st_ino)
        require(not report["full"] or info["seed"] in tested,"Starter missing from replays "+key)
        seeds[key] = info["seed"]
    return seeds


def guide(folder,g,r,story,report):
    require(tuple(HELP)==tuple(starts.cases(story.vm)),"Missing launcher instructions")
    content = [gallery.HEAD.replace("Mesen field review","First chapter")+"""
<style>
summary{cursor:pointer;color:#ebc577;padding:.65rem 0}svg{display:block;max-height:80vh;
width:100%;image-rendering:pixelated;background:#10111a}details{border-top:1px solid #383944}
code{overflow-wrap:anywhere;color:#f0dfbb}td{padding:6px 12px 6px 0;vertical-align:top}
td:first-child{white-space:nowrap}svg:hover g{opacity:.85}#clean:checked~details g{display:none}
</style><strong>PHASE 8G2 &nbsp; / &nbsp; PRIVATE PLAYTEST</strong>
<h1>Phantom Maze · The first five floors</h1>
<nav><a href="#starts">Quick starts</a><a href="#maps">Floor maps</a>
<a href="#captures">Mesen review</a><a href="report.json">Test report</a></nav>
<p>Follow Anna’s clue in Lance, defeat the Sphinx and look for the figure on Floor 5.
The first checkpoint is the end of this chapter.</p>
<h2 id="starts">Quick starts</h2>
<p>In Finder open the folder below and double-click a numbered launcher. Choose
<strong>Continue → slot 1</strong>. Each launcher keeps its own progress.
Keep these saves with their test build. Most parties have boosted stats.</p>""",
        f'<code>{escape(str(folder))}</code><table>']
    help_rows = HELP.copy()
    if report.get("routes"):
        help_rows.update(map="Walk north to the Sphinx and press A. You can also go south to the world map and re-enter.",
                         encounter="Step north into Floor 1. Walk five more steps north and wait for a passing enemy.")
        content.insert(1, """<h2>Fixed patrols · Chapter 1</h2>
<p>Start with 01. On Floor 5, head south from the seal to the figure, choose to protect the
princess, then return north with the necklace. Point 1 is the stopping point. Save in slot 2
to keep the start in slot 1.</p><p><a href="battles.html">Compare all 20 battles</a> ·
<a href="#maps">See the 36 patrols</a>. Red lines show their paths.</p>""")
    for i,(key,help_text) in enumerate(help_rows.items()):
        file = folder/f"{i:02}-{key}.command"
        require(file.is_file(),"Missing launcher")
        content.append(f'<tr><td><strong>{i:02} &nbsp; {key}</strong></td><td>{escape(help_text)}</td></tr>')
    content.append("""</table><section id="maps"><h2>Floor maps</h2>
<p>Green marks the arrival, blue a passage, violet a story encounter, gold a fragment and
red a moving enemy’s starting point. Hover over a marker for details.</p>
<input type="checkbox" id="clean"> <label for="clean">Hide markers</label>""")
    content.extend(maps(g,r,story))
    content.append('</section><h2 id="captures">Mesen review</h2>')
    if report.get("caption"):
        banner = report["caption"]
        frame = min(banner["samples"],key=lambda n:abs(n-banner["frames"][0]-25))
        link = f"tests/caption-revised/{frame}.png"
        require((DEST/link).is_file(),"Missing Sphinx capture")
        content.append(f'<h2>Guardian action</h2><div class="cards"><figure><img src="{link}" '
                       f'alt="{escape(banner["title"])}"><figcaption>{escape(banner["title"])} '
                       f'· Frame {frame}</figcaption></figure></div>')
    if not report.get("images"):
        content.append("<p>Run <code>make phase8g2-full</code> for recorded scenes and checks.</p>")
    for tag,title in (("anna","Anna in Lance"),("map","World map"),("refusal","Turn back"),
                      ("sphinx","Sphinx"),("contact","Floor 1"),("memory","Khalid’s memory"),
                      ("nymph","Pale Nymph"),("relay","First checkpoint"),("resume","Resume")):
        if tag not in report.get("images",{}):
            continue
        content.append(f'<section><h2>{title}</h2><div class="cards">')
        # Retain all measurements in the report. Skip fades and duplicate
        # frames in the contact sheet, especially during long battles.
        shown = set()
        for t in report['images'][tag]['frames']:
            png = probe.TEST/("episode-"+tag)/f"{t}.png"
            require(png.is_file(),"Missing screenshot")
            with Image.open(png) as frame:
                if frame.convert("L").getextrema()[1]<180:
                    continue
            digest = probe.sha(png.read_bytes())
            if digest in shown:
                continue
            shown.add(digest)
            link = escape(os.path.relpath(png,DEST))
            content.append(f'<figure><a href="{link}"><img loading="lazy" src="{link}" '
                           f'alt="{title} at frame {t}"></a><figcaption>{title} · {t}</figcaption></figure>')
        content.append("</div></section>")
    (DEST/"index.html").write_text("\n".join(content)+"</body></html>\n")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--full",action="store_true")
    args = parser.parse_args()
    os.umask(0o077)
    chapter = episode.Episode()
    g,r,_,ext = allrooms.build(compact=True,story=chapter)
    seed = field.julian()
    report = dict(rom=probe.sha(ext.raw),base=probe.sha(ext.stock),budget=budget(ext),
                  labels=chapter.vm.labels,groups=ext.encounters,full=args.full)
    print("Linked",report["rom"],"usable",report["budget"]["space"]["available"])
    if args.full:
        report["aliases"] = footprint.references(ext,seed)
        report["controls"] = walktest.controls(ext.raw,seed)
        report.update(trials.Trial(ext,seed,chapter.vm).run(g,r))
        source = starts.seed(seed,starts.cases(chapter.vm)["map"])
        playtest.confirm_disk(ext.raw,source,ground.HUB,(32,60))
        print(len(report["trials"]),"Snes9x cases. Mesen exchange, startup and review passed.")
    folder = starts.bundle(ext.raw,seed,chapter.vm)
    report["session"] = str(folder)
    report["seeds"] = check_sessions(folder,report)
    DEST.mkdir(exist_ok=True,parents=True)
    guide(folder,g,r,chapter,report)
    (DEST/"report.json").write_text(json.dumps(report,default=int,sort_keys=True,indent=2)+"\n")
    print("Open",DEST/"index.html")


if __name__=="__main__":
    main()
