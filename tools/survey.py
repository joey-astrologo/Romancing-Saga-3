"""Observed 65816 starts, actual transitions, candidate source and review queue."""
from collections import Counter, defaultdict
from dataclasses import asdict, dataclass
import json
import os
from pathlib import Path
import subprocess
import tempfile
import time

from . import frontier, mesen
from .audit import listing
from .cartridge import BANK, BASE, bus, physical, require, sha, verify
from .flow import Graph, Instruction, OPS, State, length, local
from .pilot import reassemble


def capture(image, script, folder, refresh=False, opening=False, *, fixture=False, scenario=None, timeout=60,
            seed=None, save=False, sram=None, power="Random"):
    verify(image)
    return _capture(image,script,folder,refresh,opening,fixture=fixture,scenario=scenario,timeout=timeout,
                    seed=seed,save=save,sram=sram,power=power)


def _capture(image, script, folder, refresh=False, opening=False, *, fixture=False, scenario=None, timeout=60,
             seed=None, save=False, sram=None, power="Random"):
    """Shared runner. Only the separate private edit proof supplies a non-stock image."""
    exe = Path(os.getenv("MESEN_BIN") or
               "/Applications/Mesen.app/Contents/MacOS/Mesen").expanduser().resolve()
    require(exe.is_file(), "Set MESEN_BIN to the Mesen executable")
    route = "julian" if opening else "boot65"
    controls = script.with_name("julian.lua").read_bytes() if opening else b""
    key = dict(profile='isolated-v1', controls=sha(controls), rom=sha(image), script=sha(script.read_bytes()), emulator=sha(exe.read_bytes()),
               route=route, seed="cold", inputs="controller" if opening else "none")
    if power != "Random":
        require(fixture and seed is None and sram is None, "Only cold fixtures may select the initial fill")
        key["power"] = power
    if scenario:
        require(not opening, "A scenario supplies its own controls")
        route = key["route"] = scenario
        key["inputs"] = "controller"
    if fixture:
        key["inputs"] = "controller and disposable WRAM fixture"
    if seed is not None:
        key["seed"] = sha(seed)
    if sram is not None:
        require(seed is None and len(sram) == 8192, "SRAM restart needs only an 8 KiB image")
        key["sram"] = sha(sram)
        key["inputs"] = "controller and disposable SRAM"
    if save:
        key["save"] = "state.mss"
    state = folder/"state.mss"
    folder.mkdir(parents=True, exist_ok=True)
    meta = folder / "run.json"
    out = folder / "survey.tsv"
    log = folder / "mesen.log"
    if not refresh and meta.is_file() and out.is_file() and log.is_file():
        try:
            cached = json.loads(meta.read_text())
        except (ValueError,RecursionError):
            cached = {}
        if not isinstance(cached,dict):
            cached = {}
        valid_state = not save or (state.is_file() and cached.get("state") == sha(state.read_bytes()))
        if (valid_state and cached.get("key") == key and cached.get("digest") == sha(out.read_bytes())
                and cached.get("log") == sha(log.read_bytes())):
            print(f"  {folder.name} reused verified survey")
            return out.read_text()

    start = time.perf_counter()
    with tempfile.TemporaryDirectory() as tmp:
        home = Path(tmp).resolve()
        cart = home / "cart.sfc"
        cart.write_bytes(image)
        if seed is not None:
            (home/"seed.mss").write_bytes(seed)
        if sram is not None:
            (home/"seed.srm").write_bytes(sram)
        (home / "julian.lua").write_bytes(controls)
        meta.unlink(missing_ok=True)
        with log.open("wb") as stream:
            subprocess.run([exe, "--testrunner", f"--timeout={timeout}", cart, script], cwd=home,
                           env=mesen.environment(home,power=power,RS3_SURVEY_ROUTE=route), stdout=stream,
                           stderr=subprocess.STDOUT, timeout=timeout+15, check=True)
        require(cart.read_bytes() == image, "Emulator modified the survey input")
        trace = (home / "survey.tsv").read_text()
        require(trace and trace.splitlines()[-1].startswith("DONE "), "Incomplete survey")
        out.write_text(trace)
        record = dict(key=key, digest=sha(out.read_bytes()), log=sha(log.read_bytes()))
        if save:
            data = (home/"state.mss").read_bytes()
            require(data, "Empty route state")
            state.write_bytes(data)
            record["state"] = sha(data)
        meta.write_text(json.dumps(record, sort_keys=True, indent=2)+"\n")
    print(f"  {folder.name} {time.perf_counter()-start:.2f}s, {len(trace)} survey bytes")
    return trace


