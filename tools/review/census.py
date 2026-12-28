"""Independent count from linker listings, stock bytes and raw scenario indexes.

Read ledger rows directly. Do not import the build, native analysis, SPC
decoder or resource encoders. Compare derived facts with their receipts.
"""
from collections import Counter, defaultdict
import json
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

from ..cartridge import fixture, require, sha

ROOT = Path(__file__).resolve().parents[2]
BASE = 0xC00000
GROUPS = "survey opening menus field characters combat persistence special story reach".split()


def read(path):
    return json.loads(path.read_text())


def offset(addr):
    n = int(addr.replace(":", ""), 16)
    require(BASE <= n <= 0xFFFFFF, "Expected canonical bus address")
    return n-BASE


def split(rows, size=0x400000):
    p = 0
    for row in rows:
        a, b = (int(row[key], 16) for key in ("start", "end"))
        require(a == p and a < b <= size, f"Non-contiguous ledger near {p:06X}")
        while p < b:
            end = min(b, (p | 65535)+1)
            yield p, end, row
            p = end
    require(p == size, f"Incomplete ledger at {p:06X}")


def allocation(parts, kind):
    return {p for a,b,r in parts if r["kind"] == kind for p in range(a,b)}


def check_span(starts, expected):
    """Reject duplicate byte ownership, even when all bytes are present."""
    done = set()
    for p,n in starts.items():
        require(1 <= n <= 4, f"Unexpected width at {p:X}")
        for i in range(p,p+n):
            require(i not in done and i in expected, f"Misplaced instruction at {p:X}")
            done.add(i)
    require(done == expected, "Missing instruction bytes")


def listing(path, image):
    for line in path.read_text().splitlines():
        if not line[:30].strip() or line.startswith(";"):
            continue
        number,base,bank,slot,addr,local = line[:32].split()
        block = bytes.fromhex(line[32:65])
        p = int(bank+local,16)
        require(addr == local and base == "00C0" and slot == "0000" and
                block == image[p:p+len(block)] and block and not line[65:].strip().startswith("."),
                f"Bad CPU emission {path.name}:{number}")
        yield p, len(block), int(number), line[65:].strip()


def aliases(root, sources):
    definitions = re.findall(r"^\.DEFINE\s+(\w+)", (root/"src/wram.asm").read_text(), re.M)
    require(len(definitions) == len(set(definitions)), "Duplicate WRAM name")
    tokens = Counter()
    for src in sources:
        tokens.update(re.findall(r"\b\w+\b", re.sub(";.*","",(root/"src"/src).read_text())))
    return {k:tokens[k] for k in definitions}


def observations(output, pc, image):
    for group in GROUPS:
        rows = (read(output/group/"report.json")["instructions"] if group in GROUPS[:2]
                else read(output/group/"starts.json"))
        for row in rows:
            p = int(row["file"],16)
            require(pc.get(p) == row["size"], f"Unknown execution boundary in {group} at {p:X}")
            batches = ([row["observations"]] if group in GROUPS[:2] else row["first_contexts"].values())
            samples = [s for batch in batches for s in batch]
            require(samples and all(s["pc"] & 0x3FFFFF == p and image[p] == s["opcode"] for s in samples),
                    f"Observation mismatch in {group} at {p:X}")
            yield group, p, samples


