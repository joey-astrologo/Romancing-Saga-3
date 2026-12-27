"""Join physical VM jump tables with the canonical event archive and a paired replay."""
from collections import Counter, defaultdict
import json
from typing import NamedTuple

from . import vm_paths
from .cartridge import BASE, bus, ledger, require
from .events import event_extended, windows
from .events.event_rebuild import supplemental
from .frontier import table
from .survey import capture, reviewed


def dispatch(data):
    """Return ordered slot keys. DEST pairs must be filtered by the caller."""
    first = data[0]
    if first < 0x20:
        require(len(data) == 2, "Action pair width")
        if first == 0x17:
            require(data[1] < 132, "Out of range action selector")
            return ("action", first), ("subcommand", data[1])
        return (("action", first),)
    if first >= 0x50:
        require(len(data) == 1, "Short glyph width")
        return ()
    if first == 0x4F:
        require(len(data) >= 2 and data[1] < 94, "Out of range VM selector")
        return ("primary", first), ("extended", data[1])
    return (("primary", first),)


def directory(records, image):
    """Index canonical starts. Preserve external and alternative edges as metadata."""
    forms = supplemental(image)
    ops, counts = {}, defaultdict(Counter)
    fields = ("alternate_edges", "loop", "row_limits", "context", "grant_jumps")
    extra, empty = {}, []
    kinds = Counter()
    for num, record in enumerate(records):
        pos = record["start"]
        key = record["id"]
        require(int(key, 16) == num, "Event order")
        if record.get("empty"):
            require(record["length"] == 0 and "ops" not in record, "Nonempty empty ID")
            empty.append(key)
            continue
        if any(k in record for k in fields):
            extra[key] = {k: record[k] for k in fields if k in record}
        for code, args, options in record["ops"]:
            op = windows.Op(pos, code, tuple(args), options, extra_format=forms.get(code),
                            extra_gate=code in event_extended.GATES)
            data = op.encode()
            require(image[pos:pos+len(data)] == data and BASE+pos not in ops,
                    f"Wrong VM boundaries at {bus(pos)}")
            ops[BASE+pos] = num, op
            if code == windows.DEST:
                kinds["transfer_operand"] += 1
            else:
                for slot in dispatch(data):
                    counts[slot][key] += 1
                kind = ("call" if code == windows.CALL else "glyph" if op.glyph else
                        "action" if data[0] < 0x20 else "command")
                kinds[kind] += 1
            pos += len(data)
        require(pos == record["start"] + record["length"], f"Length for {key}")
    require((len(records), len(empty), len(ops)) == (3072, 347, 89126), "Archive shape")
    return ops, counts, dict(empty_ids=empty, contexts=extra, operations=kinds)


def slots(report, counts, hits):
    """Use audited consumers and listing evidence. Preserve aliases and zero counts."""
    layouts = {"EventHandlerTable": ("primary", 32), "ExtendedEventHandlers": ("extended", 0),
               "FieldActionHandlers": ("action", 0), "ExtendedActionHandlers": ("subcommand", 0)}
    names = {s["bus"]: s["name"] for s in report["owners"] if s["kind"] == "cpu"}
    result = {}
    for item in report["tables"]:
        if item["name"] not in layouts:
            continue
        kind, first = layouts[item["name"]]
        sharing = defaultdict(list)
        for index, target in enumerate(item["targets"], first):
            sharing[target["address"]].append(f"{index:02X}")
        rows = []
        for index, target in enumerate(item["targets"], first):
            addr = target["address"]
            records = counts[kind, index]
            rows.append(dict(**target, name=names.get(addr), slot=f"{index:02X}",
                             same_address=sharing[addr], canonical=sum(records.values()),
                             events=records, executions=hits[kind, index]))
        result[kind] = rows
    require(set(result) == {v[0] for v in layouts.values()}, "Missing tables")
    return result


class Sample(NamedTuple):
    frame: int
    pc: int
    a: int
    x: int
    y: int
    sp: int
    ps: int
    event: int
    active: int
    depth: int
    cursor: int
    end: int
    operand: int
    choice: int
    rows: int
    queue: int


def parse(trace):
    lines = trace.splitlines()
    require(lines and lines[-1] == "DONE 3400", "Incomplete VM replay")
    rows = []
    for line in lines[:-1]:
        fields = line.split()
        require(len(fields) == len(Sample._fields), "Malformed VM sample")
        row = Sample(int(fields[0]), *[int(s, 16) for s in fields[1:]])
        require((not rows or rows[-1].frame <= row.frame) and 0 <= row.frame < 3400, "Frame order")
        rows.append(row)
    return rows


