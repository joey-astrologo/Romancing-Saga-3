"""Final Japanese review. Join private audit results without scoring the game."""
import json

from .. import build
from ..cartridge import fixture, require, sha, SHA256
from ..resources import accounting
from . import census, outcomes, repro


def intervals(rows):
    by_cpu = {}
    for width,name in ((6,"65816"),(4,"SPC700")):
        code = set()
        contracts = [r for r in rows if len(r["at"])==width]
        require(len({r["at"] for r in contracts})==len(contracts),"Duplicate contract entry")
        for row in contracts:
            start,end = (int(row[k],16) for k in ("at","end"))
            require(start<end and all(row[k] for k in ("caller","inputs","purpose","result","stack",
                                                         "effects","exit","clobbers","mode")),
                    f"Incomplete contract at {start:X}")
            code.update(range(start,end))
        by_cpu[name]=dict(contracts=len(contracts),size=len(code))
    return by_cpu


def change(image,receipt,event=False):
    """Independently apply only the reported differences, including checksum bytes."""
    proposed = bytearray(image)
    delta = receipt["changes" if event else "diff"]
    require(delta and receipt["restored"]==sha(image),"Rollback missing")
    seen = set()
    for addr,pair in delta.items():
        p = census.offset(addr)
        a,b = (map(lambda n:int(n,16),pair) if event else pair)
        require(p not in seen and a==image[p] and a!=b,f"Unexpected trial byte {addr}")
        proposed[p]=b
        seen.add(p)
    require(sha(proposed)==receipt["variant"] and sum(proposed)&65535==
            int.from_bytes(proposed[0xFFDE:0xFFE0],"little")==
            (int.from_bytes(proposed[0xFFDC:0xFFDE],"little")^65535),"Trial checksum or image mismatch")
    return seen-set(range(0xFFDC,0xFFE0))


def trials(data,work,image):
    fixed = work["fixed"]
    require(len(fixed)==15 and len(data["edits"])==13 and not fixed.keys()&set(data["edits"]),
            "Fixed-ID proof count or overlap")
    for key,row in fixed.items():
        require(key==row["key"] and row["changed"] and row["edited"]!=row["stock"] and
                len(change(image,row))==1,"Fixed edit or reader evidence "+key)
    pair = work["relocation"]
    require(set(pair["moved"])=={"MenuStrings/0006","MenuStrings/0007"} and
            change(image,pair)=={0x3DF984,0x3DFA53,0x3DFA54,0x3DFA55},"Boundary edit")
    event = work["event401"]
    require(event["input"]==SHA256 and change(image,event,True)=={0x3B08DB}
            and min(event["pixels"].values())>0,"Event 401 evidence")
    ids = fixed.keys()|set(data["edits"])
    return dict(fixed=len(ids),families=len({k.split("/")[0] for k in ids}),menu_moves=1,events=[401,846])