@dataclass(frozen=True)
class Sample:
    pc: int
    opcode: int
    e: int
    ps: int
    dbr: int
    direct: int
    a: int
    x: int
    y: int
    sp: int
    first: int
    hits: int
    last: int

    @property
    def state(self):
        return State(self.e, self.ps >> 5 & 1, self.ps >> 4 & 1, self.ps & 1,
                     self.dbr, self.direct)


def parse(trace, opening=False):
    lines = trace.splitlines()
    require(lines and lines[-1].startswith("DONE "), "Truncated survey")
    frames = int(lines[-1].split()[1])
    require((1200 <= frames < 1600) if opening else frames == 65, "Wrong frame count")
    samples = defaultdict(list)
    edges = Counter()
    for line in lines[:-1]:
        kind, *values = line.split()
        if kind == "X":
            require(len(values) == 13, "Malformed CPU sample")
            row = Sample(*(int(v, 16) for v in values[:10]), *map(int, values[10:]))
            require(0 <= row.first <= row.last < frames and row.hits > 0 and row.e in (0, 1)
                    and (not row.e or row.ps & 0x30 == 0x30), "Invalid CPU sample")
            samples[row.pc].append(row)
        else:
            require(kind == "E" and len(values) == 3, "Invalid survey edge")
            pair = tuple(int(v, 16) for v in values[:2])
            require(pair not in edges and int(values[2]) > 0, "Repeated or empty edge")
            edges[pair] = int(values[2])
    hits = Counter({pc: sum(s.hits for s in rows) for pc, rows in samples.items()})
    incoming, outgoing = Counter(), Counter()
    for (src, dst), count in edges.items():
        incoming[dst] += count
        outgoing[src] += count
    incoming[0xFF00] += 1
    require(incoming == hits and sum(outgoing.values())+1 == sum(hits.values())
            and all(n <= hits[pc] for pc, n in outgoing.items()), "Inconsistent survey traffic")
    return samples, edges


def successors(ins):
    """Possible direct successors only. Calls transfer control without implied return."""
    after = local(ins.pc, ins.pc+ins.size)
    if ins.mode in ("ind", "vector", "table") or ins.op in ("rts", "rtl", "rti", "stp", "brk", "cop"):
        return set()
    if ins.op in ("jsr", "jsl", "jmp", "jml", "bra", "brl"):
        return {ins.target}
    if ins.mode == "rel":
        return {after, ins.target}
    if ins.mode == "move":
        return {ins.pc, after}
    return {after}


def decode(image, samples, edges, exclusions):
    """Use observed widths only. Preserve non-ROM execution as an open question."""
    instructions, owners, other = {}, {}, set()
    contexts = defaultdict(set)
    for pc, rows in samples.items():
        try:
            pos = physical(pc)
        except ValueError:
            other.add(pc)
            continue
        for row in rows:
            require(image[pos] == row.opcode, f"Opcode differs at {pc:06X}")
            op, _, mode = OPS[row.opcode].partition(" ")
            size = length(mode, row.state)
            require((pc & 0xFFFF)+size <= BANK and pos+size <= len(image), "Truncated instruction")
            require(not any(pos < b and pos+size > a for a, b in exclusions),
                    f"Observed instruction in data at {pc:06X}")
            for off in range(pos, pos+size):
                require(owners.setdefault(off, (pos, size)) == (pos, size),
                        f"Disputed physical byte at {off:06X}")
            instructions[pc] = Instruction(pc, op, mode, size,
                                           int.from_bytes(image[pos+1:pos+size], "little"))
            contexts[pc].add(row.state)
    classified = set()
    for src, dst in edges:
        if src in other:
            kind = "non-ROM"
        else:
            ins = instructions[src]
            targets = successors(ins)
            if dst in (0xFF07, 0xFF0A) and dst not in targets:
                kind = "interrupt"
            elif ins.op in ("rts", "rtl", "rti"):
                kind = ins.op
            elif ins.mode in ("table", "vector", "ind"):
                kind = "indirect " + ins.op
            else:
                require(dst in targets, f"Unexpected transition {src:06X} to {dst:06X}")
                if ins.mode in ("rel", "far"):
                    kind = "taken" if dst == ins.target else "fallthrough"
                else:
                    kind = ins.op if ins.op in ("jmp", "jml", "jsr", "jsl") else "next"
        classified.add((src, kind, dst))
    return Graph(instructions, dict(contexts), classified,
                 {(pc, "non-ROM") for pc in other}, {})


