"""Link and verify a single Enhanced 2.0 private playtest. No production targets."""
import json
import os
from pathlib import Path
from tempfile import TemporaryDirectory

from english.resources import changes, sources
from research import OUT, checked, require
from tools.cartridge import sha
from . import combined_checks, evasion, help_review, integration, native, prototype, skills_audit

HOME = OUT/"combined-playtest"


def prepare():
    base = prototype.baseline()
    parent, _ = prototype.link(base)
    labels = sources(changes())["labels"]
    game, details = integration.link(parent,labels)
    stock = checked(native.ROM).read_bytes()
    tables = skills_audit.reference()
    odds = skills_audit.audit(parent,stock,tables,labels["menu"],labels["help"])
    stats = skills_audit.modifiers(game,tables,labels["menu"])
    require(max(r["weight"] for r in stats["armor"])==15,"Recheck two-digit weight")
    reviewed = help_review.build(parent,stock,tables,labels)
    rows = [r for r in reviewed["rows"] if r["group"]=="Effect"]
    cart,battery = integration.practice(game,native.extended_seed())
    require(all(help_review.readback(cart,r["id"])==help_review.readback(game,r["id"])
                for r in reviewed["rows"]),"Practice overlay touches help")
    require(cart[0x3e68cb:0x3e69cb]==parent[0x3e68cb:0x3e69cb] and
            cart[0x541380:0x541600]==game[0x541380:0x541600],"Unexpected practice edits")
    info = dict(base=sha(base),parent=sha(parent),game=sha(game),practice=sha(cart),
                seed=sha(battery),effects=rows,help_entries=len(reviewed["rows"]),
                armor=len(stats["armor"]),links=len(odds["records"]),**details)
    return parent,cart,battery,info


def export(cart,battery):
    from enhanced.tests import media
    from research.maze import playtest, starts

    body = media.inspect(media.page(battery,0),0)
    xy = tuple(body[-768:-766])
    ports = playtest.controllers()
    launch = playtest.export("combined",cart,battery,xy,episode=starts.Start(769,*xy,0),ports=ports)
    folder = launch.parent
    profile = folder/"profile"/playtest.PROFILE
    config = json.loads((profile/"settings.json").read_text())
    files = list((profile/"Saves").glob("*.srm"))
    require(len(files)==1 and files[0].read_bytes()==battery and files[0].stem==folder.name and
            (folder/"seed.srm").read_bytes()==battery and (folder/(folder.name+".sfc")).read_bytes()==cart
            and os.access(launch,os.X_OK) and "Debug" not in config and
            all(config["Snes"][k]==v for k,v in ports.items()),"Check the private session")
    return dict(launcher=str(launch),ports=sorted(ports))


def main():
    os.umask(0o077)
    require(HOME.resolve()==Path.cwd()/HOME,"Unexpected playtest output")
    print("Linking private Enhanced 2.0 with the approved effects and armor weight")
    parent,cart,battery,report = prepare()
    print("Checking the three slots on",sha(cart))
    HOME.mkdir(parents=True,exist_ok=True)
    with TemporaryDirectory(dir=HOME) as tmp:
        stage = Path(tmp)
        report["rounds"] = combined_checks.exercise(stage,parent,cart,battery)
        native.replay("start",cart,battery,stage,setup=dict(frames=970),observer="menu.lua",
                      steps="",photos=(380,880))
        report["learning"] = evasion.trials(parent,cart,stage)
        require(sha(native.extended_seed())==native.SEED,"Original test seed changed")
        report["traces"] = {p.stem:sha(p.read_bytes()) for p in sorted(stage.glob("*.txt"))}
        require(len(report["traces"])==52,"Missing Mesen trace")
        from .combined_page import render
        report.update(export(cart,battery))
        (stage/"report.json").write_text(json.dumps(report,indent=2)+"\n")
        (stage/"index.html").write_text(render(report))
        for path in sorted(stage.iterdir(),key=lambda p:p.name=="index.html"):
            path.replace(HOME/path.name)
    print("Continue, select a slot, then press R in the starting room for its practice round.")
    print(report["launcher"])
    print((HOME/"index.html").resolve())


if __name__=="__main__":
    main()
