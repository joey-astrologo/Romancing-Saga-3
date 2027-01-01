"""Build and exercise the two optional 8I1 additions on private media."""
from collections import Counter
from concurrent.futures import ThreadPoolExecutor, as_completed
from copy import copy
import json
import os
from pathlib import Path
from struct import pack_into
from unittest.mock import patch

from research import OUT, managed, require, space
from . import (aftermath as story, aftermath_checks as tests, allrooms, closures, field,
               footprint, integration, integration_checks, starts, summit_trace,
               third_checks, trials, visits)
from .field import probe

HOME = (OUT/"story-review").resolve()
CONTROL = "8be51dbf5bef13355bbdc373b186f0099ae83d6e1ab18ac922bf441075c01f29"
ENHANCED = "03ef2f885ba67bcf3e11e212bebb53dce9b79492b49296e0eb78719cfd1b4ce8"


def old_library(before,after):
    """Compare every compiled byte, allowing only verified far-index relocations."""
    count = len(before.entries)
    shift = after.local-before.local
    require(shift==len(story.KEYS),"Unexpected script allocation")
    for i,body in enumerate(before.entries):
        moved = bytearray(body)
        for pos in range(len(body)-3):
            prefix = body[pos:pos+2]
            if prefix==b"\x4e\xfb":
                operands = (pos+2,)
            elif prefix==b"\x4e\xff":
                operands = (pos+3,)
            elif prefix==b"\x4e\xf0":
                operands = range(pos+2,pos+18,2)
            else:
                continue
            for p in operands:
                value = trials.word(body,p)
                if before.local<=value<count:
                    pack_into("<H",moved,p,value+shift)
        require(after.entries[i+(shift if i>=before.local else 0)]==moved,
                f"Changed previous scene {i}")
    return count


def audit(previous,control,chapter,ext):
    vm = chapter.vm
    require(probe.sha(control.raw)==CONTROL and probe.sha(ext.stock)==ENHANCED,"Wrong control")
    require(previous.routes==chapter.routes and len(chapter.routes)==178 and
            len(ext.encounters)==80 and ext.encounters==control.encounters,"Maze actors changed")
    for key,a in previous.rooms.items():
        b = chapter.rooms[key]
        require((a.terrain,a.palettes,a.pages,a.bounds,a.exits)==(b.terrain,b.palettes,b.pages,b.bounds,b.exits)
                and [x.tobytes() for x in a.layers]==[x.tobytes() for x in b.layers],"Map changed "+key)
    require(all(vm.labels[k]==i for k,i in previous.vm.labels.items()),"Old labels moved")
    vm.library.audit(ext.raw)
    count = old_library(previous.vm.library,vm.library)
    sizes = dict(S=112,M=128,L=208)
    require(all(0<width<=sizes[tag] and pages>0 and (not wanted or sizes[tag]>=sizes[wanted])
                for _,wanted,tag,pages,width in vm.windows),"Dialogue overflow")
    # Two deliberate tail redirects live inside existing English owners.
    # Charge those separately. Keep both guard checks on every free span.
    owners = {name:(a,b) for a,b,name,kind,*_ in json.loads(
        (probe.OUT/"manifest.json").read_text())["ledger"] if kind=="event"}
    for n,(p,size) in story.SOURCE.items():
        require(owners[f"Event_{n:03X}"]==(p,p+size),"Unexpected English allocation")
    edits = [(a,b) for a,b,label in ext.writes if label=="story event"]
    require(sorted(edits)==[(0x71e9f6,0x71e9fa),(0x737e5c,0x737e5f)],"Redirect moved")
    pool = copy(ext)
    pool.writes = [r for r in ext.writes if r[2]!="story event"]
    return pool,dict(rom=probe.sha(ext.raw),control=CONTROL,base=ENHANCED,owners=story.SOURCE,
                     redirects=edits,old_events=count,maze_rooms=len(chapter.rooms),
                     directory=vm.library.stats,space=footprint.describe(pool),labels=vm.labels,
                     windows=Counter(row[2] for row in vm.windows[len(previous.vm.windows):]),
                     summit=summit_trace.audit(vm))