def memory(ins, state):
    """Encoded operand base, before indexing. Never infer an indirect pointee."""
    op, mode, value = ins.op, ins.mode, ins.value
    if op in ("jsr", "jsl", "jmp", "jml"):
        return None
    if mode in ("dp", "dpx", "dpy", "dpi", "ptr", "pre", "post", "ptry", "pei"):
        if state.direct is None:
            return None
        addr = (value + state.direct) & 0xFFFF
    elif mode in ("long", "longx"):
        addr = value
    elif mode in ("abs", "absx", "absy"):
        if state.dbr is None:
            return None
        addr = state.dbr << 16 | value
    else:
        return None
    if mode in ("dpi", "ptr", "pre", "post", "ptry", "pei"):
        access = "pointer"
    elif op in ("sta", "stx", "sty", "stz"):
        access = "write"
    elif op in ("inc", "dec", "asl", "lsr", "rol", "ror", "tsb", "trb"):
        access = "modify"
    else:
        access = "read"
    if not (addr & 0x400000) and (addr & 65535) < 0x2000:
        addr = 0x7E0000 | (addr & 65535)
    return addr, access, mode


def reviewed(output, spans):
    refs, names = {}, {}
    for source in {s.source for s in spans if s.kind == "cpu"}:
        path = output / source
        for p, (token, block) in listing(path.with_suffix(".lst").read_text(),
                                         path.read_text().splitlines()).items():
            if not token.startswith("."):
                refs[p] = len(block)
    end_labels = {s.name+"End" for s in spans if s.kind != "opaque"}
    for line in (output / "rs3.sym").read_text().split("[labels]\n")[1].split("[")[0].splitlines():
        if line.strip():
            address, symbol = line.split()
            if symbol not in end_labels:
                names[physical(int(address.replace(":", ""), 16))] = symbol
    return refs, names


def index(graph, samples, edges, refs, names):
    seen = {}
    contexts = []
    xrefs, calls = defaultdict(set), defaultdict(set)
    missing, indirect = [], []
    outgoing = defaultdict(set)
    for src, kind, dst in sorted(graph.edges):
        outgoing[src].add(dst)
        if kind in ("jsr", "jsl", "indirect jsr"):
            calls[f"{dst:06X}"].add(f"{src:06X}")
        if kind.startswith("indirect"):
            indirect.append([f"{src:06X}", kind, f"{dst:06X}"])
    for pc, ins in sorted(graph.instructions.items()):
        p = physical(pc)
        seen[p] = ins.size
        require(refs.get(p, ins.size) == ins.size, f"Listing and CPU length differ at {pc:06X}")
        for context in graph.contexts[pc]:
            ref = memory(ins, context)
            if ref:
                addr, access, mode = ref
                xrefs[f"{addr:06X}"].add((f"{pc:06X}", access, mode))
        for target in sorted(successors(ins)-outgoing[pc]):
            missing.append([f"{pc:06X}", f"{target:06X}"])
        contexts.append(dict(pc=f"{pc:06X}", file=f"{p:06X}", symbol=names.get(p),
                             asm=ins.asm(), size=ins.size, reviewed=p in refs,
                             observations=[asdict(row) for row in samples[pc]]))

    def totals(bank):
        def within(p):
            return bank is None or p >> 16 == bank
        live = {p for p in seen if within(p)}
        source = {p for p in refs if within(p)}
        return dict(observed=len(live), observed_bytes=sum(seen[p] for p in live),
                    reviewed=len(source), reviewed_bytes=sum(refs[p] for p in source),
                    reviewed_observed=len(source & live), pending=len(live-source))

    return dict(totals=totals(None), banks={f"{b+192:02X}": totals(b) for b in range(64)},
                calls={k: sorted(v) for k, v in calls.items()},
                memory_bases={k: sorted(v) for k, v in xrefs.items()},
                queue=dict(unseen_successors=missing, sampled_indirect=indirect,
                           non_rom=sorted(f"{pc:06X}" for pc, _ in graph.stops),
                           unreviewed=sorted(bus(p) for p in seen.keys()-refs.keys())),
                instructions=contexts,
                edges=[[f"{a:06X}", kind, f"{b:06X}", edges[a, b]]
                       for a, kind, b in sorted(graph.edges)])


