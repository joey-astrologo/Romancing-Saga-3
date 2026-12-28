"""Link independently written contracts to actual entry states and to the call graph."""
from collections import Counter, defaultdict
import json
import re
import shutil
import subprocess
import tempfile
from pathlib import Path

from .. import spc
from ..cartridge import BASE, fixture, ledger, require
from ..integration import END
from ..opcodes import OPS
from ..reconcile import subsystem
from . import census

# External destinations in addition to local returns. FC/F0-style aliases
# and indirect JMP are not evidence that a particular handler ran.
TAILS = {
    "TickEventVm": {"C01BC6", "C03783"},
    "PopEventRange": {"C03783"},
    "ApplyLegendWave": {"FF476A"},
    "DispatchBattleCommand": {"indirect"},
}
LEGACY_SAVES = {
    "StoreSlotWithSum": "Save P and X around the sum and store loop",
    "ExchangeApuToken": "Save P around port polling",
    "ReadEventFlag": "Restore X and P before choosing the nibble",
}
STACK = set("pha phb phd phk php phx phy pea pei per pla plb pld plp plx ply tcs txs".split())


def check_claim(row, facts, fields):
    for key in fields:
        value = row.get(key)
        require(isinstance(value,str) and len(value.strip())>=6 and value.strip().lower() not in
                ("unknown","pending","unverified"), f"Incomplete {key} for {row['name']}")
    require((row["name"],row["at"],row["end"]) == (facts["name"],facts["at"],facts["end"])
            and row["caller"] in {v[0] for v in facts["callers"]}
            and row["mode"] in facts["modes"], f"Bad entry evidence for {row['name']}")
    require(facts["returns"] and set(facts["tails"]) == TAILS.get(row["name"],set()),
            f"Unexpected exit for {row['name']}")


def modes(output, pc, image):
    result = defaultdict(set)
    groups = defaultdict(set)
    for g,p,batch in census.observations(output,pc,image):
        groups[p].add(g)
        for s in batch:
            result[p].add((s["e"], s["ps"] & 48, s["dbr"], s["direct"]))
    return {p:list(map(list,sorted(v))) for p,v in result.items()},groups


def graph(spans, image, pc, catalog):
    """Use physical sections as containers, never assume one function per section."""
    sections,owner = {},{}
    for s in spans:
        if s.kind != "cpu":
            continue
        key = s.name
        row = sections[key] = dict(group=subsystem(s.source),source=s.source,at=f"{BASE+s.start:06X}",
            end=f"{BASE+s.end:06X}",calls=[],incoming=[],branches=[],returns=[],stack=[],indirect=[])
        p = s.start
        while p<s.end:
            op = OPS[image[p]].split()[0]
            addr = f"{BASE+p:06X}"
            owner[addr] = key
            if op in ("rts","rtl","rti","stp","brk","cop"):
                row["returns"].append([addr,op])
            if op in STACK:
                row["stack"].append([addr,op])
            p += pc[p]
        require(p==s.end,f"Bad section {key}")
        if op not in END and p in pc:
            row["branches"].append([addr,"next",row["end"]])
    for a,k,b in catalog["direct"]:
        if k!="slot":
            row = sections[owner[a]]
            if k in ("jsr","jsl","generated"):
                row["calls"].append([a,k,b])
            elif owner[a]!=owner[b]:
                row["branches"].append([a,k,b])
        if b in owner and owner.get(a)!=owner[b]:
            sections[owner[b]]["incoming"].append([a,k,b])
    for row in sections.values():
        for a,k,b in row["branches"]:
            if k=="next":
                sections[owner[b]]["incoming"].append([a,k,b])
    for r in catalog["indirect"]:
        sections[owner[r["pc"]]]["indirect"].append(r)
    return sections,owner


