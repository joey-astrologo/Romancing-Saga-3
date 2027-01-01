"""Private Phase 8H3a–c integration. Does not publish or replace another build."""
from collections import Counter
import json
import os
from unittest.mock import patch
from research import OUT, managed, require, space
from . import (allrooms, bosses, campaign, field, footprint, formations, fourth, fourth_run,
               playtest, route_test, scene_checks, starts, summit, summit_checks as check,
               summit_trace, third_run, trials, visits)
from .field import probe

HOME = (OUT/"maze-summit").resolve()
CONTROL = "49574a6ac303506041fba52a46e6912d07915f44b344e8408dc5050fb2d601ff"


def verify(tables,julian,home,*,integrated=False):
    if integrated:
        from . import integration, integration_audit, integration_checks, journey
        previous,kind,control = summit.Chapter(tables),integration.Chapter,integration_audit.CONTROL
        expected = {"eclipse"}
    else:
        previous,kind,control = fourth.Polished(tables),summit.Chapter,CONTROL
        expected = {"endTrial","resume4"}
    baseline = allrooms.build(compact=True,story=previous)[3]
    require(probe.sha(baseline.raw)==control,"Control image changed")
    story = kind(tables)
    g,r,_,ext = allrooms.build(compact=True,story=story)
    vm = story.vm
    vm.library.audit(ext.raw)
    require(previous.routes==story.routes and len(story.routes)==178 and
            len(ext.encounters)==80 and all(ext.encounters[k]==d for k,d in baseline.encounters.items()),
            "Changed encounter or patrol")
    for key,old in previous.rooms.items():
        room = r[key]
        require((old.terrain,old.palettes,old.pages,old.bounds)==
                (room.terrain,room.palettes,room.pages,room.bounds) and
                [a.tobytes() for a in old.layers]==[a.tobytes() for a in room.layers] and
                (old.exits==room.exits or key==summit.ROOM),"Scenery or exit changed "+key)
    # The extra local records move the shared lead readings. Compare the
    # eight resolved entries for every such table, not their relocated IDs.
    def resolved(script,key):
        code = script.blocks[key]
        if key not in script.readings:
            return code
        require(code[:2]==bytes((78,240)) and len(code)==18,"Invalid lead table")
        return [script.library.entries[trials.word(code,j)] for j in range(2,18,2)]
    require(all(vm.labels[k]==i for k,i in previous.vm.labels.items()) and
            all(vm.readings[k]==v for k,v in previous.vm.readings.items()) and
            {k for k in previous.vm.blocks if resolved(vm,k)!=resolved(previous.vm,k)}==expected,
            "Unrelated scenes changed")
    widths = dict(S=112,M=128,L=208)
    require(all(0<width<=widths[tag] and pages>0 and (not wanted or widths[tag]>=widths[wanted])
                for _,wanted,tag,pages,width in vm.windows),"Dialogue overflow")
    report = dict(rom=probe.sha(ext.raw),base=probe.sha(ext.stock),control=control,full=True,
                  space=footprint.describe(ext),directory=vm.library.stats,groups=ext.encounters,
                  windows=Counter(row[2] for row in vm.windows),labels=vm.labels)
    print("Summit",report["rom"],"usable bytes",report["space"]["available"],flush=True)
    report["reference"] = summit_trace.audit(vm)
    report["bosses"] = bosses.audit(ext,tables)
    data = report["bosses"]["yama"]
    pages = bytes(data["pages"][160]["slots"]+data["pages"][163]["slots"])
    v = trials.Trial(ext,julian,vm)
    sources = formations.cases(g,vm,julian)
    require(set(sources)==set(ext.encounters),"Missing formation")
    tasks = [("render",third_run.render,(ext,sources[181],181)),("commands",check.observe,(v,data)),
             ("passage",check.passage,(v,pages)),("loss",check.loss,(v,pages)),
             ("route",check.connected,(v,home)),("healing",check.arithmetic,(ext,tables)),
             ("depth",scene_checks.check,(ext.raw,story,julian)),("aliases",footprint.references,(ext,julian))]
    if integrated:
        report["difference"] = integration_audit.compare(previous,baseline,story,ext)
        tasks.extend(integration_checks.tasks(v,story,baseline,pages))
    tasks.extend((key,check.victory,(v,key,pages)) for key in check.REWARDS
                 if not integrated or key not in integration.KEYS)
    tasks.extend(("boot-"+k,fourth_run.cold,(v,k)) for k in v.starts)
    route_test.batch(tasks,report)
    report["revisit"] = check.revisit(v)
    report["restart"] = check.restart(v)
    if integrated:
        report["generations"] = journey.generations(v)
    report["trials"] = v.runs
    return report,ext,vm


def deliver(report,ext,vm,julian,home):
    if getattr(vm,"integration",False):
        from . import integration_guide as summit_guide
    else:
        from . import summit_guide
    require(probe.sha(ext.raw)==report["rom"],"Changed image")
    folder = starts.bundle(ext.raw,julian,vm)
    report["session"] = str(folder)
    with patch.object(campaign,"HELP",summit_guide.HELP):
        report["seeds"] = campaign.check_sessions(folder,report)
    ports = playtest.controllers()
    for launcher in folder.glob("*.command"):
        path = launcher.resolve().parent/"profile"/playtest.PROFILE/"settings.json"
        settings = json.loads(path.read_text())
        require("Debug" not in settings and all(settings["Snes"][k]==val for k,val in ports.items()),
                "Mesen profile mismatch")
    report["ports"] = sorted(ports)
    summit_guide.write(folder,home,report)
    pending = home/"report.tmp"
    pending.write_text(json.dumps(report,default=int,indent=2)+"\n")
    pending.replace(home/"report.json")
    print("Open",home/"index.html")


def main(*,integrated=False):
    os.umask(0o077)
    home = (OUT/"maze-integration").resolve() if integrated else HOME
    home.mkdir(parents=True,exist_ok=True)
    def standing(body):
        body[starts.ACTORS+16] &= 127
    with patch.object(probe,"TEST",home/"tests"), patch.object(space,"OUT",home/"addresses"), \
            patch.object(formations,"HOME",home):
        julian = visits.revise(field.julian(),standing)
        report,ext,vm = verify(managed.extract()[0],julian,home,integrated=integrated)
        (home/"checks.json").write_text(json.dumps(report,default=int)+"\n")
        deliver(report,ext,vm,julian,home)


if __name__=="__main__":
    import argparse
    parser = argparse.ArgumentParser()
    parser.add_argument("--integrated",action="store_true")
    main(**vars(parser.parse_args()))
