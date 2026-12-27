"""Bounded 65C816 traversal. A missing opcode or state is a stop, never a guess."""
from collections import defaultdict, deque
from dataclasses import astuple, dataclass, replace
from typing import Optional

from .cartridge import physical
from .opcodes import LENGTH, OPS, OPERANDS


@dataclass(frozen=True)
class State:
    e: Optional[int]
    m: Optional[int]
    x: Optional[int]
    carry: Optional[int] = None
    dbr: Optional[int] = None
    direct: Optional[int] = None

    def accepts(self, sample):
        """True if sample guarantees each constrained field of this state."""
        return all(p is None or p == q for p, q in zip(astuple(self), astuple(sample)))

    def after(self, op, value):
        s = self
        if op in ("rep", "sep"):
            bit = int(op == "sep")
            s = replace(s, m=bit if value & 32 else s.m, x=bit if value & 16 else s.x,
                        carry=bit if value & 1 else s.carry)
        elif op == "xce":
            s = replace(s, carry=s.e, e=s.carry)
        elif op == "plp":
            s = replace(s, m=None, x=None, carry=None)
        elif op in ("clc", "sec"):
            s = replace(s, carry=int(op == "sec"))
        elif op in ("adc", "sbc", "asl", "lsr", "cmp", "cpx", "cpy", "rol", "ror"):
            s = replace(s, carry=None)
        elif op == "plb":
            s = replace(s, dbr=None)
        elif op in ("mvn", "mvp"):
            s = replace(s, dbr=value & 255)
        elif op in ("pld", "tcd"):
            s = replace(s, direct=None)
        if s.e == 1:
            return replace(s, m=1, x=1)
        if s.e is None:
            return replace(s, m=s.m or None, x=s.x or None)
        return s


def local(pc, word):
    return (pc & 0xFF0000) | (word & 0xFFFF)


def length(mode, state):
    if mode not in ("m", "x"):
        return LENGTH[mode]
    flag = 1 if state.e == 1 else getattr(state, mode)
    if flag is None or (state.e is None and not flag):
        return None
    return 2 if flag else 3


@dataclass(frozen=True)
class Instruction:
    pc: int
    op: str
    mode: str
    size: int
    value: int

    @property
    def target(self):
        if self.mode in ("rel", "far"):
            sign = 1 << (8 * (self.size - 1) - 1)
            delta = (self.value ^ sign) - sign
            return local(self.pc, self.pc + self.size + delta)
        if self.mode == "abs":
            return local(self.pc, self.value)
        return self.value

    def relative_label(self, name):
        """Encode PC-relative wrap without changing the target's bank."""
        if self.mode not in ("rel", "far"):
            return name
        sign = 1 << (8 * (self.size-1)-1)
        linear = self.pc+self.size+((self.value ^ sign)-sign)
        return name+{0: "", 65536: "+$10000", -65536: "-$10000"}[linear-self.target]

    def asm(self):
        literal = f"${self.value:0{2*(self.size-1)}X}"
        if self.mode in ("rel", "far"):
            return f"{self.op} L{self.target:06X}"
        if self.mode in ("m", "x"):
            return f"{self.op}.{('b' if self.size == 2 else 'w')} #{literal}"
        if self.mode == "move":
            return f"{self.op} ${self.value >> 8:02X},${self.value & 255:02X}"
        return self.op + OPERANDS[self.mode].format(literal)


@dataclass
class Graph:
    instructions: dict
    contexts: dict
    edges: set
    stops: set
    conflicts: dict


@dataclass(frozen=True)
class CallSummary:
    # A particular call site and entry context, never a global callee default.
    op: str
    target: int
    entry: State
    returned: State


def traverse(image, seeds, windows, data=(), returns=None):
    """Windows are half-open bus ranges. Data exclusions are physical ranges.

    Visit (bus PC, state) pairs, then retract paths through disputed physical
    bytes. No speculative fallthrough after calls, returns or indirect jumps.
    """
    blocked = defaultdict(set)
    seeds = list(seeds)
    while True:
        queue = deque(seeds)
        seen, edges, stops = set(), set(), set()
        instructions, owners, starts = {}, {}, set()
        contexts = defaultdict(set)
        previous = len(blocked)

        while queue:
            pc, state = queue.popleft()
            if (pc, state) in seen:
                continue
            seen.add((pc, state))
            if not any(lo <= pc < hi for lo, hi in windows):
                stops.add((pc, "outside window"))
                continue
            try:
                pos = physical(pc)
            except ValueError:
                stops.add((pc, "non-ROM"))
                continue
            # A branch into an operand is evidence of disagreement even if
            # its own opcode is unsupported or the new context is unknown.
            starts.add(pos)
            if pos in owners and owners[pos][0] != pos:
                for start in (pos, owners[pos][0]):
                    blocked[start].add("entry inside operand")
            if pos in blocked:
                continue
            if pos >= len(image) or image[pos] not in OPS:
                stops.add((pc, "unsupported or missing opcode"))
                continue
            op, _, mode = OPS[image[pos]].partition(" ")
            size = length(mode, state)
            if size is None:
                blocked[pos].add(f"unknown {mode.upper()} width")
                continue
            if ((pc & 0xFFFF) + size > 65536 or pos + size > len(image) or
                    not any(lo <= pc and pc + size <= hi for lo, hi in windows)):
                blocked[pos].add("instruction crosses boundary")
                continue
            if any(pos < hi and pos + size > lo for lo, hi in data):
                blocked[pos].add("code/data overlap")
                continue
            if pc in instructions and instructions[pc].size != size:
                blocked[pos].add("conflicting widths")
                continue
            for i in range(pos, pos + size):
                if i != pos and i in starts:
                    for start in (i, pos):
                        blocked[start].add("entry inside operand")
                old = owners.setdefault(i, (pos, size))
                if old != (pos, size):
                    for start in (old[0], pos):
                        blocked[start].add("overlapping instructions")
            if pos in blocked:
                continue
            value = int.from_bytes(image[pos+1:pos+size], "little")
            ins = instructions[pc] = Instruction(pc, op, mode, size, value)
            contexts[pc].add(state)
            after = state.after(op, value)
            following = local(pc, pc + size)

            def add(target, kind, context=after):
                edges.add((pc, kind, target))
                queue.append((target, context))

            if op in ("rts", "rtl", "rti", "brk", "cop", "stp", "wai", "wdm"):
                stops.add((pc, op))
            elif mode in ("table", "vector", "ind"):
                stops.add((pc, "indirect " + mode))
            elif op in ("jmp", "jml", "jsr", "jsl"):
                add(ins.target, op)
                if op in ("jsr", "jsl"):
                    summary = (returns or {}).get(pc)
                    if (summary and (summary.op, summary.target) == (op, ins.target)
                            and summary.entry.accepts(state)):
                        add(following, "verified return", summary.returned)
                    else:
                        stops.add((following, "unknown return state"))
            elif mode in ("rel", "far"):
                if op in ("bcc", "bcs"):
                    taken = int(op == "bcs")
                    if after.carry != 1 - taken:
                        add(ins.target, "taken", replace(after, carry=taken))
                    if after.carry != taken:
                        add(following, "fallthrough", replace(after, carry=1-taken))
                else:
                    add(ins.target, "taken")
                    if op not in ("bra", "brl"):
                        add(following, "fallthrough")
            else:
                add(following, "next")
        if len(blocked) == previous:
            return Graph(instructions, dict(contexts), edges, stops, dict(blocked))
