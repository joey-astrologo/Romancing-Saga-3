"""Cross-check bounded static hypotheses and observed transitions."""
import json

from .cartridge import BASE, physical, require
from .flow import CallSummary, State, local, traverse


def table(image, start, count):
    """Bank-local jump words. Duplicates retain their slot identities."""
    require(count > 0 and (start & 65535)+2*count <= 65536, "Invalid table bounds")
    p = physical(start)
    require(p+2*count <= len(image), "Truncated table")
    return [local(start, int.from_bytes(image[i:i+2], "little")) for i in range(p, p+2*count, 2)]


def queue(path):
    records = json.loads(path.read_text())
    require(len({r["id"] for r in records}) == len(records), "Duplicate investigation")
    for r in records:
        require(r["phase"] in [f"4{chr(i)}" for i in range(65, 79)] and
                len(r["at"]) == 6 and r["next"] and r["evidence"], "Incomplete investigation")
        physical(int(r["at"], 16))
    return records


def compare(graph, samples, refs, windows):
    """Listing bytes and live observations are independent of the static worklist."""
    require(not graph.conflicts, f"Conflicts in reviewed windows: {graph.conflicts}")
    sites = graph.instructions
    for pc, rows in samples.items():
        if not any(a <= pc < b for a, b in windows):
            continue
        require(pc in sites, f"Missing observed PC {pc:06X}")
        for row in rows:
            require(any(state.accepts(row.state) for state in graph.contexts[pc]),
                    f"Unexpected entry state at {pc:06X}")
    for pos, size in refs.items():
        for a, b in windows:
            if physical(a) <= pos < physical(a)+b-a:
                pc = a+pos-physical(a)
                require(pc in sites and sites[pc].size == size, f"Listing disagreement at {pc:06X}")
    return dict(predicted=len(sites), observed=len(sites.keys() & samples.keys()),
                reviewed=sum(physical(pc) in refs for pc in sites),
                unseen=[f"{pc:06X}" for pc in sorted(sites.keys()-samples.keys())],
                stops=[[f"{pc:06X}", reason] for pc, reason in sorted(graph.stops)])


def startup(image, samples, edges, refs, exclusions):
    """A leaf without stack changes except RTS. Check the summary against both paths."""
    windows = [(0xFF00, 0xFF07), (0xC00000, 0xC0004C), (0xC00B98, 0xC00C0A)]
    mode = State(0, 1, 0)
    call, entry, exit_pc, resume = 0xC00022, 0xC00B98, 0xC00C09, 0xC00025
    require(edges[call, entry] == edges[exit_pc, resume] == 1, "Missing startup call or return")
    before, callee, last, after = (samples[p][0] for p in (call, entry, exit_pc, resume))
    require(before.sp == after.sp == callee.sp+2 == last.sp+2 and
            all(mode.accepts(s.state) and s.dbr == 0x7E and s.direct == 0
                for s in (before, callee, last, after)), "Unexpected startup contract")
    graph = traverse(image, [(0xFF00, State(1, 1, 1, None, 0, 0))], windows, exclusions,
                     returns={call: CallSummary("jsr", entry, mode, mode)})
    require((call, "verified return", resume) in graph.edges and
            (exit_pc, "rts") in graph.stops and
            all(mode.accepts(s) for s in graph.contexts[exit_pc]), "Startup summary disagrees")
    result = compare(graph, samples, refs, windows)
    require(result["unseen"] == ["C00045"], "Unexpected region branch")
    return graph, result


def hardware(trace):
    """Expected order and byte lanes derived from the reset routines."""
    observed = []
    for line in trace.splitlines():
        if line.startswith("IO "):
            _, kind, pc, addr, value = line.split()
            observed.append((kind, int(pc, 16), int(addr, 16), int(value, 16)))
    expected = []

    def write(pc, addr, *values):
        expected.extend(("write", BASE+pc, addr+i, value) for i, value in enumerate(values))

    def install(pc):
        write(pc, 0x1300, 0xB1, 0)
        write(pc+4, 0x1303, 0xB1, 0)
        write(pc+12, 0x1302, 0xFF)
        write(pc+16, 0x1305, 0xFF)

    write(0xB9E, 0x2100, 0x80)
    write(0xBA2, 0x84, 0x80)
    for i, addr in enumerate((0x4200, 0x420C, 0x420B, 0x100, 0x1400)):
        write(0xBA6+4*i, addr, 0)
    write(0xBBF, 0x0E, 0, 1)
    write(0xBC6, 0x12, 0, 0x19)
    write(0xBCD, 0x10, 0, 0x14)
    write(0xBD4, 0x1900, 0, 0)
    write(0xBDA, 8, 0)
    write(0xBDE, 9, 0)
    write(0xBE4, 0x7ED8D7, 0)
    write(0xBEA, 0x420D, 1)
    install(0xBF5)
    write(0x27, 0x7ED51A, 0xFF)
    write(0x2C, 0x4016, 0)
    write(0x30, 0x7EF546, 0)
    write(0x35, 0x7EF545, 0xF3)
    write(0x3A, 0x7ED8D3, 0xFF)
    expected.append(("read", 0xC0003D, 0x213F, 0x83))
    for i, val in enumerate((0xC0, 0, 0x4B)):
        write(0x48, 0x1F7F-i, val)
    install(0x51)
    write(0x6C, 0x7E1C00, 0xF3)
    write(0x72, 0x7E1C01, 0)
    for i, val in enumerate((0xC0, 0, 0x78)):
        write(0x75, 0x1F7F-i, val)
    require(observed == expected, "Unexpected startup I/O, pointer or stack traffic")
    return observed