def survey(root, output, image, spans, refresh=False):
    folder = output / "survey"
    script = root / "tests/mesen/survey.lua"
    result = folder / "report.json"
    result.unlink(missing_ok=True)
    refs, names = reviewed(output, spans)
    exclusions = [(s.start, s.end) for s in spans if s.kind not in ("cpu", "opaque")]
    reports = []
    for tag, cart in (("original", image), ("rebuilt", (output / "rs3.sfc").read_bytes())):
        trace = capture(cart, script, folder/tag, refresh)
        io = frontier.hardware(trace)
        samples, edges = parse("\n".join(s for s in trace.splitlines() if not s.startswith("IO ")))
        graph = decode(cart, samples, edges, exclusions)
        reports.append(dict(index(graph, samples, edges, refs, names), io=io,
                            services=frontier.boot_services(samples, edges)))
    a, b = reports
    first, signature_a = frontier.timing_signature(a)
    second, signature_b = frontier.timing_signature(b)
    require(signature_a == signature_b, "Cold startup surveys disagree")
    a["timing"] = dict(original_polls=first, rebuilt_polls=second, exact=a == b)
    a["queue"]["investigations"] = frontier.queue(root / "analysis/queue.json")
    static, a["startup"] = frontier.startup(image, samples, edges, refs, exclusions)
    sub = folder / "startup"
    sub.mkdir(exist_ok=True)
    reassemble(static, image, root, sub, names)
    reassemble(graph, image, root, folder, names)
    result.write_text(json.dumps(a, sort_keys=True, separators=(",", ":"))+"\n")
    print(f"PASS startup survey {a['totals']}. See build/survey/report.json")


def opening_signature(samples, graph):
    """Interrupts may preempt at different PCs. Retain those edges separately."""
    contexts = {(pc, r.e, r.ps & 0x30, r.dbr, r.direct)
                for pc, rows in samples.items() for r in rows}
    regular = {(a, kind, b) for a, kind, b in graph.edges if kind not in ("interrupt", "rti")}
    return contexts, regular


def opening(root, output, image, spans):
    folder = output / "opening"
    result = folder / "report.json"
    result.unlink(missing_ok=True)
    refs, names = reviewed(output, spans)
    exclusions = [(s.start, s.end) for s in spans if s.kind not in ("cpu", "opaque")]
    runs = []
    for tag, cart in (("original", image), ("rebuilt", (output / "rs3.sfc").read_bytes())):
        trace = capture(cart, root / "tests/mesen/survey.lua", folder/tag, opening=True)
        samples, edges = parse("\n".join(s for s in trace.splitlines() if not s.startswith("IO ")),
                               opening=True)
        graph = decode(cart, samples, edges, exclusions)
        require(edges[0xC0008E, 0xFF3423] == edges[0xFF5A48, 0xFF5A4B] ==
                edges[0xFF5A79, 0xC00092] == 1 and
                [samples[pc][0].sp for pc in (0xC0008E, 0xFF3423, 0xFF5A4B, 0xFF5A79, 0xC00092)]
                == [0x1F7F, 0x1F7C, 0x1F77, 0x1F7C, 0x1F7F],
                "Unexpected opening stack unwind")
        require(edges[0xC00095, 0xC000DA] == edges[0xC00130, 0xC0013A] ==
                edges[0xC00167, 0xC00176] == edges[0xC01BDA, 0xC026C9] == 1,
                "Unexpected startup to opening transition")
        require(edges[0xC00176, 0xC006AA] == 117 and edges[0xC006D5, 0xC00179] == 116,
                "Unexpected number of field loop iterations")
        runs.append((opening_signature(samples, graph), edges, trace.splitlines()[-1]))
    (first, before, end_a), (second, after, end_b) = runs
    require(first[0] == second[0], "Opening PC or CPU execution contexts differ")
    require(first[1] == second[1], "Opening non-interrupt transitions differ")
    report = index(graph, samples, edges, refs, names)
    report["queue"]["investigations"] = frontier.queue(root / "analysis/queue.json")
    from .native import catalog
    report["native"] = catalog(image, spans, refs, names, report, root)
    report["comparison"] = dict(ends=[end_a, end_b], contexts=len(first[0]),
                                edge_count_changes=[[f"{a:06X}", f"{b:06X}", before[a, b], after[a, b]]
                                                    for a, b in sorted(before.keys() | after.keys())
                                                    if before[a, b] != after[a, b]])
    reassemble(graph, image, root, folder, names)
    result.write_text(json.dumps(report, sort_keys=True, separators=(",", ":"))+"\n")
    print(f"PASS opening {report['totals']}. See build/opening/report.json")
