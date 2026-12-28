"""Count route provenance and cold differences from observations, separately from source coverage."""
from collections import defaultdict
import json
import os
from pathlib import Path
from ..cartridge import fixture, require
from . import census


def provenance(group,case):
    if group in ("survey","opening","story"):
        return "assisted" if case.startswith("ending/") else "cold"
    if group=="field":
        return "seeded"
    if group=="menus":
        return "seeded" if case in ("navigation","inventory") else "assisted"
    if group=="combat":
        return "assisted" if case=="defeat" else "seeded"
    if group=="characters":
        return "seeded" if case in ("wear","takeoff","cancel","award") else "assisted"
    if group=="persistence":
        return "seeded" if case in ("first","second","third","write") else "test media"
    if group=="special":
        return "assisted"
    if group=="reach":
        return "seeded" if case in ("normal","arts","options") else "assisted"
    require(group=="gameplay","Missing provenance")
    return "cold" if case.startswith(("formation/","specialty/")) else "assisted"


def index(output,image,include):
    sources = defaultdict(set)
    rows = defaultdict(set)
    sizes = {}
    names = defaultdict(set)
    base = set()
    for group in census.GROUPS+(["gameplay"] if include else []):
        folder = output/("phase6/gameplay" if group=="gameplay" else group)
        raw = group in ("survey","opening")
        joined = group in ("story","special","reach","gameplay")
        if raw:
            values = census.read(folder/"report.json")["instructions"]
        else:
            names[group].update(census.read(folder/"report.json")["routes"])
            values = census.read(folder/"starts.json")
        for row in values:
            p = int(row["file"],16)
            require(row["size"]==sizes.setdefault(p,row["size"]),"Inconsistent sampled size")
            if group!="gameplay":
                base.add(p)
            entries = {group:row["observations"]} if raw else row["first_contexts"]
            require(entries,"Missing start contexts")
            for k,batch in entries.items():
                if joined:
                    case,side = k.rsplit("/",1)
                    require(side in ("original","rebuilt"),"Unpaired sample name")
                else:
                    case=k
                require((raw or case in names[group]) and batch and
                        all(v["pc"]&0x3FFFFF==p and image[p]==v["opcode"] for v in batch),
                        f"Invalid {group}/{case} sample at {p:06X}")
                sources[provenance(group,case)].add(p)
                rows[group+"/"+case].add(p)
    def totals(points):
        return dict(starts=len(points),size=sum(sizes[p] for p in points))
    counts = {k:totals(v) for k,v in sorted(sources.items())}
    counts["base"]=totals(base)
    counts["all"]=totals(sizes)
    counts["extension_only"]=totals(set(sizes)-base)
    counts["controller_union"]=totals(sources["cold"]|sources["seeded"])
    counts["assisted_only"]=totals(sources["assisted"]-sources["cold"]-sources["seeded"]-sources["test media"])
    return sizes,rows,counts


def contrast(out,other,image):
    """Identify each differing PC and case, retaining input-specific execution totals."""
    left,right = [index(folder,image,False) for folder in (out,other)]
    ledger = census.read(census.ROOT/"analysis/ownership.json")
    stats = {}
    for name,folder,record in (("main",out,left),("independent",other,right)):
        report = census.read(folder/"resources/accounting.json")
        counts = census.cpu(census.ROOT,folder,image,list(census.split(ledger)))
        require(counts["observed"]==record[2]["all"]["starts"] and
                counts["observed_bytes"]==record[2]["all"]["size"],"Different cold count")
        stats[name]=counts
        require(counts["observed"]==report["cpu"]["observed"],"Stale accounting")
    a,b = left[0],right[0]
    require(left[1].keys()==right[1].keys() and all(a[p]==b[p] for p in a.keys() & b.keys()),
            "Different recipe sets or decode")
    deltas,by_case = {},{}
    for route,points in sorted(left[1].items()):
        first = points-right[1][route]
        second = right[1][route]-points
        if first or second:
            group,case = route.split("/",1)
            vals = [census.read(folder/group/"report.json")["routes"][case] for folder in (out,other)]
            require("outcome" in vals[0] and vals[0]["outcome"]==vals[1]["outcome"],
                    "Investigate cold outcome "+route)
            by_case[route] = [len(first),len(second)]
    for p in sorted(a.keys()^b.keys()):
        owners = [k for k in left[1] if p in left[1][k] or p in right[1][k]]
        deltas[f"{p+0xC00000:06X}"] = dict(routes=owners,side="main" if p in a else "independent")
    return dict(totals=stats,changed_cases=by_case,different_starts=deltas)


if __name__=="__main__":
    out = census.ROOT/"build"
    other = Path(os.environ["OTHER_BUILD"]).resolve()
    require(other!=out,"Provide independent output")
    data = contrast(out,other,fixture())
    (out/"phase6/cold.json").write_text(json.dumps(data,sort_keys=True,indent=2)+"\n")
    print(len(data["different_starts"]),"cold differences",data["changed_cases"])
