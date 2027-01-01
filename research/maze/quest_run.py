"""Rebuild the two review controls, then verify the isolated quest candidate."""
from copy import copy
import json
import os
from unittest.mock import patch

from research import OUT, managed, require, space
from . import (aftermath, aftermath_run as story, allrooms, field, footprint, integration,
               intro_fix, party_names, quest, quest_review, starts, trials, visits)
from .field import probe

HOME = (OUT/"quest-review").resolve()
STORY = "6b8c8c8117ce07d42d309d5595d01f46b2dfb5f4d70dbe8885c8850eadff0073"


def audit(previous,control,accepted,baseline,chapter,ext):
    require(probe.sha(baseline.raw)==STORY,"8I1 changed")
    # Account for the single in-place edit inside English event A10 before
    # invoking the original map, ownership, script and guarded-span audit.
    ledger = json.loads((probe.OUT/"manifest.json").read_text())["ledger"]
    start,end = quest.DIVERSION,quest.DIVERSION+quest.SIZE
    require(any((a,b,n,k)==(start,end,"Event_A10","event") for a,b,n,k,*_ in ledger),
            "Unknown diversion owner")
    edits = [(a,b) for a,b,k in ext.writes if k=="diversion event"]
    changed = [p for p in range(start,end) if ext.raw[p]!=ext.stock[p]]
    require(edits==[(end-len(quest.TAIL),end)] and changed==[end-24,end-17,end-10] and
            all((ext.stock[p],ext.raw[p])==(0x72,0x73) for p in changed),"Unexpected A10 edits")
    names = party_names.audit(ext.stock,ext.raw,ext.writes,ledger)
    intro = intro_fix.edits(ext.stock,ledger)
    require([(p,q) for p,q,k in ext.writes if k==intro_fix.LABEL]==
            [(p,p+len(block)) for p,block in intro.items()] and
            all(ext.raw[p:p+len(block)]==block for p,block in intro.items()),"Intro speech changed")
    pool = copy(ext)
    pool.writes = [r for r in ext.writes if r[2] not in ("diversion event",party_names.LABEL,intro_fix.LABEL)]
    pool,report = story.audit(previous,control,chapter,pool)
    old,new = accepted.vm,chapter.vm
    require(old.labels==new.labels and len(new.labels)==240 and
            len(old.library.entries)==len(new.library.entries),"Event count moved")
    diff = [i for i,(a,b) in enumerate(zip(old.library.entries,new.library.entries)) if a!=b]
    require(diff==[new.labels[k] for k in ("sleep","solo")],"Other story dialogue changed")
    require(old.windows==new.windows,"Dialogue measurements changed")
    before = copy(baseline)
    before.writes = [r for r in before.writes if r[2]!="story event"]
    info = footprint.describe(before)
    report["intro_edits"] = {f"{p:06X}":len(block) for p,block in intro.items()}
    report.update(story=STORY,name_edits=names,changed_records=diff,diversion_bytes=changed,
                  before={k:info[k] for k in ("available","largest","usable_ranges")})
    return pool,report


def main():
    os.umask(0o077)
    HOME.mkdir(parents=True,exist_ok=True)
    def standing(b):
        b[starts.ACTORS+16] &= 127
    with patch.object(probe,"TEST",HOME/"tests"), patch.object(space,"OUT",HOME/"addresses"):
        julian = visits.revise(field.julian(),standing)
        tables = managed.extract()[0]
        previous,accepted,chapter = integration.Chapter(tables),aftermath.Chapter(tables),quest.Chapter(tables)
        control,baseline,ext = (allrooms.build(compact=True,story=c)[-1] for c in (previous,accepted,chapter))
        pool,report = audit(previous,control,accepted,baseline,chapter,ext)
        print("Quest candidate",report["rom"],report["space"]["available"],flush=True)
        v = trials.Trial(ext,julian,chapter.vm)
        result = story.run(v,control,pool,HOME)
        report["control_quests"] = quest_review.investigate(v)
        report["quests"] = quest_review.investigate(v,candidate=True)
        from . import quest_checks, quest_guide
        report["details"] = quest_checks.check(v,baseline,HOME)
        quest_guide.deliver(HOME,report,result,v)


if __name__=="__main__":
    main()
