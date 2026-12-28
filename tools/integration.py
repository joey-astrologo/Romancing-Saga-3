"""Join paired execution reports to the current physical listing. No speculative decoding."""
from bisect import bisect_right
from collections import Counter, defaultdict
import json

from . import battle_rules, bindings, native_report, reconcile
from .cartridge import BANK, BASE, physical, require, sha
from .flow import Instruction, OPS, length, local
from .frontier import queue
from .survey import Sample, reviewed

SURVEYS = ("survey", "opening")
GROUPS = ("menus", "field", "characters", "combat", "persistence", "special", "story", "reach")
CALLS = ("jsr", "jsl")
END = ("rts", "rtl", "rti", "stp", "brk", "cop", "bra", "brl", "jmp", "jml")


def line(image, p, n):
    op, _, mode = OPS[image[p]].partition(" ")
    return Instruction(BASE+p, op, mode, n, int.from_bytes(image[p+1:p+n], "little"))


def observations(data, image, survey=False):
    """Re-derive lengths using each captured P. Ignore historic reviewed flags."""
    for row in data["instructions"] if survey else data:
        p, n = int(row["file"], 16), row["size"]
        ins = line(image, p, n)
        groups = [row["observations"]] if survey else row["first_contexts"].values()
        seen = False
        for entries in groups:
            for raw in entries:
                sample = Sample(**raw)
                require(physical(sample.pc) == p and sample.opcode == image[p] and
                        length(ins.mode, sample.state) == n and p % BANK+n <= BANK,
                        f"Observation mismatch at {BASE+p:06X}")
                seen = True
                yield p, n, sample
        require(seen, "Missing execution context")


def merge(image, refs, spans, groups):
    """Detect conflicting boundaries across scenarios, including two opaque observations."""
    owners = {p+i: (p, n) for p, n in refs.items() for i in range(n)}
    protected = {p for span in spans if span.kind not in ("cpu", "opaque")
                 for p in range(span.start, span.end)}
    live, contexts, modes = {}, defaultdict(set), defaultdict(set)
    summary = {}
    for name, observations_for_group in groups.items():
        starts = set()
        for p, n, s in observations_for_group:
            for q in range(p, p+n):
                require(q not in protected and owners.setdefault(q, (p, n)) == (p, n),
                        f"Overlapping evidence at {BASE+q:06X} from {name}")
            live[p] = n
            starts.add(p)
            contexts[p].add(name)
            modes[p].add((s.e, s.ps & 48, s.dbr, s.direct))
        known = starts & refs.keys()
        summary[name] = dict(observed=len(starts), reviewed=len(known), pending=len(starts-known),
                             bytes=sum(live[p] for p in starts), reviewed_bytes=sum(refs[p] for p in known))
    return live, contexts, modes, summary


def edges(image, lengths):
    """Return direct edges and indexed reader sites. A post-call byte is only a candidate."""
    for p, size in sorted(lengths.items()):
        ins = line(image, p, size)
        if ins.mode in ("vector", "ind", "table"):
            yield p, ins.mode, ins.value
        elif ins.mode in ("rel", "far") or ins.op in ("jsr", "jsl", "jmp", "jml"):
            yield p, ins.op, ins.target
        elif ins.mode == "per":
            yield p, "per", local(ins.pc, ins.pc+size+ins.value)
        elif ins.mode in ("move", "long", "longx"):
            if ins.mode == "move":
                yield p, ins.op, ins.value
            else:
                yield p, "base", ins.value
        if ins.op not in END:
            t = local(ins.pc, ins.pc+size)
            if physical(t) not in lengths:
                yield p, "after-call" if ins.op in CALLS else "fallthrough", t
    for p, addr, name in bindings.vectors(image):
        yield p, "slot", addr