def flow(image, pc, catalog, sym):
    symbols = {(int(bank+word,16) & 0x3FFFFF, label) for bank,word,label in
               re.findall(r"^([a-f0-9]{2}):([a-f0-9]{4}) (\w+)$", sym, re.M)}
    indirect = {p for p in pc if image[p] in (0x6C,0x7C,0xDC,0xFC)}
    require(len(indirect) == len(catalog["indirect"]) and
            indirect == {offset(r["pc"]) for r in catalog["indirect"] if r.get("contract")},
            "Missing indirect disposition")
    targets = set()
    for p in pc:
        if image[p] == 0x20:
            targets.add((p & ~65535) + int.from_bytes(image[p+1:p+3],"little"))
        if image[p] == 0x22:
            addr = int.from_bytes(image[p+1:p+4],"little")
            if (p,addr) != (0x43F2B,0x7E0A0A):  # runtime trade copy in WRAM
                targets.add(addr & 0x3FFFFF)
    # Use the catalog only for the selected table locations and their banks.
    for a,op,b in catalog["direct"]:
        if op == "slot":
            p = offset(a)
            word = int.from_bytes(image[p:p+2],"little")
            require(word == offset(b) & 65535, f"Slot mismatch at {a}")
            targets.add((offset(b) & ~65535) + word)
    entries = catalog["functions"]
    require(len(entries) == len(targets) and targets <= pc.keys() and
            targets == {offset(r["pc"]) for r in entries if (offset(r["pc"]),r["name"]) in symbols},
            "Missing or unnamed function")
    return len(targets), len(indirect)


def cpu(root, output, image, parts):
    files = sorted({r["source"] for a,b,r in parts if r["kind"] == "cpu"})
    pc = {}
    for src in files:
        for p,n,_,_ in listing((output/src).with_suffix(".lst"),image):
            require(p not in pc, f"Duplicate PC {p:X}")
            pc[p] = n
    check_span(pc,allocation(parts,"cpu"))
    entries, indirect = flow(image,pc,read(output/"integration/catalog.json"),(output/"rs3.sym").read_text())
    names = aliases(root,files)
    observed = {p for group,p,samples in observations(output,pc,image)}
    result = dict(reviewed=len(pc),native_bytes=sum(pc.values()),entries=entries,indirect=indirect,
                  observed=len(observed), observed_bytes=sum(pc[p] for p in observed))
    require(result.items() <= read(output/"integration/report.json")["totals"].items(), "CPU count discrepancy")
    return dict(result, aliases=len(names), used=sum(bool(n) for n in names.values()))


def spc(root, output, image, parts):
    # Independently link the separated ARAM source and examine primary listing
    # positions before including the explicitly reviewed alternate readings.
    start = 0x62AAC
    delta = start-0x200
    pc = {}
    with tempfile.TemporaryDirectory() as tmp:
        stage = Path(tmp)/"driver"
        shutil.copytree(root/"src/spc", stage)
        (stage/"objects").write_text("[objects]\ndriver.o\n")
        subprocess.run(["wla-spc700","-i","-o","driver.o","driver.asm"], cwd=stage,check=True)
        subprocess.run(["wlalink","-i","-S","objects","driver.bin"], cwd=stage,check=True)
        data = (stage/"driver.bin").read_bytes()
        for f in stage.glob("*.lst"):
            for line in f.read_text().splitlines():
                if not line[:28].strip() or line.startswith(";") or line[60:].strip().startswith("."):
                    continue
                p = int(line[:28].split()[-1],16)
                block = bytes.fromhex(line[28:60])
                require(p+delta not in pc and block == data[p:p+len(block)], "SPC listing discrepancy")
                pc[p+delta] = len(block)
    unique = allocation(parts,"spc")
    check_span(pc,unique)
    require(all(image[p] == data[p-delta] for p in unique | allocation(parts,"spc_table")),
            "SPC source mismatch")
    alternate = {delta+int(v,16) for v in read(output/"spc-report.json")["alternate"]}
    require(alternate <= unique-pc.keys(), "Alternate entry outside an operand")
    executions = []
    for side in ("original","rebuilt"):
        entries = set()
        for line in (output/"resources/spc"/side/"visit").read_text().splitlines():
            if line.startswith("pc "):
                _,addr,op = line.split()
                p = int(addr,16)+delta
                require((p in pc or p in alternate) and image[p] == int(op,16), "SPC execution mismatch")
                entries.add(p)
        executions.append(entries)
    require(executions[0] == executions[1] and executions[0], "SPC coverage discrepancy")
    return dict(primary=len(pc), alternate=len(alternate), observed=len(executions[0]), stored=len(unique))