def mesen(v,key):
    start,src = tests.cases(v.vm,v.julian)[key]
    dream = key.startswith("dream-")
    end,steps = (5000,tests.DREAM) if dream else (2380,tests.TALK+" 1500a 1850a")
    body = Path(__file__).with_name("integration.lua").read_text()
    observe = "monitor(n);if n>=900 and n%20==0 then record('track',w(0xd0a7),w(0xd51b),b(0x76),b(0xf4fa)) end"
    rows,save = probe.run("review-"+key,end,trials.buttons(steps),body=body,raw=v.ext.raw,
                          seed=src,observe=observe,finish="report()",refresh=field.COLD)
    def values(k):
        return [(int(t),*(int(x,16) for x in a)) for name,t,*a in rows if name==k]
    frames = values("track")
    rooms = third_checks.changes(x[1] for x in frames)
    irq = values("irq")
    require(save==src and rooms==([144,141,372,594,142] if dream else [522])
            and not frames[-1][3] and (dream or frames[-1][4]&112==96),"Mesen route "+key)
    require(irq and all(225<=x[3]<262 for x in irq) and not values("limit"),"Late frame "+key)
    return dict(seed=probe.sha(src),rooms=rooms,frames=end,interrupts=len(irq),
                last_line=max(x[3] for x in irq),peak=max(x[2] for x in irq),
                cues=values("cue"),totals=values("totals"),limits=values("limit"))


def jobs(v,control,pool,home):
    yield "aliases",footprint.references,(pool,v.julian)
    yield "orders",closures.check,(v.ext.raw,)
    for k in ("dream-julian","dream-thomas","mayor-paid-choice"):
        yield "mesen-"+k,mesen,(v,k)
    for i in range(4):
        yield f"gate{i}",tests.gate,(v,i)
    for i in range(8):
        for east in (0,3):
            yield f"dream{i}-{east}",tests.dream,(v,i,east,1 if i==3 else 6,home)
    for n in range(2,6):
        yield f"party{n}",tests.dream,(v,0,0,n)
    for key,stage,stop in [("trap",2,1320),("mice",3,10190),("nina",6,13000)]:
        yield key,lambda *args:tests.rat(*args,save=True),(v,key,stage,stop)
    for key,row,kw in [
        ("payment",0,{}),("strike",1,{}),("leave",2,{}),
        ("early-strike",0,dict(stage=3,status=16)),("early-leave",1,dict(stage=3,status=16)),
        ("untrapped",None,dict(status=32)),("paid",None,dict(status=96)),
        ("empty",0,dict(wallet=0,bank=0)),("carry",0,dict(wallet=9999,bank=65532)),
        ("full",0,dict(wallet=10000,bank=200000)),
        ("overflow",0,dict(wallet=9999,bank=0xfffffffe)),
        ("saturated",0,dict(wallet=10000,bank=0xffffffff))]:
        yield key,lambda k,r,opts:tests.mayor(v,k,r,home if k=="payment" else None,**opts),(key,row,kw)
    yield "priority",tests.priority,(v,)
    yield "anna",integration_checks.optional,(v,)
    yield "checkpoint",third_checks.gates,(v,)
    for i in range(8):
        yield f"opening{i}",integration_checks.control,(v,i,control.raw)


def run(v,control,pool,home):
    records,fail = {},[]
    with ThreadPoolExecutor(max_workers=int(os.getenv("MAZE_JOBS","4"))) as workers:
        tasks = {workers.submit(fn,*args):k for k,fn,args in jobs(v,control,pool,home)}
        for f in as_completed(tasks):
            name = tasks[f]
            try:
                records[name] = f.result()
                print(name,"passed",flush=True)
            except Exception as error:
                import traceback
                traceback.print_exc()
                fail.append((name,str(error)))
    for key in ("payment","trap","lead-2-0-6"):
        require(key in v.saves,"Missing NG+ test save "+key)
        records["reset-"+key] = tests.inherit(v,key)
    require(all(f"fourth-gate-{i}" in v.runs and f"gate-{i}" in v.runs for i in range(4)),
            "Missing victory or pedestal replay")
    result = dict(results=records,replays=v.runs,errors=fail)
    (home/"checks.json").write_text(json.dumps(result,default=int)+"\n")
    require(not fail,f"Review failures {fail}")
    return result


def main():
    os.umask(0o077)
    HOME.mkdir(parents=True,exist_ok=True)
    def standing(b):
        b[starts.ACTORS+16] &= 127
    with patch.object(probe,"TEST",HOME/"tests"), patch.object(space,"OUT",HOME/"addresses"):
        julian = visits.revise(field.julian(),standing)
        tables = managed.extract()[0]
        previous,chapter = integration.Chapter(tables),story.Chapter(tables)
        control = allrooms.build(compact=True,story=previous)[-1]
        ext = allrooms.build(compact=True,story=chapter)[-1]
        pool,report = audit(previous,control,chapter,ext)
        v = trials.Trial(ext,julian,chapter.vm)
        print("Story",report["rom"],report["space"]["available"],flush=True)
        result = run(v,control,pool,HOME)
        from . import aftermath_guide, quest_review
        report["quests"] = quest_review.investigate(v)
        aftermath_guide.deliver(HOME,report,result,v)


if __name__=="__main__":
    main()
