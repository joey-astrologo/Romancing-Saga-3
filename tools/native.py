"""Cross-index reviewed WLA source, traces, named WRAM and outstanding transfers."""
from bisect import bisect_right
from collections import Counter, defaultdict
import re

from .cartridge import BASE, bus, physical, require
from .flow import Instruction, OPS


def catalog(image, spans, refs, names, report, root):
    starts = [s.start for s in spans]
    def owner(p):
        return spans[bisect_right(starts, p)-1]

    def address(pc):
        try:
            return physical(pc)
        except ValueError:
            return None

    observed = Counter()
    for i in report["instructions"]:
        observed[int(i["file"], 16)] += sum(o["hits"] for o in i["observations"])
    live = set(observed)
    sections = {}
    modules = defaultdict(Counter)
    targets, unresolved, indirect, conflicts = defaultdict(list), defaultdict(list), [], []
    for span in spans:
        if span.kind == "cpu":
            sections[span.name] = dict(source=span.source, entry=bus(span.start), starts=0,
                                       size=span.size, observed=0, exits=[])
    for p in sorted(live-refs.keys()):
        require(owner(p).kind == "opaque", f"Unreviewed start inside owned source at {bus(p)}")
    generated = {}
    for p, size in sorted(refs.items()):
        s = owner(p)
        section = sections[s.name]
        section["starts"] += 1
        section["observed"] += int(p in live)
        modules[s.source].update(starts=1, size=size, observed=int(p in live),
                                 observed_bytes=size*int(p in live))
        op, _, mode = OPS[image[p]].partition(" ")
        ins = Instruction(BASE+p, op, mode, size, int.from_bytes(image[p+1:p+size], "little"))
        if op in ("rts", "rtl", "rti"):
            section["exits"].append([bus(p), op, observed.get(p, 0)])
        if mode in ("ind", "vector", "table"):
            indirect.append([bus(p), op, mode, f"{ins.value:04X}", observed.get(p, 0)])
            continue
        if mode not in ("rel", "far") and op not in ("jsr", "jsl", "jmp", "jml"):
            continue
        t = address(ins.target)
        dest = f"{ins.target:06X}"
        source = [bus(p), op, s.name]
        if op in ("jsr", "jsl"):
            targets[dest].append(source)
        if p == 0x43F2B and op == "jsl" and ins.target == 0x7E0A0A:
            generated[dest] = dict(creator=s.name, probe="reach/buy")
            continue
        if t not in refs:
            if t is not None and owner(t).kind != "opaque":
                conflicts.append([bus(p), dest, owner(t).name])
            unresolved[dest].append(source)
    calls = {}
    for key in sorted(targets.keys() | report["calls"].keys()):
        pc = address(int(key, 16))
        calls[key] = dict(symbol=names.get(pc), reviewed=pc in refs, static=targets.get(key, []),
                          executed=report["calls"].get(key, []))
    registers = {}
    for line in (root/"src/wram.asm").read_text().splitlines():
        found = re.match(r"\.DEFINE\s+(\w+)\s+\$([0-9A-Fa-f]+)", line)
        if found:
            name, raw = found.groups()
            registers[name] = dict(offset=raw, users=[])
    for src in sorted(modules):
        text = (root/"src"/src).read_text().splitlines()
        counts = Counter(token for line in text for token in
                         re.findall(r"\b\w+\b", line.split(";")[0]) if token in registers)
        for name, count in counts.items():
            registers[name]["users"].append([src, count])
    schedule = {}
    for entry, last, resumed in ((0x695,0x6A5,1), (0x6AA,0x6D5,117),
                                 (0x6D6,0x6E6,3), (0x6EB,0x713,210)):
        lo, hi = BASE+entry, BASE+last
        inbound = [[a, b, n] for a,k,b,n in report["edges"] if k=="jsr" and lo<=int(b,16)<=hi]
        returns = [[b, n] for a,k,b,n in report["edges"] if k=="rts" and int(a,16)==hi]
        require(sum(n for _, n in returns) == resumed, "Changed frame service exits")
        schedule[bus(entry)] = dict(callers=inbound, returns=returns)
    return dict(modules=modules, sections=sections, calls=calls, wram=registers,
                unreviewed_targets=unresolved, generated=generated, indirect=indirect, conflicts=conflicts,
                schedule=schedule)