def classify(image, spans, refs, live, modes, names, indexed, generated):
    starts = [s.start for s in spans]
    def owner(p):
        return spans[bisect_right(starts, p)-1]

    lengths = {**refs, **live}
    bodies = {p+i for p, n in lengths.items() for i in range(1, n)}
    indirect, moves, pointers, direct = [], [], [], []
    pending, calls, problems = defaultdict(list), defaultdict(list), []
    for p, kind, addr in edges(image, lengths):
        src = f"{BASE+p:06X}"
        if kind in ("mvn", "mvp"):
            moves.append([src, kind, addr >> 8, addr & 255, sorted(modes[p])])
            continue
        if kind in ("table", "vector", "ind"):
            table = local(BASE+p, addr) if kind == "table" else addr
            indirect.append(dict(pc=src, mode=kind, operand=f"{table:06X}",
                                 observed=p in live, slots=sorted(indexed.get(p, ()))))
            continue
        if kind in ("base", "per"):
            pointers.append((p, kind, addr))
            continue
        try:
            t = physical(addr)
        except ValueError:
            if kind == "jsl" and (BASE+p, addr) in generated:
                direct.append([src, "generated", f"{addr:06X}"])
            else:
                problems.append([src, kind, f"{addr:06X}", "non-ROM"])
            continue
        dest = f"{BASE+t:06X}"
        direct.append([src, kind, dest])
        if kind in CALLS or kind == "slot":
            calls[t].append([src, kind])
        if t not in refs:
            if kind != "after-call" and (t in bodies or owner(t).kind != "opaque"):
                problems.append([src, kind, dest, "inside instruction" if t in bodies else owner(t).name])
            pending[t].append([src, kind])
    bindings.match(image, indirect, refs)
    functions = [dict(pc=f"{BASE+p:06X}", name=names.get(p), reviewed=p in refs,
                      observed=p in live, sources=sites) for p, sites in sorted(calls.items())]
    return dict(direct=direct, indirect=indirect, moves=moves, pointers=pointers,
                conflicts=problems, functions=functions), pending


def partition_report(spans, refs, live, pending, contexts, modes):
    by_bank = {f"{192+b:02X}": Counter() for b in range(64)}
    for p in refs:
        by_bank[f"{192+p//BANK:02X}"]["reviewed"] += 1
    for p in live:
        bank = by_bank[f"{192+p//BANK:02X}"]
        bank["observed"] += 1
        bank["reviewed_observed" if p in refs else "pending"] += 1
    for p in pending:
        by_bank[f"{192+p//BANK:02X}"]["destinations"] += 1
    evidence = sorted((live.keys()-refs.keys()) | pending.keys())
    gaps = []
    for s in spans:
        bank = by_bank[f"{192+s.start//BANK:02X}"]
        bank[s.kind+"_bytes"] += s.size
        if s.kind != "opaque":
            continue
        lo = bisect_right(evidence, s.start-1)
        hi = bisect_right(evidence, s.end-1)
        entries = evidence[lo:hi]
        gaps.append(dict(start=f"{BASE+s.start:06X}", size=s.size, observed=sum(p in live for p in entries),
                         destinations=sum(p in pending for p in entries),
                         groups=sorted({g for p in entries for g in contexts[p]})))
    require(len(by_bank) == 64 and all(sum(n for k, n in v.items() if k.endswith("_bytes")) == BANK
                                      for v in by_bank.values()), "Incomplete bank report")
    work = [dict(pc=f"{BASE+p:06X}", sources=pending.get(p, []), size=live.get(p),
                 groups=sorted(contexts[p]), modes=sorted(modes[p])) for p in evidence]
    return by_bank, gaps, work


