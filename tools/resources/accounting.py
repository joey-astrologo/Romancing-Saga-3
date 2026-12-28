"""Close the physical ledger against independent native, resource and runtime evidence."""
from collections import Counter, defaultdict
import json

from ..cartridge import BASE, SHA256, SIZE, bus, sha, require
from . import archive, audio, background
from .packing import Reader, read_lz, pack_lz


def read(path):
    return json.loads(path.read_text())


def candidates(image):
    """Check the page replica and the remaining unindexed stream."""
    s = Reader(image, 0xD0C21, 0xD1061)
    for _ in range(16):
        p = s.p
        fields = background.read_page(s)
        require(background.pack_page(fields, fields["spill"]) == image[p:s.p], "Unindexed page mismatch")
    require(s.p == s.end and image[0xD0C21:s.end]==image[0xD1061:0xD14A1], "Page replica extent")
    s = Reader(image, 0x18DC00, 0x18DE44)
    raw, plan = read_lz(s)
    require(s.p == s.end and len(raw) == 2048 and pack_lz(raw, plan) == image[0x18DC00:s.end],
            "Unindexed map mismatch")
    return {"D8:DC00": (580, 1)}


def exceptions(image, spans, review, blocks, decoded):
    rows, rules = review["intervals"], review["rules"]
    gaps = [s for s in spans if s.kind == "opaque"]
    require(review["rom"] == SHA256 and [(r[0], r[1]) for r in rows] ==
            [(bus(s.start), s.size) for s in gaps], "Stale opaque interval review")
    require({r[2] for r in rows} == rules.keys(), "Missing or stale disposition rule")
    totals = defaultdict(Counter)
    consumed = Counter()
    found = set()
    for s, (address, size, key, *extra) in zip(gaps, rows):
        rule = rules[key]
        status = rule["status"]
        require(status in ("open", "recognized", "uniform", "decoded", "private") and
                rule["evidence"].strip() and rule["next"].strip(), f"Incomplete disposition at {address}")
        require((status == "uniform") == (image[s.start:s.end] == b"\xff"*size),
                f"Incorrect FF classification at {address}")
        require((status == "private") == (key in ("audio", "resident")), "Private classification")
        if key == "audio":
            require(len(extra) == 1 and extra[0] in blocks, "Missing audio dependency")
            start, end = blocks[extra[0]]
            require(start <= s.start < s.end <= end, f"Audio boundary at {address}")
            consumed[extra[0]] += size
        else:
            require(not extra, "Unexpected dependency")
        if status == "decoded":
            require(address in decoded and decoded[address][0] == size, "Unverified decode")
            totals[status]["records"] += decoded[address][1]
            found.add(address)
        totals[status]["bytes"] += size
        totals[status]["intervals"] += 1
    require(found == decoded.keys(), "Missing candidate disposition")
    require(consumed == {key: q-p for key, (p, q) in blocks.items()}, "Incomplete private block")
    return totals


def edits(folder):
    def report(name):
        return read(folder/name/"report.json")
    proof = report("codec")["edit"]
    require(proof["rollback"] == SHA256, "Missing codec rollback")
    keys = [proof["key"], report("pictures")["effects"]["edit"], report("residual")["edit"],
            *report("fonts")["edits"]]
    keys.extend(report(name)["edited"] for name in "maps film combat party trade army gear graphics".split())
    require(len(set(keys)) == len(keys), "Repeated edit proof")
    return set(keys)


