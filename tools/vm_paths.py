"""Local control flow of the VM handlers, cross-checked against WLA listings.

This counts direct cursor changes. It does not infer handler semantics or
prove termination. External calls use the field ABI at these sites, retaining
the caller's width and cursor where a call falls through. Dynamic behavior is tested separately.
"""
from collections import defaultdict

from .cartridge import BASE, bus, require
from .events import windows, event_extended
from .flow import Instruction, OPS, State, length
from .survey import successors

# Stops include the instruction that owns the dynamic update. The archive
# verifies count fields and table extents separately from the static graph.
DYNAMIC = {
    0x225D: "skip count", 0x2213: "fill count", 0x2E7E: "choice branch",
    0x2EB6: "choice queue", 0x1C9C: "selector", 0x32B2: "WRAM pointer",
    0x2779: "return", 0x277D: "abandon", 0x250E: "restart",
}


def trace(image, refs, start):
    pending = [(start, 0, State(0, 1, 0))]
    seen, calls, exits, starts = set(), set(), defaultdict(set), set()
    while pending:
        p, offset, state = pending.pop()
        if (p, offset, state) in seen:
            continue
        seen.add((p, offset, state))
        require(0 <= offset <= 10 and p in refs, f"Unknown VM path at {bus(p)} +{offset}")
        starts.add(p)
        if p in DYNAMIC:
            exits[DYNAMIC[p]].add(offset)
            continue
        if p in (0x1C7A, 0x1C7E, 0x3245, 0x1B4C):
            kind = {0x3245: "substitution", 0x1B4C: "transfer"}.get(p, "advance")
            exits[kind].add(offset + int(p in (0x1C7A, 0x3245)))
            continue
        op, _, mode = OPS[image[p]].partition(" ")
        size = refs[p]
        require(length(mode, state) == size, f"VM instruction width at {bus(p)}")
        value = int.from_bytes(image[p+1:p+size], "little")
        ins = Instruction(BASE+p, op, mode, size, value)
        if op == "inc" and mode == "dp" and value == 0x78:
            require(state.m == 0, f"Short cursor increment at {bus(p)}")
            offset += 1
        if op == "rts":
            exits["resume"].add(offset)
            continue
        after = state.after(op, value)
        if op in ("jsr", "jsl"):
            calls.add(ins.target)
            pending.append((p+size, offset, after))
            continue
        edges = successors(ins)
        require(edges, f"Unaccounted VM exit at {bus(p)}")
        pending.extend((pc-BASE, offset, after) for pc in edges)
    return dict(starts=len(starts), calls=[f"{a:06X}" for a in sorted(calls)],
                cursor={k: sorted(v) for k, v in exits.items()})


def compare(index, ops, refs, image):
    widths = defaultdict(set)
    for _, op in ops.values():
        if op.code in (windows.CALL, windows.DEST):
            continue
        data = op.encode()
        if 32 <= data[0] < 80:
            key = op.code if data[0] == 79 else data[0]
            # The second 2E in a padded destination is not a fetched operand.
            widths[key].add(1 if op.code == 0x2E2E else len(data))
    for kind in ("primary", "extended"):
        for slot in index[kind]:
            require(slot["reviewed"] and slot["name"], "Unnamed VM entry")
            p = int(slot["address"].split(":")[1], 16)
            extra = int(kind == "extended")
            key = extra*0x4F00 + int(slot["slot"], 16)
            result = trace(image, refs, p)
            result["archive_lengths"] = sorted(widths[key])
            slot["path"] = result
            exits = result["cursor"]
            reached = set(exits).intersection(DYNAMIC.values())
            if reached or not widths[key]:
                continue
            advances = {n+extra for k in ("advance", "substitution", "resume")
                        for n in exits.get(k, ()) if n}
            if key == 0x32:
                require(exits == {"transfer": [1]} and widths[key] == {3}, "Replacement ID")
                continue
            require(advances, f"No measured cursor for {key:02X}")
            if key in (*windows.GATES, *event_extended.GATES, 0x42):
                # The inline entry is a variable target, not a wider operand.
                require(exits.get("transfer") == exits.get("resume"), "Transfer and inline offsets")
                steps = (0, 2, 4) if key == 0x42 else (0, 2)
                require(advances == {n+s for n in widths[key] for s in steps},
                        f"Gate extent for {key:02X} {advances}")
            elif key == 0x3C:
                require(advances == {3, 4} and widths[key] == {4}, "Variable window")
            else:
                require(advances == widths[key], f"VM cursor for {key:02X} {advances} vs {widths[key]}")
