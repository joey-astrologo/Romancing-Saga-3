"""Check width-sensitive WLA rows against local native control flow."""
from collections import deque

from .cartridge import BASE, physical, require
from .flow import Instruction, OPS, local


def inspect(image, lengths):
    """Follow established M or X facts until the next width change or unknown return.

    REP/SEP and declared immediate widths supply local constraints. A direct
    call has an entry edge but no implicit preservation on return. Stop at
    XCE, status restore, indirect transfer and opaque regions. A missing
    fact isn't proof of a valid width.
    """
    edges, needs, changes = {}, {}, {}
    pending = deque()
    for p, size in lengths.items():
        op, _, mode = OPS[image[p]].partition(" ")
        pc = BASE + p
        ins = Instruction(pc, op, mode, size, int.from_bytes(image[p+1:p+size], "little"))
        if mode in ("m", "x"):
            needs[p] = mode, size
        if op in ("rep", "sep"):
            changes[p] = ins.value
            for bit, flag in ((32, "m"), (16, "x")):
                if ins.value & bit:
                    pending.append((p, flag, 2 if op == "sep" else 3, p))
        if op in ("plp", "xce", "rts", "rtl", "rti", "brk", "cop", "stp") or mode in ("ind", "table", "vector"):
            continue
        targets = []
        if op not in ("jsr", "jsl", "jmp", "jml", "bra", "brl"):
            targets.append(local(pc, pc+size))
        if mode in ("rel", "far") or op in ("jsr", "jsl", "jmp", "jml"):
            targets.append(ins.target)
        for target in targets:
            try:
                offset = physical(target)
            except ValueError:
                continue
            if offset in lengths:
                edges.setdefault(p, []).append(offset)

    seen, verified = set(), set()
    pending.extend((p, flag, size, p) for p, (flag, size) in needs.items())
    while pending:
        src, flag, size, start = pending.popleft()
        if (src, flag, size) in seen:
            continue
        seen.add((src, flag, size))
        for p in edges.get(src, ()):
            if changes.get(p, 0) & (32 if flag == "m" else 16):
                continue
            if p in needs and needs[p][0] == flag:
                require(needs[p][1] == size,
                        f"{flag.upper()} width from {start+BASE:06X} contradicts listing at {p+BASE:06X}")
                if start != p:
                    verified.add(p)
            pending.append((p, flag, size, start))
    return dict(immediates=len(needs), constrained=len(verified), unconstrained=len(needs)-len(verified))
