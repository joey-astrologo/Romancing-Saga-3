"""Build and exercise the private Point 3 trial. No release targets or player media."""
import json
import os
from unittest.mock import patch

from research import OUT, managed, require, space
from . import (allrooms, bosses, boundary, campaign, closures, encounters, expedition, field,
               footprint, formations, ground, playtest, revision_checks, route_test, second,
               second_checks, starts, third, third_checks as check, trials, visits)
from .field import probe

HOME = (OUT/"maze-third").resolve()
CONTROL = "52d806134257faac865c1354c77690dfd7e11793a375bc1913c89426a381af0f"


def render(ext,source,n):
    row = formations.check(ext.raw,n,ext.encounters[n]["ids"],*source)
    require(not row["issues"] and row["range_over"]==row["time_over"]=="false" and
            row["allocated"]<=20 and row["verified_cells"]==4*row["blocks"] and
            row["allocated"]==row["blocks"]-(8 if n==192 else 0),f"Unsafe group {n}")
    if n==192:
        a,b,c = row["images"]
        require(b["blocks"]==c["blocks"] and not set(a["blocks"])&set(b["blocks"]),
                "Unexpected duplicate arrangement")
    return row


def cold(v,key):
    src = v.starts[key]
    w = v.play("cold-"+key,key,"",[900])[900]
    trials.expect(w,src.number,src.flags,src.x,src.y)
    require(check.progress(w)==(src.third,src.pending),"Unexpected third relay state on "+key)
    return check.party(w)


def exercise(ext,g,story,julian,report):
    vm = story.vm
    v = trials.Trial(ext,julian,vm)
    sources = formations.cases(g,vm,julian)
    require(set(sources)==set(ext.encounters),"Formation directory")
    jobs = []
    for n in sorted(k-6400 for k in encounters.THIRD):
        jobs.append((f"render-{n}",render,(ext,sources[n],n)))
        if n!=179:
            jobs.append((f"fight-{n}",revision_checks.fight,(ext.raw,n,sources[n][1],third.POSITIONS)))
    for i in range(11,16):
        jobs.append((f"floor-{i}",revision_checks.floor,(i,story,ext.raw,julian)))
        if i<15:
            jobs.append((f"door-{i}",second_checks.door,(ext.raw,g[ground.ROOMS[i]],julian,i)))
    for k in ["boy-open","boy-present","boy-space","sarah"]:
        jobs.append((k,check.interlude,(v,k)))
    for index in range(8):
        jobs.append((f"captain-{index}",check.captain,(v,index)))
    jobs.append(("earlier-choices",check.earlier_choices,(v,)))
    for row in [("expert-pending","childAway_0",0,9),("expert-storage","childAway_0",0,1),
                ("boy-away","childAway_0"),("boy-member","childHere"),("boy-retry","childAway2_0")]:
        jobs.append((row[0],check.victory,(v,*row)))
    for f in (check.decline,check.companion,check.loss,check.swords,check.gates,check.checkpoint):
        jobs.append((f.__name__,f,(v,)))
    jobs.append(("fragments",check.fragments,(v,story)))
    jobs += [("boot-"+k,cold,(v,k)) for k in v.starts]
    results = {}
    route_test.batch(jobs,results)
    check.claims(v)
    report["checks"] = results
    report["trials"] = v.runs
    report["renders"] = [results.pop(k) for k in sorted(results) if k.startswith("render-")]
    require(len(report["renders"])==21,"Missing new formation")
    report["cues"] = check.cues(ext.raw,vm,julian,report["bosses"]["wanderlust"])
    report["polish"] = second_checks.polish(ext,story,julian)
    playtest.confirm_disk(ext.raw,starts.seed(julian,v.starts["map"]),ground.HUB,(32,60))


def verify(tables,julian):
    control = allrooms.build(compact=True,story=second.Chapter(tables))[3]
    require(probe.sha(control.raw)==CONTROL,"Point 2 comparison changed")
    story = third.Chapter(tables)
    g,r,_,ext = allrooms.build(compact=True,story=story)
    vm = story.vm
    vm.library.audit(ext.raw)
    require(len(story.routes)==132 and len(ext.encounters)==60 and len(vm.labels)<240 and
            all(ext.encounters[k]==data for k,data in control.encounters.items()),"Registry mismatch")
    report = dict(rom=probe.sha(ext.raw),base=probe.sha(ext.stock),control=CONTROL,full=True,
             space=footprint.describe(ext),directory=vm.library.stats,labels=vm.labels,
             groups=ext.encounters,routes=story.routes)
    print("Linked",report["rom"],report["space"]["available"],"bytes available")
    report["prior"] = second_checks.connected(ext,story,julian,previous=control.raw)
    report["route"] = check.connected(ext,story,julian)
    print("Walks",report["prior"]["frames"],report["route"]["frames"])
    report["bosses"] = bosses.audit(ext,tables)
    report["aliases"] = footprint.references(ext,julian)
    report["gate"] = boundary.packed_gate(ext.raw)
    report["reference"] = boundary.reference()
    report["closures"] = closures.check(ext.raw)
    exercise(ext,g,story,julian,report)
    return report,g,r,story,ext


def deliver(report,g,r,story,ext,julian):
    from . import third_guide
    require(probe.sha(ext.raw)==report["rom"],"Changed playtest image")
    third_guide.views(ext.raw,julian,story.vm,HOME)
    folder = starts.bundle(ext.raw,julian,story.vm)
    report["session"] = str(folder)
    with patch.object(campaign,"HELP",third_guide.HELP):
        report["seeds"] = campaign.check_sessions(folder,report)
    third_guide.write(folder,g,r,story,report,HOME)
    pending = HOME/"report.tmp"
    pending.write_text(json.dumps(report,default=int,indent=2)+"\n")
    pending.replace(HOME/"report.json")
    print("Open",HOME/"index.html")


def main():
    os.umask(0o077)
    HOME.mkdir(parents=True,exist_ok=True)
    def standing(body):
        body[starts.ACTORS+16] &= 127
    with patch.object(probe,"TEST",HOME/"tests"), patch.object(space,"OUT",HOME/"addresses"), \
            patch.object(expedition,"OUT",HOME), patch.object(formations,"HOME",HOME):
        julian = visits.revise(field.julian(),standing)
        report,g,r,story,ext = verify(managed.extract()[0],julian)
        (HOME/"checks.json").write_text(json.dumps(report,default=int)+"\n")
        deliver(report,g,r,story,ext,julian)


if __name__=="__main__":
    main()
