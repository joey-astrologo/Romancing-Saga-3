"""Prepare named review drafts from witnessed or independently seeded instructions.

Never writes project source or changes ownership. Resolve all control-flow
labels and explicitly supply the extent and purpose of each proposed block.
"""
import re

from .cartridge import physical, require, verify
from .flow import State, traverse
from .survey import decode, parse


def constant(operand, definitions):
    """Resolve a known base and optional decimal or hex offset for review."""
    match = re.fullmatch(r"(\w+)(?:\+(\$?[0-9A-Fa-f]+))?", operand)
    if not match or match[1] not in definitions:
        return None
    offset = match[2] or "0"
    delta = int(offset[1:], 16) if offset.startswith("$") else int(offset)
    return definitions[match[1]]+delta


class Draft:
    def __init__(self, root, trace=None, opening=False):
        self.image = (root / "build/rs3.sfc").read_bytes()
        verify(self.image)
        trace = trace or root / "build" / ("opening" if opening else "survey") / "original/survey.tsv"
        rows, edges = parse("\n".join(s for s in trace.read_text().splitlines()
                                      if s.startswith(("X ", "E ", "DONE "))), opening=opening)
        graph = decode(self.image, rows, edges, [])
        self.ins = graph.instructions
        self.observed = set(self.ins)
        self.constants = {}
        self.hardware = {}
        for src in ("hardware.asm", "wram.asm"):
            text = (root / "src" / src).read_text()
            for k, v in re.findall(r"^\.DEFINE\s+(\w+)\s+\$([0-9A-Fa-f]+)", text, re.M):
                self.constants[k] = int(v, 16)
                if src == "hardware.asm" and int(v, 16) >= 0x2100:
                    self.hardware[int(v, 16)] = k

    def seed(self, start, end, state=State(0, 1, 0)):
        """Extend only from an explicit entry up to control-flow stops."""
        graph = traverse(self.image, [(start, state)], [(start, end)])
        require(not graph.conflicts, f"Static conflicts {graph.conflicts}")
        for pc, ins in graph.instructions.items():
            require(self.ins.setdefault(pc, ins) == ins, f"Width disagreement at {pc:06X}")
        return graph.stops

    def section(self, start, end, name, description, *, labels=None, operands=None,
                comments=None, io=False):
        """Symbols and operand overrides are keyed by instruction PC."""
        labels, operands, comments = dict(labels or {}), operands or {}, comments or {}
        labels[start] = name
        p = physical(start)
        require(start < end and physical(end-1)-p == end-start-1 and
                start >> 16 == (end-1) >> 16, "Section must fit one ROM bank")
        lines = ["; "+line for line in description.splitlines()]
        lines += [f".BANK {p >> 16} SLOT 0", f".ORG \u0024{p & 65535:04X}", f'.SECTION "{name}" FORCE']
        pc = start
        used = set()
        while pc < end:
            require(pc in self.ins, f"No evidence at {pc:06X}")
            ins = self.ins[pc]
            used.add(pc)
            if pc in labels:
                lines.append(labels[pc]+":")
            text = ins.asm()
            if ins.mode in ("rel", "far"):
                require(ins.target in labels, f"Name branch target {ins.target:06X}")
                text = f"{ins.op} {ins.relative_label(labels[ins.target])}"
            elif ins.op in ("jsr", "jsl", "jmp", "jml") and ins.mode in ("abs", "long"):
                if ins.target in labels:
                    text = text.split()[0]+" "+labels[ins.target]
            else:
                operand = operands.get(pc)
                if operand is None and (ins.mode == "long" or io and ins.mode == "abs"):
                    operand = self.hardware.get(ins.value)
                if operand is not None:
                    value = constant(operand, self.constants)
                    require(value is None or value == ins.value, f"Wrong {operand} at {pc:06X}")
                    text, n = re.subn(r"\$[0-9A-F]+", operand, text)
                    require(n == 1, f"Invalid operand replacement at {pc:06X}")
            if pc in comments:
                text = f"{text:<27} ; {comments[pc]}"
            lines.append("    "+text)
            pc += ins.size
        require(pc == end and (operands.keys() | comments.keys()) <= used, "Draft extent mismatch")
        require(all(k in used for k in labels if start <= k < end), "Label inside operand")
        return "\n".join(lines+[name+"End:", ".ENDS", ""])
