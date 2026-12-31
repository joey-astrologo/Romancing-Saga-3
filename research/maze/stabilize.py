"""Second private Chapter 1 playtest. Publish fresh launchers only after verification."""
import json
import os
from unittest.mock import patch

from research import OUT,managed,require,space
from . import allrooms,campaign,caption,episode,expedition,field,footprint,formations
from . import ground,overnight,playtest,revision,revision_checks as checks,route_test
from . import starts,trials,visits,walktest
from .field import probe

HOME = (OUT/"maze-revision").resolve()


def verify(tables,julian):
    base = episode.Episode(tables)
    control = allrooms.build(compact=True,story=base)[3]
    require(probe.sha(control.raw)==overnight.CONTROL and
            probe.sha(expedition.starter(julian,base.vm))==overnight.START,
            "First playtest changed")
    story = revision.Chapter(tables)
    g,r,_,ext = allrooms.build(compact=True,story=story)
    require(control.encounters==ext.encounters,"Roster or order changed")
    report = dict(rom=probe.sha(ext.raw),base=probe.sha(ext.stock),control=overnight.CONTROL,
                  budget=campaign.budget(ext),labels=story.vm.labels,groups=ext.encounters,
                  routes=story.routes,full=True)
    print("Linked",report["rom"],"usable",report["budget"]["space"]["available"])
    report["controls"] = walktest.controls(ext.raw,julian)
    report["aliases"] = footprint.references(ext,julian)
    report["caption"] = caption.observe(ext,story.vm,julian,story.title,"revised")
    report["caption"]["contexts"] = caption.contexts(ext,story)
    report["route"] = checks.route(ext,story,julian)
    print("Point 1",report["route"]["frames"],"frames",len(report["route"]["fights"]),"fights")
    sources = formations.cases(g,story.vm,julian)
    tasks = [(f"floor-{i}",checks.floor,(i,story,ext.raw,julian)) for i in range(1,6)]
    tasks += [(k,checks.poses,(ext.raw,story.vm,julian,k)) for k in ("khalid-member","nymph-retry")]
    tasks += [("return-"+k,checks.safe_return,(k,ext.raw,story.vm,julian)) for k in ("back","won")]
    tasks += [(f"battle-{n}",checks.fight,(ext.raw,n,sources[n][1])) for n in revision.ORIGINS]
    report["checks"] = {}
    route_test.batch(tasks,report["checks"])
    pairs = formations.collect(g,story.vm,ext.raw,ext.encounters,julian)
    checks.allocation(pairs)
    report["renders"] = pairs
    report["roaming_estimates"] = formations.survey(ext.raw,g,tables,pairs)
    v = trials.Trial(ext,julian,story.vm)
    report.update(v.run(g,r))
    expedition.retries(v)
    checks.saved_patrol(v,story)
    source = starts.seed(julian,starts.cases(story.vm)["map"])
    require(probe.sha(source)==report["route"]["seed"],"Route started from different media")
    playtest.confirm_disk(ext.raw,source,ground.HUB,(32,60))
    print(len(v.runs),"controller cases and",len(pairs),"paired formations passed")
    return report,g,r,story,ext


def main():
    os.umask(0o077)
    HOME.mkdir(parents=True,exist_ok=True)
    def standing(body):
        body[starts.ACTORS+16] &= 127
    with patch.object(probe,"TEST",HOME/"tests"), patch.object(space,"OUT",HOME/"addresses"), \
            patch.object(campaign,"DEST",HOME), patch.object(expedition,"OUT",HOME), \
            patch.object(formations,"HOME",HOME):
        julian = visits.revise(field.julian(),standing)
        report,g,r,story,ext = verify(managed.extract()[0],julian)
        folder = starts.bundle(ext.raw,julian,story.vm)
        report["session"] = str(folder)
        report["seeds"] = campaign.check_sessions(folder,report)
        formations.write(report["renders"],report["roaming_estimates"],"battles.html")
        campaign.guide(folder,g,r,story,report)
        pending = HOME/"report.tmp"
        pending.write_text(json.dumps(report,default=int,sort_keys=True,indent=2)+"\n")
        pending.replace(HOME/"report.json")
    print("Open",HOME/"index.html")


if __name__=="__main__":
    main()