def boot_services(samples, edges):
    """Check the CPU side of the bootstrap without exporting APU payloads."""
    expected = {0xC6007D: 6, 0xC600A2: 15929, 0xC60102: 256, 0xC6011B: 2048,
                0xC60190: 2, 0xC6019A: 2, 0xC6062D: 1, 0xC001BC: 2,
                0xC001C7: 256, 0xC001D7: 32, 0xC003CA: 16384, 0xC004C0: 8192,
                0xC004D2: 64, 0xC005AA: 4096, 0xC005BC: 64, 0xC019AB: 1024,
                0xC071A9: 32, 0xC071FB: 32, 0xC07216: 16, 0xC0F45F: 446,
                0xFF17BF: 22, 0xFF28FE: 128, 0xFF6998: 224, 0xC00019: 32768,
                0xFF5B1D: 8192, 0xFF5B3A: 8192, 0xFF598F: 1280, 0xFF59A8: 8192,
                0xFF59C0: 1024, 0xFF59D7: 12, 0xFF59F4: 256}
    for pc, count in expected.items():
        require(sum(row.hits for row in samples.get(pc, ())) == count,
                f"Unexpected bootstrap count at {pc:06X}")
    entry = samples[0xC6004D][0]
    require((entry.dbr, entry.direct, entry.sp) == (0, 0x1C00, 0x1F72),
            "Unexpected C6 workspace")
    for call, resume, ret in ((0xC00048, 0xC0004C, 0xC6019A), (0xC00075, 0xC00079, 0xFF065F)):
        a, b = samples[call][0], samples[resume][0]
        def saved(r):
            return r.a, r.x, r.y, r.dbr, r.direct, r.sp, r.e, r.ps & 0x30
        require(saved(a) == saved(b) and edges[ret, resume] == 1, "Unexpected sound service return")
    return {f"{pc:06X}": n for pc, n in expected.items()}


# Known cold boot observations only. Preserve exact flags, stack, interrupt
# edges and every other field, including which frames contain each sample.
def boot_timing(polls):
    profiles = {28: (0x43, 0xBD, 54824), 26: (0x0A, 0xF5, 54830)}
    require(polls in profiles, f"Uncharacterized sound port timing: {polls} polls")
    counter, second, wait = profiles[polls]
    rows = {}
    for pc in ("C60632", "C60635", "C60637", "C6063A", "C6063C", "C6063D"):
        rows[pc] = {"hits": polls-int(pc in ("C6063C", "C6063D"))}
    for pc in ("C60645", "C60647", "C60649", "C60656"):
        rows[pc] = {"x": 0x400-polls+1}
    rows["C001AF"] = {"a": counter}
    for pc in ("C001B1", "C001B3", "C001E4", "C001E5", "C001E6", "C0028A",
               "C0028B", "C001B7", "C00182", "FF6976"):
        rows[pc] = {"a": counter ^ 255}
    for pc in ("C0008E", "FF3423", "FF3424", "FF3426"):
        rows[pc] = {"a": second}
    for pc in ("C0066E", "C00670"):
        rows[pc] = {"hits": wait}
    edges = {("C0066E", "C00670"): wait-2, ("C00670", "C0066E"): wait-11}
    cycle = ["C60632", "C60635", "C60637", "C6063A", "C6063C", "C6063D"]
    for i, pc in enumerate(cycle):
        edges[pc, cycle[(i+1) % 6]] = polls-int(i >= 3)
    return rows, edges


def timing_signature(report):
    """Verify the entire known variation as a unit. Leave both raw reports unchanged."""
    by_pc = {i["pc"]: i["observations"] for i in report["instructions"]}
    polls = by_pc["C60632"][0]["hits"]
    rows, edges = boot_timing(polls)
    result = dict(report, instructions=[], edges=[])
    for i in report["instructions"]:
        fields = rows.pop(i["pc"], {})
        if fields:
            obs, = i["observations"]
            require(all(obs[k] == v for k, v in fields.items()), f"Timing mismatch at {i['pc']}")
            i = dict(i, observations=[{k: v for k, v in obs.items() if k not in fields}])
        result["instructions"].append(i)
    for a, kind, b, count in report["edges"]:
        expected = edges.pop((a, b), None)
        if expected is not None:
            require(expected == count, f"Unexpected timing on {a} to {b}")
        result["edges"].append([a, kind, b, count if expected is None else None])
    require(not rows and not edges, "Incomplete timing evidence")
    return polls, result