def analyze(folder, output, image, spans, sources, records=()):
    refs, names = reviewed(output, spans)
    inputs = {}
    def load(group):
        path = output/group/("report.json" if group in SURVEYS else "starts.json")
        require(path.exists(), f"Run make {group} before integration")
        raw = path.read_bytes()
        inputs[group] = sha(raw)
        return observations(json.loads(raw), image, group in SURVEYS)
    groups = {group: load(group) for group in sources}
    live, contexts, modes, summary = merge(image, refs, spans, groups)
    indexed = defaultdict(set)
    work_ram, generated, resumes = {}, set(), {}
    if "reach" in sources:
        routes = json.loads((output/"reach/report.json").read_text())["routes"]
        for case, entry in routes.items():
            if case == "normal":
                resumes = {s: entry[s]["interrupts"] for s in ("original", "rebuilt")}
                require(entry.get("dispatch"), "Missing C1 presentation probe")
                for pc, selector, target in entry["dispatch"]:
                    # Track the ROM word actually selected, separate from the WRAM JMP operand.
                    require(pc in (0xC13ADE, 0xC165AC), "Unexpected presentation transfer")
                    slot = 0xC1B2CB+4*selector if pc == 0xC13ADE else 0xC10000+selector
                    indexed[physical(pc)].add((selector, slot, target))
            if "generated" in entry["outcome"]:
                stub = entry["outcome"]["generated"]
                require(stub["calls"] and stub["entry"] == 0x7E0A0A and stub["caller"] == 0xC43F2B,
                        "Unknown generated routine")
                generated.add((stub["caller"], stub["entry"]))
            for side in ("original", "rebuilt"):
                for pc, x, slot, target in entry[side]["indexed"]:
                    indexed[physical(pc)].add((x, slot, target))
                if entry["probe"] not in ("region", "commerce", "extra_menus"):
                    work_ram[case+"/"+side] = entry[side]["wram"]
    catalog, pending = classify(image, spans, refs, live, modes, names, indexed, generated)
    catalog["weapon_defaults"] = battle_rules.weapon_defaults(image[0x3E379F:0x3E37FF],
                                                             image[0x3E0F00:0x3E1D00])
    catalog["alternate_action_fields"] = battle_rules.alternate_actions(image)
    by_bank, gaps, work = partition_report(spans, refs, live, pending, contexts, modes)
    if "reach" in sources:
        reconcile.transfers(image, refs, catalog, resumes)
        reconcile.moves(catalog)
    catalog["contracts"] = reconcile.contracts(records, image, spans, refs, modes, catalog)
    reconcile.leads(image, refs, spans, catalog, gaps)
    for row in catalog["isolated_sections"]:
        row["observed"] = physical(int(row["pc"], 16)) in live
    groups = reconcile.ownership(image, spans, refs, live, catalog, gaps)
    known = live.keys() & refs.keys()
    totals = dict(entries=len(catalog["functions"]),
                  unnamed_entries=sum(not f["name"] for f in catalog["functions"]),
                  unresolved_slots=sum(i.get("table_pending", 0) for i in catalog["indirect"]),
                  contracts=len(catalog["contracts"]),
                  contract_bytes=sum(x["size"] for x in catalog["contracts"]),
                  isolated_sections=len(catalog["isolated_sections"]),
                  observed=len(live), reviewed_observed=len(known), pending=len(live)-len(known),
                  observed_bytes=sum(live.values()), reviewed_observed_bytes=sum(refs[p] for p in known),
                  reviewed=len(refs), native_bytes=sum(refs.values()), opaque=sum(g["size"] for g in gaps),
                  destinations=len(pending), indirect=len(catalog["indirect"]), moves=len(catalog["moves"]),
                  conflicts=len(catalog["conflicts"]), additional_wram=sum(map(len, work_ram.values())),
                  generated_sites=len(generated),
                  bound_indirect=sum(bool(x.get("contract")) for x in catalog["indirect"]),
                  table_backed=sum(bool(x["tables"]) for x in catalog["indirect"]),
                  unbound_indexed=sum(x["mode"] == "table" and not x["tables"] for x in catalog["indirect"]))
    for key, value in dict(catalog=catalog, work=work, gaps=gaps).items():
        (folder/f"{key}.json").write_text(json.dumps(value, separators=(",", ":"))+"\n")
    return dict(observed_sections=sorted(s.name for s in spans if s.kind=="cpu" and s.start in live),
                inputs=inputs, totals=totals, groups=summary, subsystems=groups, banks=by_bank, wram=work_ram, generated=sorted(generated))


def check(root, output, image, spans, *, strict=False):
    folder = output/"integration"
    folder.mkdir(exist_ok=True)
    report = folder/"report.json"
    report.unlink(missing_ok=True)
    records = json.loads((root/"analysis/contracts.json").read_text())
    results = analyze(folder, output, image, spans, SURVEYS+GROUPS, records)
    results["investigations"] = queue(root/"analysis/queue.json")
    report.write_text(json.dumps(results, sort_keys=True, indent=2)+"\n")
    require(not results["totals"]["conflicts"], "Native reference conflicts in integration/catalog.json")
    (folder/"coverage.md").write_text(native_report.render(results))
    if strict:
        native_report.verify(results["totals"])
    print("PASS 64-bank integration", results["totals"])
