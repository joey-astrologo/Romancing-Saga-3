"""Generate a self-contained local review. No exported cartridge or new saves."""
import json
import os
from pathlib import Path
from tempfile import TemporaryDirectory

from english.resources import sources, changes
from research import OUT, checked, require
from tools.cartridge import sha
from . import evasion, native, playtest, prototype, skills_audit

ROOT = OUT/"skills-review"


def sessions(parent):
    report = json.loads((playtest.HOME/"report.json").read_text())
    folder = Path(report["folder"])
    require(report["rom"]==sha(parent) and report["launchers"]==playtest.LAUNCHERS
            and folder.parent==(OUT/"playtest").resolve(),"Run make phase8i3b to prepare the drills")
    files = [playtest.HOME/n for n in ("index.html","report.json")]
    for key,filename in playtest.LAUNCHERS.items():
        command = (folder/filename).resolve(strict=True)
        image = command.parent/(command.parent.name+".sfc")
        seed = command.with_name("seed.srm")
        require(command.parent.parent==folder.parent and os.access(command,os.X_OK)
                and sha(image.read_bytes())==report["practice"][key]==sha(prototype.drill(parent,key))
                and sha(seed.read_bytes())==report["seed"]==native.SEED, f"Drill changed {key}")
        files.extend((command,image,seed))
    return dict(folder=str(folder),files={str(f):sha(f.read_bytes()) for f in files})


def prepare():
    parent = prototype.link(prototype.baseline())[0]
    drills = sessions(parent)
    raw = evasion.link(parent)
    stock = checked(native.ROM).read_bytes()
    tables = skills_audit.reference()
    labels = sources(changes())["labels"]
    odds = skills_audit.audit(parent,stock,tables,labels["menu"],labels["help"])
    stats = skills_audit.modifiers(raw,tables,labels["menu"])
    return parent,raw,drills,stats,odds,stock,tables,labels


def main():
    os.umask(0o077)
    print("Checking private 8I3b, thresholds, skill links, armor and formations")
    parent,raw,drills,stats,odds,stock,tables,labels = prepare()
    with TemporaryDirectory() as tmp:
        stage = Path(tmp)
        observed = evasion.trials(parent,raw,stage)
        require(drills==sessions(parent),"8I3b media changed")
        from . import help_review
        review = help_review.build(raw,stock,tables,labels)
        report = dict(parent=sha(parent),prototype=sha(raw),drills=drills,stats=stats,odds=odds,
                      observed=observed,help=review)
        ROOT.mkdir(parents=True,exist_ok=True)
        for log in stage.glob("*.txt"):
            (ROOT/log.name).write_bytes(log.read_bytes())
        (ROOT/"report.json").write_text(json.dumps(report,ensure_ascii=False,indent=2)+"\n")
        page(report)


def page(report):
    from .skills_page import render
    (ROOT/"index.html").write_text(render(report))
    print((ROOT/"index.html").resolve())


if __name__=="__main__":
    main()