def data_counts(root, output, image, parts):
    stats = read(output/"resources/accounting.json")
    report = read(output/"resource-report.json")
    banks = defaultdict(Counter)
    owners = {}
    pending = bytearray(len(image))
    gaps = []
    for p,q,row in parts:
        kind = row["kind"]
        banks[f"{192+(p>>16):02X}"][kind] += q-p
        if kind == "opaque":
            gaps.append((p,q-p))
        else:
            owners[row["name"]] = (p,q,kind)
        if kind == "resource":
            pending[p:q] = b"R"*(q-p)
    require(gaps == [(offset(addr),size) for addr,size,*_ in
                     read(root/"analysis/dispositions.json")["intervals"]], "Opaque accounting drift")
    totals = Counter()
    for k,v in banks.items():
        totals.update(v)
        b = stats["banks"][k]
        group = ("cpu","spc","replica","resource","opaque")
        require(sum(v.values()) == 65536 and [v[g] for g in group] ==
                [b[g] for g in ("cpu","spc","copies","stored","opaque")] and b["other"] ==
                sum(n for g,n in v.items() if g not in group), f"Bank {k} count discrepancy")
    require(totals == Counter(read(output/"progress.json")["bytes"]), "Physical count discrepancy")
    counts, sizes = Counter(), Counter()
    for key,r in report["records"].items():
        p = offset(r["at"])
        q = p+r["size"]
        require(q > p and pending[p:q] == b"R"*(q-p) and sha(image[p:q]) == r["sha256"],
                f"Invalid record {key}")
        pending[p:q] = bytes(q-p)
        name = key.split("/")[0]
        counts[name] += 1
        sizes[name] += q-p
    require(not any(pending), "Unaccounted resource bytes")
    require(counts.keys() == report["families"].keys() and
            {k for k,v in stats["families"].items() if v["stored"]} == counts.keys(), "Family mismatch")
    views = 0
    for k,v in stats["families"].items():
        if k in counts:
            require((v["records"],v["stored"]) == (counts[k],sizes[k]), f"Resource count for {k}")
        else:
            require(owners[k][2] == "table", f"Missing table owner {k}")
            views += v["records"]
    require({k for k,v in owners.items() if v[2]=="replica"} == report["replicas"].keys(),
            "Replica owners differ")
    for name,r in report["replicas"].items():
        p,q,kind = owners[r["source"]]
        a,b,_ = owners[name]
        start = p+r["offset"]
        require(kind == "resource" and a == r["start"] and r["size"] == b-a and
                p <= start < start+b-a <= q and image[a:b] == image[start:start+b-a] and
                sha(image[a:b]) == r["sha256"], f"Unverified copy at {a:X}")
    test = read(output/"variant/report.json")
    changed = (output/"variant/opening.sfc").read_bytes()
    require(test["input"] == test["restored"] == sha(image) and test["variant"] == sha(changed)
            and len(changed) == len(image) and test["changed_pixels"] == 12 and
            [i for i,(x,y) in enumerate(zip(image,changed)) if x != y] == [0xFFDC,0xFFDE,0x3C1436],
            "Event proof mismatch")
    tested = {key for f in stats["families"].values() for key in f["edits"]}
    return dict(banks=len(banks),spans=len(parts),stored=totals,opaque_intervals=len(gaps),
                families=len(counts),records=sum(counts.values()),views=views,
                secondary=len(stats["families"])-len(counts),edits=sorted(tested),
                native_questions=len(read(root/"analysis/queue.json")),
                resource_questions=len(read(root/"analysis/resource-issues.json")))


def check(root, output, image):
    require((output/"rs3.sfc").read_bytes() == image, "Different link")
    parts = list(split(read(root/"analysis/ownership.json")))
    result = dict(cpu=cpu(root,output,image,parts), spc=spc(root,output,image,parts),
                  data=data_counts(root,output,image,parts), sha256=sha(image))
    folder = output/"phase6"
    folder.mkdir(exist_ok=True)
    (folder/"census.json").write_text(json.dumps(result,indent=2,sort_keys=True)+"\n")
    print(f"PASS independent reconciliation of {len(parts)} spans, CPU, SPC, evidence and resource counts")


if __name__ == "__main__":
    check(ROOT,ROOT/"build",fixture())
