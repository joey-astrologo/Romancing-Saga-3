"""Opt-in research only. No profile, launchers, production changes or patch outputs."""
import json
import os
from unittest.mock import patch
from research import OUT,managed,require
from . import allrooms,closures,episode,field,library,overnight,patrols,phrases,study_review,visits,vitality
from .field import probe

HOME = (OUT/"maze-study").resolve()
PRESSURE = "178b0dc850cec2d4da76cf37a13a6d9d743bc4e356cd20a633e71a9617a262e9"


def run():
    tables = managed.extract()[0]
    result = dict(reference=patrols.evidence(),walks={},roms={})
    seed = visits.canonical(field.julian())
    for tag,cls,pin in (("control",episode.Episode,overnight.CONTROL),
                        ("paged",library.Candidate,patrols.PAGED),
                        ("pressure",library.Projection,PRESSURE)):
        story = cls(tables)
        g,_,_,ext = allrooms.build(compact=True,story=story)
        result["roms"][tag] = digest = probe.sha(ext.raw)
        require(digest==pin,"Changed chapter "+tag)
        print("Verified",tag,digest)
        if tag=="pressure":
            cost = result["compression"] = phrases.check(ext,story.vm)
            print("Dialogue placement",cost["placement"])
            continue
        routes,cells = patrols.routes(story,g)
        walk = result["walks"][tag] = patrols.walk(HOME,tag,ext,seed,story.vm,cells)
        print(tag,"contacts",walk["counts"])
        if tag=="control":
            result["routes"] = routes
            result["idle"] = patrols.check(ext,story.vm,seed,cells)
            result["visits"] = visits.check(ext,story.vm,seed)
            result["gates"] = closures.check(ext.stock)
            result["yama"] = vitality.check(ext.stock,tables)
            print("Trials",len(result["visits"]["trials"]),"Gate chains",len(result["gates"]),
                  "Battle cases",len(result["yama"]["cases"]))
    return result


def main():
    os.umask(0o077)
    HOME.mkdir(exist_ok=True,parents=True)
    with patch.object(probe,"TEST",HOME/"tests"):
        result = run()
    pending = HOME/"report.tmp"
    pending.write_text(json.dumps(result,default=int,sort_keys=True,indent=2)+"\n")
    pending.replace(HOME/"report.json")
    study_review.write(HOME,result)
    print("Study",HOME/"index.html")


if __name__=="__main__":
    main()