def cpu_claims(root, sections, entries, legacy):
    checked = []
    for r in legacy + [d for d in census.read(root/"analysis/routines.json") if len(d["at"])==6]:
        entry = entries[r["at"]]
        block = sections[r["name"]]
        exits = block["returns"]
        tails = {v[2] for v in block["branches"]}
        if any(d["mode"]=="ind" for d in block["indirect"]):
            tails.add("indirect")
        near = r["name"] not in ("SubmitSoundCommand","RunTransferFrame")
        exit_op = "rts" if near else "rtl"
        require(all(op==exit_op for _,op in exits) and entry["observed"] and entry["reviewed"]
                and entry["name"]==r["name"], f"Invalid return or entry for {r['name']}")
        fields = ["purpose","inputs","result","effects","clobbers","stack"]
        if r in legacy:
            notes = LEGACY_SAVES.get(r["name"], "No explicit pushes beyond calls")
            require(r["name"] in LEGACY_SAVES or not block["stack"], "Review legacy stack")
            r = dict(r,end=block["end"],stack=notes,clobbers="See effects")
        facts = dict(block,name=r["name"],callers=entry["sources"],modes=entry["modes"],tails=sorted(tails))
        check_claim(r,facts,fields)
        checked.append(dict(r,group=block["group"],source=block["source"],returns=exits,
                            tails=sorted(tails),calls=block["calls"],observed=True,exit=exit_op))
    return checked


def driver_symbols(root, data, commands):
    with tempfile.TemporaryDirectory() as tmp:
        folder = Path(tmp)/"spc"
        shutil.copytree(root/"src/spc",folder)
        (folder/"objects").write_text("[objects]\ndriver.o\n")
        subprocess.run(["wla-spc700","-i","-o","driver.o","driver.asm"],cwd=folder,check=True)
        subprocess.run(["wlalink","-S","-i","objects","driver.bin"],cwd=folder,check=True)
        spc.validate_listing(folder,data,commands)
        labels = re.findall(r"^00:([0-9a-f]{4}) (\w+)$",(folder/"driver.sym").read_text(),re.M)
        return {n:int(v,16) for v,n in labels}


def audio(root, output, image):
    data = spc.program(image)
    commands = spc.walk(data)
    symbols = driver_symbols(root,data,commands)
    locations = {name:f"spc/{f.name}" for f in sorted((root/"src/spc").glob("*.asm"))
                 for name in re.findall(r"^(\w+):",f.read_text(),re.M)}
    live = {int(line.split()[1],16) for line in
            (output/"resources/spc/original/visit").read_text().splitlines() if line.startswith("pc ")}
    incoming,edges = defaultdict(list),[]
    for table,n in spc.VECTORS.items():
        for p in range(table,table+n*2,2):
            v = spc.vector(data,p)
            if v:
                incoming[v].append([f"{p:04X}","slot"])
    for p,c in commands.items():
        q = c.target()
        if q is not None:
            op = c.template.split()[0]
            edges.append([f"{p:04X}",op,f"{q:04X}"])
            if op=="call":
                incoming[q].append([f"{p:04X}",op])
    result = []
    rows = [d for d in census.read(root/"analysis/routines.json") if len(d["at"])==4]
    for row in rows:
        a,b = (int(row[k],16) for k in ("at","end"))
        name = row["name"]
        require(symbols[name]==a and a in commands and b in commands and a<b and data[b-1]==0x6F,
                f"SPC span changed for {name}")
        p = a
        while p<b:
            p = commands[p].end
        require(p==b, "Partial SPC instruction")
        exits = [[f"{v:04X}","ret"] for v,c in commands.items() if a<=v<b and c.op==0x6F]
        links = [e for e in edges if row["at"]<=e[0]<row["end"]]
        tails = [t for _,k,t in links if k!="call" and not row["at"]<=t<row["end"]]
        facts = dict(row,callers=incoming[a],returns=exits,tails=tails,modes=["P=0"])
        check_claim(row,facts,["purpose","inputs","result","clobbers","stack","effects"])
        result.append(dict(row,group="SPC700",source=locations[name],returns=exits,tails=tails,
                           calls=[e for e in links if e[1]=="call"],observed=a in live,exit="ret"))
    names = {v:k for k,v in symbols.items() if v in commands}
    index = {f"{p:04X}":dict(name=names.get(p),sources=v,observed=p in live)
             for p,v in incoming.items()}
    return result,dict(edges=edges,entries=index)


def tally(rows):
    seen,claimed = set(),set()
    groups = defaultdict(Counter)
    for r in rows:
        a,b = (int(r[k],16) for k in ("at","end"))
        bias = spc.BIAS if r["group"]=="SPC700" else -BASE
        claim = set(range(a+bias,b+bias))
        require(claim and r["name"] not in seen and not claim & claimed,
                f"Duplicate contract or overlapping credit {r['name']}")
        seen.add(r["name"])
        claimed.update(claim)
        groups[r["group"]].update(contracts=1,bytes=len(claim),observed=int(r["observed"]))
    return dict(groups=groups,contracts=len(seen),bytes=len(claimed))


