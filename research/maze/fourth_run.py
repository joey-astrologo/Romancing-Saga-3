"""Build and verify the isolated fourth relay candidate, never a distribution patch."""
from collections import Counter
import json
import os
from unittest.mock import patch

from research import OUT, managed, require, space
from . import (allrooms, bosses, boundary, campaign, closures, encounters, expedition, field,
               footprint, formations, fourth, fourth_checks as check, ground, playtest,
               revision_checks, route_test, second_checks, starts, third, third_checks as prior,
               third_run, trials, visits)
from .field import probe

HOME = (OUT/"maze-fourth").resolve()
CONTROL = "2183b462b59fcccfff590a9f6df5f8dd682a6b14199bcd18b9be38a17454150c"
POINT4 = "a8bfa87cef6910de603b708b3312586520764e85010aafcd787ed8f3f19edf30"
STAGED = "3c9016686d66e6fbe91eacbac892f674bb565a6dadcf4ae44e4daa5be7157789"
BELLS = "1a0080badc76fa9bfe8d0376ae13807aeb01b58b06343f3def108731e15a0601"


def cold(v,key):
    cast = third_run.cold(v,key)
    src = v.starts[key]
    body = field.media.inspect(field.media.page(starts.seed(v.julian,src),0),0)
    require(body[248:256].hex()==v.vm.names[cast[0]],"Wrong protagonist name in "+key)
    if src.sword_arts:
        require(all(body[starts.KNOWN_ARTS+i//8] & (128>>(i%8)) for i in starts.SWORD_ARTS),
                "Missing mastery")
    return cast


def exercise(ext,g,story,julian,report):
    vm = story.vm
    v = trials.Trial(ext,julian,vm)
    sources = formations.cases(g,vm,julian)
    require(set(sources)==set(ext.encounters),"Formation directory")
    jobs = []
    for n in sorted(k-6400 for k in encounters.FOURTH):
        jobs.append((f"render-{n}",third_run.render,(ext,sources[n],n)))
        if n!=180:
            jobs.append((f"fight-{n}",revision_checks.fight,(ext.raw,n,sources[n][1],fourth.POSITIONS)))
    for i in range(16,21):
        jobs.append((f"floor-{i}",revision_checks.floor,(i,story,ext.raw,julian)))
        if i<20:
            jobs.append((f"door-{i}",second_checks.door,(ext.raw,g[ground.ROOMS[i]],julian,i)))
    for key in ("boy-open","boy-present","boy-space","sarah"):
        jobs.append((key,prior.interlude,(v,key)))
    for i in range(8):
        jobs.append((f"captain-{i}",prior.captain,(v,i)))
    for row in [("boy-away","childAway"),("boy-member","childHere")]:
        jobs.append((row[0],prior.victory,(v,*row)))
    if isinstance(story,fourth.Polished):
        jobs.append(("boy-retry",prior.victory,(v,"boy-retry","childAway2")))
        jobs.extend(("temple-"+fn.__name__,fn,(v,)) for fn in (prior.decline,prior.companion,prior.loss))
    for row in [("woods-away","woodsAway"),("woods-member","woodsHere"),("woods-retry","woodsAway2"),
                ("shard-storage","woodsAway",0,1),("shard-pending","woodsAway",0,99)]:
        jobs.append((row[0],check.victory,(v,*row)))
    for fn in (check.decline,check.loss,check.alternates,check.checkpoint,check.earlier_choices,
               prior.swords,prior.gates,v.anna):
        jobs.append((fn.__name__,fn,() if fn==v.anna else (v,)))
    jobs += [("fragments",check.fragments,(v,story)),("tatyana-away",check.dinner,(v,))]
    jobs += [("boot-"+k,cold,(v,k)) for k in v.starts]
    results = {}
    route_test.batch(jobs,results)
    results["claims"] = check.claims(v)
    report["checks"] = results
    report["trials"] = v.runs
    report["renders"] = [results.pop(k) for k in sorted(results) if k.startswith("render-")]
    require(len(report["renders"])==19,"Missing new formation")
    report["cues"] = prior.cues(ext.raw,vm,julian,report["bosses"]["wanderlust"])
    report["polish"] = second_checks.polish(ext,story,julian)
    playtest.confirm_disk(ext.raw,starts.seed(julian,v.starts["map"]),ground.HUB,(32,60))


def verify(tables,julian,*,polish=False):
    previous = fourth.Chapter(tables) if polish else third.Chapter(tables)
    control = allrooms.build(compact=True,story=previous)[3]
    baseline = POINT4 if polish else CONTROL
    require(probe.sha(control.raw)==baseline,"Comparison cartridge changed")
    story = fourth.Polished(tables) if polish else fourth.Chapter(tables)
    g,r,_,ext = allrooms.build(compact=True,story=story)
    vm = story.vm
    vm.library.audit(ext.raw)
    require(len(story.routes)==178 and len(ext.encounters)==79 and
            len(vm.labels)<240<len(vm.library.entries) and
            all(ext.encounters[k]==data for k,data in control.encounters.items()),"Registry mismatch")
    widths = dict(S=112,M=128,L=208)
    require(all(0<width<=widths[tag] and pages>0 and (not wanted or widths[tag]>=widths[wanted])
                for _,wanted,tag,pages,width in vm.windows),"English window overflow")
    report = dict(rom=probe.sha(ext.raw),base=probe.sha(ext.stock),control=baseline,full=True,
                  space=footprint.describe(ext),directory=vm.library.stats,labels=vm.labels,
                  groups=ext.encounters,routes=story.routes,
                  windows=Counter(row[2] for row in vm.windows),readings=vm.windows)
    print("Linked",report["rom"],report["space"]["available"],"bytes available")
    if polish:
        require(previous.vm.labels==vm.labels and previous.vm.windows==vm.windows and
                previous.routes==story.routes and previous.vm.readings==vm.readings and
                {k for k in vm.blocks if vm.blocks[k]!=previous.vm.blocks[k]}=={"chase"},
                "Unexpected changes outside the Temple chase")
        for key,room in r.items():
            old = previous.rooms[key]
            require((old.exits,old.terrain,old.palettes)==(room.exits,room.terrain,room.palettes),
                    "Changed exits, terrain or palette in "+key)
            if key!=allrooms.TEMPLE:
                require(old.pages==room.pages and old.bounds==room.bounds and
                        [a.tobytes() for a in old.layers]==[a.tobytes() for a in room.layers],
                        "Unrelated scenery changed in "+key)
        report["temple"] = r[allrooms.TEMPLE].art
    report["bosses"] = bosses.audit(ext,tables)
    report["aliases"] = footprint.references(ext,julian)
    report["gate"] = boundary.packed_gate(ext.raw)
    report["reference"] = boundary.reference()
    report["closures"] = closures.check(ext.raw)
    exercise(ext,g,story,julian,report)
    report["route"] = check.connected(ext,story,julian)
    return report,g,r,story,ext,control,previous.vm


def deliver(report,g,r,story,ext,control,old_vm,julian,*,home=HOME):
    from . import fourth_guide
    require(probe.sha(ext.raw)==report["rom"],"Changed playtest image")
    polish = isinstance(story,fourth.Polished)
    if polish:
        from . import scene_checks
        report["depth"] = scene_checks.check(ext.raw,story,julian)
        staged = allrooms.build(compact=True,story=fourth.Staged(story.tables))[3]
        require(probe.sha(staged.raw)==STAGED,"Bell comparison cartridge changed")
        fourth_guide.bell_views(staged.raw,julian,story.vm,home)
        bells = allrooms.build(compact=True,story=fourth.Bells(story.tables))[3]
        require(probe.sha(bells.raw)==BELLS,"Stair comparison cartridge changed")
        fourth_guide.stair_review(ext.raw,bells.raw,julian,story.vm,home)
    fourth_guide.views(ext.raw,control.raw,julian,story.vm,old_vm,home,polish=polish)
    folder = starts.bundle(ext.raw,julian,story.vm)
    report["session"] = str(folder)
    with patch.object(campaign,"HELP",fourth_guide.HELP):
        report["seeds"] = campaign.check_sessions(folder,report)
    ports = playtest.controllers()
    for launcher in folder.glob("*.command"):
        path = launcher.resolve().parent/"profile"/playtest.PROFILE/"settings.json"
        settings = json.loads(path.read_text())
        require("Debug" not in settings and all(settings["Snes"][k]==val for k,val in ports.items()),
                "Mesen profile mismatch")
    report["ports"] = sorted(ports)
    fourth_guide.write(folder,g,r,story,report,home,polish=polish)
    pending = home/"report.tmp"
    pending.write_text(json.dumps(report,default=int,indent=2)+"\n")
    pending.replace(home/"report.json")
    print("Open",home/"index.html")


def main(polish=False):
    os.umask(0o077)
    # Keep the first 8H2e gallery and its launcher links available during review.
    home = (OUT/"maze-stairs").resolve() if polish else HOME
    home.mkdir(parents=True,exist_ok=True)
    def standing(body):
        body[starts.ACTORS+16] &= 127
    with patch.object(probe,"TEST",home/"tests"), patch.object(space,"OUT",home/"addresses"), \
            patch.object(expedition,"OUT",home), patch.object(formations,"HOME",home):
        julian = visits.revise(field.julian(),standing)
        result = verify(managed.extract()[0],julian,polish=polish)
        (home/"checks.json").write_text(json.dumps(result[0],default=int)+"\n")
        deliver(*result,julian,home=home)


if __name__=="__main__":
    import argparse
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--polish",action="store_true",help="Compare revised staging against Point 4")
    main(parser.parse_args().polish)