def families(image, spans, report, fields, glossary, observed, tested):
    records = report["records"]
    stats = report["families"]
    require(fields.keys() == records.keys(), "Resource index drift")
    for v in archive.views(image, spans):
        require(v.key not in fields and v.pack(v.fields) == image[v.start:v.end], "Secondary view mismatch")
        fields[v.key] = v.fields
        records[v.key] = dict(at=bus(v.start), readers=v.readers, size=v.end-v.start)
        f = stats.setdefault(v.family, dict(step=v.step, records=0, stored=0, banks={}))
        require(not f["stored"], "Secondary family collision")
        f["records"] += 1
    require(glossary.keys() <= stats.keys() and tested <= records.keys(), "Unknown glossary or proof")
    names, readers, verified = defaultdict(set), defaultdict(set), defaultdict(list)
    by_bank = defaultdict(Counter)
    for key, values in fields.items():
        family = key.split("/")[0]
        r = records[key]
        names[family].update(values)
        readers[family].update(r["readers"])
        if stats[family]["stored"]:
            by_bank[r["at"][:2]]["starts"] += 1
        if key in tested:
            verified[family].append(key)
    for family, f in stats.items():
        notes = glossary.get(family, {})
        require(notes.keys() <= names[family] and all(v.strip() for v in notes.values()),
                f"Stale field documentation for {family}")
        f.update(fields=sorted(names[family]), documented=sorted(notes), readers=sorted(readers[family]),
                 observed=sorted(readers[family] & observed), edits=sorted(verified[family]))
        for bank, n in f["banks"].items():
            by_bank[bank]["stored"] += n
    return stats, by_bank


def summarize(group):
    readers, hits = set(), set()
    counts = Counter()
    for f in group:
        counts.update(dict(physical=f["records"] if f["stored"] else 0, stored=f["stored"],
                           secondary=0 if f["stored"] else f["records"], fields=len(f["fields"]),
                           documented=len(f["documented"]), edits=len(f["edits"])))
        readers.update(f["readers"])
        hits.update(f["observed"])
    return dict(physical=counts["physical"], stored=counts["stored"], secondary=counts["secondary"],
                fields=counts["fields"], documented=counts["documented"], readers=len(readers),
                observed=len(hits), edits=counts["edits"])


def render(data):
    lines = ["# Japanese Rev 1 · Reconciled resource coverage", "",
             "Generated by `make accounting` from the verified Japanese build and regression evidence. "
             "See [resource findings](phase5.md), [completion review](phase6.md) and [native coverage](coverage.md).", "",
             "Physical records decoded and rebuilt exactly. Views reproduce existing assembly tables "
             "and contribute zero additional bytes. Each family counts a top-level field once. "
             "Docs counts only entries in the checked [field glossary](../analysis/structures.json). "
             "Readers are distinct named consumers. Hits count those entries seen in the paired "
             "65816 suite, without assuming a particular ID was read. Edits count individual IDs "
             "from the core regression. See [the workshop](editing.md) for additional edits and event proofs.", ""]
    def table(header, rows):
        lines.extend(["| " + " | ".join(header) + " |", "|" + "---|"*len(header)])
        for row in rows:
            lines.append("| " + " | ".join(f"{v:,}" if type(v) is int else v for v in row) + " |")
        lines.append("")
    stats = data["families"]
    header = ["Physical", "Bytes", "Views", "Fields", "Docs", "Readers", "Hits", "Edits"]
    table(["Step"]+header, [[name, *v.values()] for name, v in data["steps"].items()])
    lines.extend(["## Opaque intervals", "", "Decoded candidates lack reader evidence. "
                  "Uniform runs are unproven fill. See [dispositions](../analysis/dispositions.json).", ""])
    table(["Status", "Intervals", "Bytes"], [[k, v["intervals"], v["bytes"]]
                                            for k, v in sorted(data["exceptions"].items())])
    lines.extend(["## Bank totals", "", "Starts count physical resource IDs by first byte. "
                  "Stored bytes split at bank boundaries. Other data includes assembly tables, "
                  "scripts, header, vectors and SPC tables. Copies are verified replicas.", ""])
    table(["Bank", "65816", "SPC", "Other data", "Starts", "Resources", "Copies", "Opaque"],
          [[k, *v.values()] for k, v in sorted(data["banks"].items())])
    lines.extend(["## Family totals", ""])
    table(["Step", "Family"]+header, [[f["step"], k, *summarize([f]).values()] for k, f in sorted(stats.items())])
    return "\n".join(lines)