def describe(row):
    mode = row["mode"]
    if isinstance(mode,str):
        return mode
    e,m,db,dp = mode
    return f"E={e} A{8 if m&32 else 16} I{8 if m&16 else 16} DBR={db:02X} D={dp:04X}"


def check(root, output, image):
    require(image==(output/"rs3.sfc").read_bytes(),"Unmatched link")
    folder = output/"phase6"
    folder.mkdir(exist_ok=True)
    catalog = census.read(output/"integration/catalog.json")
    spans = ledger(root/"analysis/ownership.json")
    pc = {p:n for f in sorted((output/"code").glob("*.lst")) for p,n,_,_ in census.listing(f,image)}
    states,contexts = modes(output,pc,image)
    sections,owner = graph(spans,image,pc,catalog)
    entries = {}
    for r in catalog["functions"]:
        p = census.offset(r["pc"])
        s = owner[r["pc"]]
        entries[r["pc"]] = dict(r,section=s,internal=r["pc"]!=sections[s]["at"],
                                 modes=states.get(p,[]),scenarios=sorted(contexts[p]))
    rows = cpu_claims(root,sections,entries,catalog["contracts"])
    driver,spc_graph = audio(root,output,image)
    rows += driver
    expected = census.read(root/"analysis/contracts.json")+census.read(root/"analysis/routines.json")
    require(len(rows)==len(expected) and {r["name"] for r in rows}=={r["name"] for r in expected},
            "Unaccounted claim")
    counts = tally(rows)
    require({s["group"] for s in sections.values()}|{"SPC700"}==set(counts["groups"]),
            "Missing subsystem")
    index = dict(counts,rows=rows,sections=sections,entries=entries,driver=spc_graph,
                 resumes=catalog["synthetic_returns"])
    (folder/"routines.json").write_text(json.dumps(index,sort_keys=True)+"\n")
    (folder/"routines.md").write_text(reference(rows,entries,sections,owner))
    print("PASS contracts",counts["contracts"],counts["bytes"],"bytes across",len(counts["groups"]),
          "groups. Indexed",len(entries),"CPU destinations including",
          sum(e["internal"] for e in entries.values()),"internal entries and",len(spc_graph["entries"]),
          "driver call or slot destinations")


def reference(rows,entries,sections,owner):
    out = ["# Routine reference","","Numbers are hexadecimal except widths. Entry state is a witnessed CPU "
           "context or the driver's page-zero convention. Assume binary arithmetic on CPU entry. "
           "Volatile flags include N, Z, C and V unless preserved explicitly. Calls below are static.",
           "", "## Reviewed contracts",""]
    for row in sorted(rows,key=lambda r:(r["group"],r["at"])):
        state = "observed entry" if row["observed"] else "static entry"
        out.extend([f"### {row['name']} · {row['group']}", "",
                    f"[{row['at']} to {row['end']} exclusive](../../src/{row['source']}) · {state} · "
                    f"caller {row['caller']} · {describe(row)} · {row['exit'].upper()}","",
                    row["purpose"]+".",""])
        for key in ("inputs","result","clobbers","effects","stack","limits"):
            if key in row:
                out.append(f"* **{key.title()}** {row[key].rstrip('.')}.")
        out.extend(["* **Calls** "+(", ".join(owner.get(b,b) for _,_,b in row["calls"]) or "None direct"),
                    "* **Other exits** "+(", ".join(row["tails"]) or "None"),""])
    out.extend(["## Static CPU destinations","","An internal label need not be a standalone subroutine.",
                "","PC | Entry | Physical section | Sources | Scenarios","---|---|---|---|---"])
    for p,r in sorted(entries.items()):
        src = sections[r["section"]]["source"]
        out.append(f"{p} | [{r['name']}](../../src/{src}) | {r['section']} | "
                   f"{len(r['sources'])} | {', '.join(r['scenarios']) or 'unobserved'}")
    return "\n".join(out)+"\n"


if __name__=="__main__":
    check(census.ROOT,census.ROOT/"build",fixture())
