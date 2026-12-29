"""Reconcile the evidence and write only to the ignored research directory."""
from collections import Counter
from pathlib import Path

from tools.cartridge import SHA256
from research import space
from . import HERE, OUT, ROOT, SOURCE, WINDOWS, encoded, inputs, read, require, save, sha, variant
from .pages import PAGE, cores, verify_map
from .reserve import POLICY, TRIAL, plan, probe, rows

PATCH = "de0cd5be8be23042d8eccf244cc5c57ef735f6364c0556fefba701162ed19eb3"
FILES = ("references","campaign","openings","matrix","displays","synchrony","planes","play","timing","pages","negative")


def partition():
    old = read(OUT.parent/"phase8/banks.json")
    stock,image,ledger = inputs()
    owners,_ = space.owners(image,stock,ledger)
    for actual,baseline in zip(owners,old["english"]):
        require(all(actual[k]==baseline.get(k,0) for k in space.COLUMNS),"Recompute 8.1")
    report = []
    ranges = rows(read(POLICY)["regions"])
    for i in range(64,128):
        record = Counter(old["english"][i])
        values = Counter({k:record[k] for k in ("owned","replica","padding","dictionary")})
        values["excluded"] = sum(record[k] for k in ("alias","hidden","protect","mapper"))
        for a,b,kind in ranges:
            if a>>16==i:
                require(any(x<=a<b<=y for x,y in old["screened"]),"Outside Phase 8.1 screen")
                values[kind]+=b-a
        values["other"] = record["screen"]-sum(values[k] for k in ("guard","hold","trial"))
        require(min(values.values())>=0 and sum(values.values())==65536,"Bank reconciliation")
        report.append(values)
    total = sum(report,Counter())
    require(total["trial"]==TRIAL[1]-TRIAL[0] and total["guard"]+total["trial"]+total["hold"]==
            sum(b-a for a,b in WINDOWS) and total["other"]==469717,"Budget mismatch")
    return report,total


def render(report,total):
    fields = ("owned","replica","padding","dictionary","excluded","other","hold","guard","trial")
    heading = """# Phase 8C1 · Expansion budget by bank

[Decision and proof](phase8c1.md) · [Original 128-bank accounting](phase8-banks.md) · [Generator](../research/c1/report.py)

Each row pairs a primary CPU bank (unchanged from the earlier audit) and an expansion **file** bank.
All nine byte columns partition just the corresponding expansion bank. Each row adds to 65,536.
The two production images retain all owners. The proposed split applies only to the research overlay.

* Owned, replica and padding are English placements. Dict preserves item dictionary growth.
* Excluded groups hidden bytes, high aliases, low 70–7D risk and specific protected reads or reset bytes.
* Other is the rest of the 8.1 screen, still unresolved. Hold covers the entire 40 and 44 trials.
* Guard and trial divide the tested 4D window. Only trial contributes to the 16 KiB experimental budget.
* 7E and 7F expose only their upper halves through banks 3E and 3F. No row authorizes a production allocation.

| Primary | File | Owned | Replica | Padding | Dict | Excluded | Other | Hold | Guard | Trial |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
"""
    for i,r in enumerate(report+[total]):
        label = f"{i+192:02X} | {i+64:02X}" if i<64 else "Total | All"
        heading += "| "+label+" | "+" | ".join(f"{r[k]:,}" for k in fields)+" |\n"
    return heading


def main():
    plan()
    state = {k:read(OUT/(k+".json")) for k in FILES}
    stock,image,ledger = inputs()
    require(sha(Path("private/roms/rs3-jp-v1.1.sfc").read_bytes())==sha(stock)==SHA256
            and sha(SOURCE.with_name("rs3-en.bps").read_bytes())==PATCH,"Baseline drift")
    refs = state["references"]
    require(refs["metadata"]["digest"]==sha(image) and
            refs["metadata"]["ledger"]==sha(SOURCE.with_name("manifest.json").read_bytes())
            and len(refs["gates"])==9 and len(refs["bounds"])==4, "Rerun references")
    require(state["openings"]["images"]==[sha(image),sha(probe())] and
            len(state["openings"]["results"])==8,"Trial drift")
    require(len(state["planes"]["ids"])==47 and len(state["planes"]["groups"])==15 and
            len({tuple(v) for v in state["planes"]["results"].values()})==1,"Plane drift")
    require(len(state["timing"]["calls"])==9 and state["timing"]["calls"][-1]["interrupts"]>0,
            "Missing interrupt control")
    require(state["negative"]["board"]==PAGE and state["negative"]["header"]==4*PAGE,
            "Missing negative control")
    for label,core,mode in cores():
        for n in (1,2,4):
            item = state["pages"][label+"/"+str(n*PAGE)]
            require(item["binary"]==sha(core.read_bytes()) and item["mode"]==mode and
                    len(item["stages"])==4,"Changed emulator")
            verify_map(label,item["misses"])
    require(len(state["play"])>=6 and len({r["save"] for r in state["play"].values()})==1,
            "Different three-slot saves")
    matrix = state["matrix"]
    require(len(matrix)==76 and all(not d for a,b,d in matrix.values()) and
            set(state["displays"])=={"win","loss","alternate"},"Incomplete scenario run")
    require(state["synchrony"].keys()==state["displays"].keys() and all(
        a==b and len(a["frames"])==16 for a,b in state["synchrony"].values()),"Synchronous picture drift")
    totals = [sum(a["audit"]["traffic"][j] for a,b,d in matrix.values()) for j in range(4)]
    campaign = state["campaign"]
    routes = {k:sum(r[k] for r in campaign.values()) for k in ("frames","states","photos")}
    require(len(campaign)==11 and routes["frames"]==633449,"Missing controller evidence")
    report,total = partition()
    doc = "phase8c1-banks.md"
    (OUT/doc).write_text(render(report,total))
    require((OUT/doc).read_bytes()==(ROOT/"docs"/doc).read_bytes(),"Review generated bank table")
    receipt = dict(source=sha(image),jp=sha(stock),patch=PATCH,budget=total,production=0,
                   overlays=[sha(variant(i)) for i in range(4)],trial=sha(probe()),placement=plan(),
                   reports={k:sha(encoded(v)) for k,v in state.items()},controllers=routes,
                   tools={p.name:sha(p.read_bytes()) for p in HERE.iterdir() if p.is_file()},
                   activity=totals,scenarios=Counter(k.split("/")[0] for k in matrix))
    save(OUT/"receipt.json",receipt)
    print("PASS",routes,totals,total)


if __name__=="__main__":
    main()
