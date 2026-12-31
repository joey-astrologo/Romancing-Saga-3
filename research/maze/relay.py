"""Opt-in second relay verification. All artifacts stay in ignored directories."""
import json
import os
from unittest.mock import patch

from research import OUT,managed,require,space
from . import allrooms,bosses,boundary,campaign,caption,closures,expedition,field,footprint,formations
from . import ground,playtest,revision,revision_checks as checks,route_test
from . import second,second_checks as tests,starts,trials,visits,walktest
from .field import probe

HOME = (OUT/"maze-second").resolve()
START = "c386f227cd161d8e52d5c17af518cf45488f10bc064e50250d7b273e7e75f64e"
CONTROL = "b65b30630754e56a3286e0e1844066deb44b814107f094b663eb10b0965676f9"


def verify(tables,julian):
    first = revision.Chapter(tables)
    control = allrooms.build(compact=True,story=first)[3]
    require(probe.sha(control.raw)==CONTROL,"First chapter changed")
    story = second.Chapter(tables)
    g,r,_,ext = allrooms.build(compact=True,story=story)
    require(all(ext.encounters[k]==value for k,value in control.encounters.items()) and
            all(story.vm.labels[k]==i for k,i in first.vm.labels.items()),"Changed Chapter 1 IDs")
    lib = story.vm.library
    lib.audit(ext.raw)
    require(lib.stats["pages"]==3 and lib.local==144 and len(lib.entries)==147,
            "Check event directory")
    require(len(story.routes)==80 and sum(r["floor"]>5 for r in story.routes)==44,
            "Missing patrol")
    report = dict(rom=probe.sha(ext.raw),base=probe.sha(ext.stock),control=CONTROL,
                  space=footprint.describe(ext),directory=story.vm.library.stats,
                  labels=story.vm.labels,groups=ext.encounters,routes=story.routes,full=True)
    print("Linked",report["rom"],"usable",report["space"]["available"])
    report["route"] = tests.connected(ext,story,julian)
    print("Point 2",report["route"]["frames"],"frames",len(report["route"]["fights"]),"fights")
    sources = formations.cases(g,story.vm,julian)
    tasks = [(f"floor-{i}",checks.floor,(i,story,ext.raw,julian)) for i in range(1,11)]
    tasks += [(k,checks.poses,(ext.raw,story.vm,julian,k)) for k in ("khalid-member","nymph-retry")]
    tasks += [("return-"+k,checks.safe_return,(k,ext.raw,story.vm,julian)) for k in ("back","won")]
    tasks += [(f"battle-{n}",checks.fight,(ext.raw,n,sources[n][1],second.POSITIONS))
              for n in second.POSITIONS]
    report["checks"] = {}
    route_test.batch(tasks,report["checks"])
    pairs = formations.collect(g,story.vm,ext.raw,ext.encounters,julian)
    checks.allocation(pairs,True)
    report["renders"] = pairs
    report["roaming_estimates"] = formations.survey(ext.raw,g,tables,pairs)
    print("Both modes",len(pairs))
    report["controls"] = walktest.controls(ext.raw,julian)
    report["aliases"] = footprint.references(ext,julian)
    report["caption"] = caption.observe(ext,story.vm,julian,story.title,"second")
    report["caption"]["contexts"] = caption.contexts(ext,story)
    report["bosses"] = bosses.audit(ext,tables)
    report["rare"] = boundary.rare(boundary.reference()["rooms"],tables,ext.raw)
    outcomes = [case for group in report["rare"].values() for case in group["fourth"].values()]
    require(len(outcomes)==46 and all(x["reference"]==x["enhanced"] for x in outcomes),
            "Rare selector mismatch")
    report["gate"] = boundary.packed_gate(ext.raw)
    report["closures"] = closures.check(ext.raw)
    v = trials.Trial(ext,julian,story.vm)
    report.update(v.run(g,r))
    expedition.retries(v)
    checks.saved_patrol(v,story)
    report["variants"] = tests.story_cases(v,story)
    report["leads"] = {}
    route_test.batch([(i,tests.lead,(v,i)) for i in range(8)],report["leads"])
    source = starts.seed(julian,starts.cases(story.vm)["map"])
    require(probe.sha(source)==report["route"]["seed"]==START,"Different media")
    playtest.confirm_disk(ext.raw,source,ground.HUB,(32,60))
    seed = starts.seed(julian,v.starts["tatyana-away"])
    report["drops"] = {i:tests.taotie(ext.raw,seed,i) for i in [0,16,31,73]}
    return report,g,r,story,ext,v


def main():
    os.umask(0o077)
    HOME.mkdir(parents=True,exist_ok=True)
    def standing(body):
        body[starts.ACTORS+16] &= 127
    with patch.object(probe,"TEST",HOME/"tests"), patch.object(space,"OUT",HOME/"addresses"), \
            patch.object(campaign,"DEST",HOME), patch.object(expedition,"OUT",HOME), \
            patch.object(formations,"HOME",HOME):
        julian = visits.revise(field.julian(),standing)
        report,g,r,story,ext,v = verify(managed.extract()[0],julian)
        from . import second_rewards,second_guide
        report["workshop"] = second_rewards.verify(ext,v,HOME)
        report["polish"] = tests.polish(ext,story,julian)
        print(len(v.runs),"controller cases passed")
        folder = starts.bundle(ext.raw,julian,story.vm)
        report["session"] = str(folder)
        with patch.object(campaign,"HELP",second_guide.HELP):
            report["seeds"] = campaign.check_sessions(folder,report)
        formations.write(report["renders"],report["roaming_estimates"],"battles.html")
        second_guide.write(folder,g,r,story,report,HOME)
        pending = HOME/"report.tmp"
        pending.write_text(json.dumps(report,default=int,indent=2)+"\n")
        pending.replace(HOME/"report.json")
    print("Open",HOME/"index.html")


if __name__=="__main__":
    main()