def check_jump(group, pos, slot, targets, cursor):
    jump, handler = group[pos:pos+2]
    require(jump.pc == (0xC01BDA if pos == 1 else 0xC01C9C) and
            jump.cursor == cursor and jump.x == 2*slot and jump.ps & 0x30 == 0x20 and
            handler.pc == targets[slot] and jump[2:] == handler[2:], "Indexed VM jump")
    return handler


def replay(rows, image, ops, records):
    primary = table(image, 0xC03AD6, 48)
    extended = table(image, 0xC03B36, 94)
    selections = [r.operand for r in rows if r.pc == 0xC01B4C]
    pops = [(r.depth, r.cursor) for r in rows if r.pc == 0xC03756]
    require(selections == [0x800, 0x846, 0x848, 0x849] and
            pops == [(2, 0x7ED56F), (1, 0xFC1867), (0, 0xFC08EF)], "Event chain changed")
    indexes = [i for i, row in enumerate(rows) if row.pc == 0xC01BC6]
    hits, results = Counter(), []
    for n, i in enumerate(indexes):
        j = indexes[n+1] if n+1 < len(indexes) else len(rows)
        group = rows[i:j]
        r = group[0]
        p = r.cursor
        require(r.active == 1 and r.ps & 0x30 == 0x20 and len(group) >= 2, "Inactive VM")
        q = rows[j].cursor if j < len(rows) else None
        if p in (0x7ED56D, 0x7ED56E):
            require(r.event == 0x846 and r.depth == 2 and r.end == 0xD56F and
                    q == (p+1 if p == 0x7ED56D else 0xFC150B) and
                    group[1].pc == 0xC01C29 and group[1].a & 255 >= 0x50, "Name stream")
            results.append(dict(cursor=f"{p:06X}", kind="WRAM glyph", frame=r.frame))
            continue
        require(p in ops, f"Unmapped event cursor {p:06X}")
        num, op = ops[p]
        rec = records[num]
        data = op.encode()
        require(num == r.event and r.end == (rec["start"]+rec["length"]) & 65535
                and op.code != windows.DEST, "Wrong script or operand dispatch")
        first = data[0]
        if first < 0x20:
            require(group[1].pc == 0xC01BDD and group[2].pc == 0xC0AF91 and
                    group[2].a == int.from_bytes(data, "little"), "Queued action operand")
        elif first >= 0x50:
            require(group[1].pc == 0xC01C29 and group[1].a & 255 == first, "Short glyph")
        else:
            check_jump(group, 1, first-32, primary, p)
            if first == 0x4F:
                check_jump(group, 3, data[1], extended, p+1)
        for slot in dispatch(data):
            if slot[0] in ("extended", "primary"):
                hits[slot] += 1
        expected = [BASE+t for t in op.successors()]
        if op.code in (windows.CALL, 0x32):
            expected = [BASE+records[op.args[0]]["start"]]
        elif op.code == 0x4A:
            expected = [0x7ED56D]
        elif op.end == rec["start"]+rec["length"] and num == 0x848:
            expected = [BASE+records[0x849]["start"]]
        if q is not None:
            require(q in expected, f"Cursor after {p:06X} went to {q:06X}")
        results.append(dict(event=rec["id"], cursor=f"{p:06X}", frame=r.frame,
                            next_cursor=f"{q:06X}" if q is not None else None,
                            code="call" if op.code == windows.CALL else f"{op.code:02X}",
                            width=len(data)))
    submitted = [r.a for r in rows if r.pc == 0xC0AF91]
    consumed = [r.operand for r in rows if r.pc == 0xC0B05D]
    require(len(submitted) == 67 and submitted == consumed, "Queued packet lifecycle")
    require([r.operand for r in rows if r.pc == 0xC0B1C2] ==
            [v for v in consumed if v & 255 == 0x17], "Queued selector lifecycle")
    for r in rows:
        if r.pc in (0xC0B05D, 0xC0B1C2):
            selector = r.operand & 255 if r.pc == 0xC0B05D else r.operand >> 8
            require(r.x == selector*2, "Wrong queued selector")
            require(r.x % 2 == 0 and r.x < (64 if r.pc == 0xC0B05D else 264), "Action index")
            hits["action" if r.pc == 0xC0B05D else "subcommand", r.x//2] += 1
    require(len(results) == 341 and sum("kind" in r for r in results) == 2, "Trace extent")
    return hits, results


def cases(trace):
    """One real interpreter tick from each controlled starting state."""
    expected = [
        (0x074, 0xFC0806, 0x08EF),  # caller cursor restored, event ID unchanged
        (0x034, 0xFA14D2, 0x14D4), (0x033, 0xFA14CA, 0x14D2),
        (0x5F8, 0xFBA60F, 0xA624), (0xA77, 0xFC9D66, 0x9D83),
        (0xA77, 0xFC9D68, 0x9D83), (0xA8F, 0xFCA1AC, 0xA1C7),
        (0x528, 0xFB6412, 0x6453), (0x528, 0xFB6412, 0x6453),
        (0x414, 0xFB0F3E, 0x0F4B), (0x301, 0xFA529D, 0x52A3),
        (0x414, 0xFB0F42, 0x0F4B),
        *((0x800, 0xFC0800+p, 0x08EF) for p in (9, 11, 21, 23)),
    ]
    lines = trace.splitlines()
    require(len(lines) == 17 and lines[-1] == "DONE 16", "Missing VM case")
    results = []
    for i, (line, want) in enumerate(zip(lines, expected), 1):
        fields = line.split()
        require(len(fields) == 8 and int(fields[0]) == i, "VM case order")
        number, cursor, end, depth, used, word, bag = [int(s, 16) for s in fields[1:]]
        require((number, cursor, end) == want and depth == int(i > 1), f"VM case {i}")
        require(used == (2 if i in (8, 9) else 0) and
                (word == (0x2905 if i == 8 else 0x4D4D) if used else word & 255 == 255),
                f"Choice queue in case {i}")
        if 10 <= i <= 12:
            require(bag == (0x0135, 0x0101, 0x6335)[i-10], f"Grant result in case {i}")
        results.append(dict(case=i, event=f"{number:03X}", cursor=f"{cursor:06X}",
                            end=f"{end:04X}", depth=depth, queued=word if used else None,
                            bag=bag if 10 <= i <= 12 else None))
    return results


def compare(a, b):
    """Allow the observed 164/166 frame wait only at the 848 packet boundary."""
    require(len(a) == len(b), "VM sample count differs")
    shift = None
    for i, (x, y) in enumerate(zip(a, b)):
        require(x[1:] == y[1:], f"VM state disagreement at sample {i}")
        delta = x.frame-y.frame
        if (shift is None and abs(delta) == 2 and i and
                (x.event, x.pc, x.cursor) == (0x848, 0xC01B93, 0xFC1838) and
                (a[i-1].pc, a[i-1].operand) == (0xC0B05D, 0x0511) and
                a[i-1].frame == b[i-1].frame == 1674 and {x.frame, y.frame} == {1838, 1840}):
            shift = delta
        require(abs(delta) <= 1 if shift is None else delta == shift,
                f"VM timing disagreement at sample {i}")


def check(root, output, image, refresh=False):
    folder = output/"vm"
    out = folder/"report.json"
    out.unlink(missing_ok=True)
    records = json.loads((output/"archive.json").read_text())["events"]
    ops, counts, archive = directory(records, image)
    runs, fixtures = {}, {}
    for name, rom in (("original", image), ("rebuilt", (output/"rs3.sfc").read_bytes())):
        runs[name] = parse(capture(rom, root/"tests/mesen/vm.lua", folder/name, refresh, True))
        fixtures[name] = cases(capture(rom, root/"tests/mesen/vm_cases.lua", folder/("cases-"+name),
                                       refresh, True, fixture=True))
    require(fixtures["original"] == fixtures["rebuilt"], "Controlled VM results differ")
    a, b = runs.values()
    compare(a, b)
    hits, path = replay(a, image, ops, records)
    index = slots(json.loads((output/"progress.json").read_text()), counts, hits)
    refs, _ = reviewed(output, ledger(root/"analysis/ownership.json"))
    vm_paths.compare(index, ops, refs, image)
    summary = {k: dict(physical=len(rows), targets=len({t["address"] for t in rows}),
                       reviewed_slots=sum(t["reviewed"] for t in rows),
                       represented=sum(bool(t["canonical"]) for t in rows),
                       observed=sum(bool(t["executions"]) for t in rows)) for k, rows in index.items()}
    result = dict(controlled=fixtures["original"], archive=archive, summary=summary, slots=index, dispatches=path,
                  frame_deltas=Counter(x.frame-y.frame for x, y in zip(a, b)))
    out.write_text(json.dumps(result, sort_keys=True, indent=2)+"\n")
    print("PASS 16 controlled cases, 3072 IDs, 339 ROM dispatches and two WRAM glyphs.", summary)