def check(root,out,image):
    folder = out/"phase6"
    report = folder/"gate.json"
    report.unlink(missing_ok=True)
    def get(name):
        return census.read(folder/(name+".json"))
    def source(name):
        return census.read(root/"analysis"/(name+".json"))
    verified = repro.manifest(out)
    require(verified["inputs"]==build.inputs() and verified["rom"]==sha(image)==SHA256
            and (out/"rs3.sfc").read_bytes()==image,"Obsolete build receipt")
    base = get("census")
    cpu,driver,data = (base[k] for k in ("cpu","spc","data"))
    accounting_result = census.read(out/"resources/accounting.json")
    require(accounting.evidence(root,out)==accounting_result["evidence"],"Stale core evidence")
    parts = list(census.split(source("ownership")))
    require(base["sha256"]==SHA256 and data["banks"]==64 and data["spans"]==len(parts)
            and sum(data["stored"].values())==len(image) and accounting_result["padding"]==0,
            "Ownership mismatch")
    status = get("residual")
    remaining = status["remaining"]
    gaps = source("dispositions")["intervals"]
    require(len(remaining)==len(gaps)==data["opaque_intervals"] and
            sum(v["size"] for v in remaining.values())==data["stored"]["opaque"] and
            all(remaining[a]["size"]==n and remaining[a]["rule"]==rule and remaining[a]["next"]
                for a,n,rule,*rest in gaps),"Unreconciled gap")
    for k,v in status["counts"].items():
        sums = accounting_result["exceptions"][k]
        require(v["intervals"]==sums["intervals"] and v["stored"]==sums["bytes"],"Opaque group "+k)
    native = get("native")
    for checked,path,count in ((native["review"],"native-review",74),(status["issues"],"resource-review",14)):
        original = source(path)
        require(len(checked)==count and checked.keys()==original.keys(),"Question set changed "+path)
        for key,row in original.items():
            # Native evidence augments these rows with callers and observed states.
            require(row.items() <= checked[key].items() and (row["state"]=="resolved" or row["next"]),
                    "Unreviewed question "+key)
    transfers = census.read(out/"integration/catalog.json")["indirect"]
    require(len({r["pc"] for r in transfers})==cpu["indirect"]==native["indirect"]==
            accounting_result["cpu"]["bound_indirect"] and
            all(r["contract"] and not r.get("table_pending") for r in transfers),"Unbound indirect")
    for key in ("conflicts","pending","destinations","unnamed_entries","unresolved_slots","additional_wram"):
        require(not accounting_result["cpu"][key],"Native dispute "+key)

    routines = get("routines")
    contracts = intervals(routines["rows"])
    require(len(routines["entries"])==cpu["entries"] and len(routines["groups"])==18 and
            sum(r["size"] for r in contracts.values())==routines["bytes"] and
            len(routines["rows"])==routines["contracts"],"Contract union")
    memory = get("memory")
    m = memory["counts"]
    require(m["aliases"]==len(memory["aliases"])==cpu["aliases"] and cpu["used"]==m["used"]==
            sum(bool(r["uses"]) for r in memory["aliases"].values()) and
            m["layouts"]==len(memory["layouts"]) and m["fields"]==len(memory["fields"]) and
            m["sampled_fields"]==sum(bool(r["context"]) for r in memory["fields"].values()),
            "Memory references")
    schema = get("schemas")
    f,s = accounting_result["families"],schema["counts"]
    require(schema["families"].keys()==f.keys() and s["families"]==len(f)==data["families"]+data["secondary"]
            and s["top"]==sum(len(r["fields"]) for r in f.values()) and
            s["documented"]==sum(len(r["documented"]) for r in f.values()) and
            s["documented_nested"]==sum(len(v) for v in source("nested").values()) and
            s["records"]==data["records"] and s["views"]==data["views"],"Schema reconciliation")
    users = {k:len(set().union(*(r[k] for r in f.values()))) for k in ("readers","observed")}
    proofs = trials(data,get("workshop/report"),image)
    game = get("gameplay/report")
    _,_,observed = outcomes.index(out,image,True)
    require(len(game["routes"])==24 and not game["totals"]["pending"] and
            observed["base"]["starts"]==cpu["observed"] and
            observed["all"]["starts"]==game["analysis"]["union"]["starts"] and
            observed["all"]["size"]==game["analysis"]["union"]["instruction_bytes"],"Observation union")
    edges = {(pc,taken) for case in game["routes"].values() for pc,taken in
             case["original"]["outcome"].get("edges",[])}
    branches = game["analysis"]["branches"]
    require(len(edges)==branches["outcomes"] and len({p for p,t in edges})==branches["sites"] and
            len(edges)==branches["sites"]+branches["both"],"Branch reconciliation")
    exchange,systems,animations = get("exchange"),get("platforms"),get("animation/report")
    require(set(exchange["routes"])=={"room","forest","court","late","variants","residue"}
            and set(systems["routes"])=={"room","forest","court"} and
            set(get("region"))=={"pal","ntsc"} and
            set(animations)=={"pair","convoy","trio","staff","loop"},"Missing playback evidence")
    cadence = get("animation/cadence")
    require(len(cadence["trials"])==4 and all(len(v)==24 for v in cadence["trials"].values())
            and len(cadence["matches"])==6 and sum(len(a["frames"]) for a in animations.values())==67,
            "Incomplete animation evidence")
    clean = get("clean")
    require(clean["rom"]==SHA256 and len(verified["artifacts"])==clean["files"]
            and clean["families"]==len(f) and clean["reference"]==verified["tools"],"Clean build mismatch")
    for target,generated in (("coverage","integration"),("resource-coverage","resources")):
        require((root/"docs"/(target+".md")).read_bytes()==(out/generated/"coverage.md").read_bytes(),
                "Reference summary changed. Inspect capture provenance and static totals for "+target)
    result = dict(cpu=cpu,driver=driver,contracts=contracts,driver_entries=len(routines["driver"]["entries"]),
                  memory=m,fields=s,readers=users,edits=proofs,observed=observed,
                  branch={k:v for k,v in branches.items() if k!="single"},
                  native=native["counts"],resources=status["states"],exception=status["counts"],
                  representation=data,rom=SHA256,receipt=sha((out/"manifest.json").read_bytes()))
    report.write_text(json.dumps(result,indent=2,sort_keys=True)+"\n")
    print("PASS independent review join",contracts,proofs,users,observed["all"])


if __name__=="__main__":
    with build.exclusive():
        check(census.ROOT,census.ROOT/"build",fixture())