def evidence(root, output):
    inputs = read(output/"manifest.json")["inputs"]
    for folder, pattern in (("tests/mesen", "*.lua"), ("analysis", "*.json")):
        for path in (root/folder).glob(pattern):
            inputs[str(path.relative_to(root))] = sha(path.read_bytes())
    for path in [output/"integration/report.json", output/"integration/gaps.json",
                 output/"resources/inventory.json", output/"resource-report.json",
                 *(output/"resources").glob("*/report.json")]:
        inputs[str(path.relative_to(output))] = sha(path.read_bytes())
    return sha(json.dumps(inputs, sort_keys=True).encode())


def check(root, output, image, spans, fresh=False):
    source, folder = root/"analysis", output/"resources"
    stamp = folder/"accounting.json"
    digest = evidence(root, output)
    require(fresh or (stamp.exists() and read(stamp).get("evidence") == digest),
            "Missing or stale accounting evidence. Run make regression")
    index = read(folder/"inventory.json")
    integration = read(output/"integration/report.json")
    gaps = read(output/"integration/gaps.json")
    t = integration["totals"]
    require(index["ledger"] == sha((source/"ownership.json").read_bytes()) and index["rom"] == SHA256
            and t["observed"] == t["reviewed_observed"] and not (t["conflicts"] or t["destinations"]),
            "Stale ledger or unresolved native evidence")
    for review in (index["gaps"], gaps):
        require([(g["start"], g["size"]) for g in review] ==
                [(bus(s.start).replace(":", ""), s.size) for s in spans if s.kind == "opaque"],
                "Re-run discovery and native integration")
    blocks = audio.inventory(image)
    spc = read(folder/"spc/report.json")
    require(blocks == spc["blocks"], "Stale SPC inventory")
    private = {f"{b['family']}/{b['slot']:02X}": (b["start"], b["end"]) for b in blocks
               if b["family"] in ("Sample", "Set", "Extra") or b["family"] == "Bootstrap" and b["slot"] in (1, 2)}
    remaining = exceptions(image, spans, read(source/"dispositions.json"), private, candidates(image))
    issues = read(source/"resource-issues.json")
    require(all(0 <= int(i["at"],16)-BASE < SIZE and i["evidence"] and i["next"] for i in issues),
            "Incomplete issue")
    archive.audit(output, spans, image)
    stats, counts = families(image, spans, read(output/"resource-report.json"), read(output/"resources.json"),
                             read(source/"structures.json"), set(integration["observed_sections"]), edits(folder))
    banks = {}
    for bank, b in sorted(index["banks"].items()):
        n = counts[bank]
        others = sum(v for k, v in b.items() if k not in ("cpu","spc","resource","replica","opaque"))
        require(n["stored"] == b.get("resource", 0) and sum(b.values()) == 65536, "Bank total mismatch")
        banks[bank] = dict(cpu=b.get("cpu",0), spc=b.get("spc",0), other=others, starts=n["starts"],
                           stored=n["stored"], copies=b.get("replica",0), opaque=b.get("opaque",0))
    steps = {s:summarize(f for f in stats.values() if f["step"] == s) for s in sorted({f["step"] for f in stats.values()})}
    steps["Total"] = summarize(stats.values())
    total = steps["Total"]
    require(len(banks) == 64 and sum(b["starts"] for b in banks.values()) == total["physical"] and
            sum(v["bytes"] for v in remaining.values()) == t["opaque"], "Coverage mismatch")
    data = dict(evidence=digest, rom=SHA256, banks=banks, steps=steps, families=stats, exceptions=remaining, padding=0,
                investigations=len(issues), native_issues=len(integration["investigations"]), cpu=t,
                spc_starts=read(output/"spc-report.json")["starts"], spc_observed=spc["starts"],
                private_blocks=len(private))
    stamp.write_text(json.dumps(data, sort_keys=True, indent=2)+"\n")
    (folder/"coverage.md").write_text(render(data))
    print(f"PASS {len(stats)} families, {total['physical']} physical units, {total['secondary']} views, "
          f"{total['edits']} edit proofs, {len(gaps)} dispositions")
