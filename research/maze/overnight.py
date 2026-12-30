"""Private 8G2e–g and 8H1a checks. No playtest installer or patch output."""
import json
import os
from unittest.mock import patch

from research import OUT,managed,require,space
from . import allrooms,bosses,boundary,caption,dialogue,episode,expedition,expedition_review
from . import footprint,library,trials,walktest
from .field import julian,probe

HOME = (OUT/"maze-expedition").resolve()
LAB = "d33b92403851ce46e4d46955971dc604807ea02d7d1c907cd0087b83cd01eefd"
CONTROL = "e0853afe36d46b112da70d01be56c6d354f20b3f6037efebe7a716279080128b"
START = "718d269ec643ecfe87c22c108799a26e4ebf59f2b6b639eb643441e169872872"


def verify():
    lab = probe.sha(allrooms.build()[3].raw)
    require(lab==LAB,"27-room lab changed")
    print("Lab",lab)
    seed = julian()
    tables = managed.extract()[0]
    result = dict(lab=lab,encoding=dialogue.measure())
    for tag,cls in [("control",episode.Episode),("paged",library.Candidate),("pressure",library.Projection)]:
        story = cls(tables)
        g,r,_,ext = allrooms.build(compact=True,story=story)
        vm = story.vm
        row = result[tag] = dict(rom=probe.sha(ext.raw),space=footprint.describe(ext))
        print(tag,row["rom"],"usable",row["space"]["available"])
        if tag=="control":
            require(row["rom"]==CONTROL,"First playtest changed")
        else:
            lib = vm.library
            lib.audit(ext.raw)
            row["library"] = lib.stats
            row["links"] = {k:int.from_bytes(lib.entries[vm.labels[k]][2:],"little")
                            for k in ("legend","voice12a","member2")}
            require(all(lib.entries[vm.labels[k]]==library.tail(i) and i>=lib.local
                        for k,i in row["links"].items()),"Unexercised link")
        v = trials.Trial(ext,seed,vm)
        if tag=="pressure":
            require(min(row["links"].values())>255,"Short index in capacity test")
            row["aliases"] = footprint.references(ext,seed)
            v.anna()
            v.rooms(g,r)
            v.memory()
            expedition.retries(v)
            row["trials"] = v.runs
            print("Pressure",len(v.runs),"cases")
            continue
        walk = row["route"] = expedition.connected(ext,vm,seed,tag)
        require(walk["seed"]==START,"Connected fixture changed")
        print("Route",walk["frames"],"frames",len(walk["fights"]),"battles")
        if tag=="control":
            expedition.retries(v)
            row["retries"] = v.runs
            result["bosses"] = bosses.audit(ext,tables)
            bosses.observe(ext,vm,seed,result["bosses"])
            result["original_banner"] = caption.observe(ext,vm,seed,"Corpse Moss","original")
            ref = result["next"] = boundary.reference()
            ref["opportunities"] = boundary.rare(ref["rooms"],tables,ext.stock)
            ref["native"] = boundary.native(ext.stock)
            ref["workshop"] = boundary.workshop()
            print("Boss traces, second-block references and isolated controls passed")
        else:
            row.update(v.run(g,r))
            row["aliases"] = footprint.references(ext,seed)
            row["controls"] = walktest.controls(ext.raw,seed)
            print("Paged",len(row["trials"]),"cases",len(row["images"]),"visual routes")
    title = result["bosses"]["sphinx"]["attacks"][132]["name"]
    story = caption.Caption(tables,title)
    ext = allrooms.build(compact=True,story=story)[3]
    fixed = result["corrected_banner"] = caption.observe(ext,story.vm,seed,title,"fixed")
    fixed["contexts"] = caption.contexts(ext,story)
    fixed["aliases"] = footprint.references(ext,seed)
    fixed["space"] = footprint.describe(ext)
    v = trials.Trial(ext,seed,story.vm)
    v.sphinx()
    fixed["trials"] = v.runs
    print("Separate banner candidate",fixed["rom"],"passed")
    return result


def main():
    os.umask(0o077)
    HOME.mkdir(exist_ok=True,parents=True)
    with patch.object(probe,"TEST",HOME/"tests"), patch.object(space,"OUT",HOME/"addresses"):
        result = verify()
    pending = HOME/"report.tmp"
    pending.write_text(json.dumps(result,default=int,sort_keys=True,indent=2)+"\n")
    pending.replace(HOME/"report.json")
    expedition_review.write(HOME,result)
    print("Review",HOME/"index.html")


if __name__=="__main__":
    main()
