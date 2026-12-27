"""Synthetic native evidence and WRAM transfer checks."""
from dataclasses import asdict
from pathlib import Path
import unittest

from tools import bindings, check_files, integration as join, reach
from tools.cartridge import BASE, Span
from tools.survey import Sample


class JoinTest(unittest.TestCase):
    def test_computed_binding(self):
        entries = {8: (BASE+40, "row"), 10: (BASE+48, "row"), 12: (BASE+48, "other")}
        row = dict(pc="C00123", operand="C0FFFE", slots=[(10, BASE+8, BASE+40)])
        def check(site):
            bindings.check(site, ("row",), entries, {"row": {8, 10}}, {40: 1})
        check(row)
        self.assertEqual((row["table_words"], row["table_targets"], row["table_pending"]), (2, 2, 1))
        for x, p, t in ((11, 8, 40), (10, 8, 48), (14, 12, 48), (11, 9, 40)):
            with self.assertRaises(ValueError):
                check(dict(row, slots=[(x, BASE+p, BASE+t)]))

    def test_region_point(self):
        raw = bytes([8, 9, 22, 13, 0x34, 0x92, 48, 80, 4, 0, 0, 7, 255])
        flags = bytes([0, 128])+bytes(30)
        point = bytes([48, 80, 32, 24, 1, 9, 22, 13, 7, 34, 0x92])
        reach.check_points(raw, flags, point)
        stale = point[:4]+bytes([0])+point[5:8]+b"abc"
        reach.check_points(raw, bytes(32), stale)
        for data, row in ((raw[:-1], point), (raw, stale), (raw, point[:-1]),
                          (raw, point[:-1]+bytes(1)), (raw, point[1:]+bytes(1))):
            with self.assertRaises(ValueError):
                reach.check_points(data, flags, row)

    def test_observations(self):
        sample = Sample(0x80FF00, 169, 0, 32, 126, 0, 0, 0, 0, 8129, 0, 1, 0)
        data = dict(file="00FF00", size=2, observations=[asdict(sample)])
        rom = bytes(0xFF00)+bytes([169, 0, 0])
        def decode():
            return list(join.observations({"instructions": [data]}, rom, True))
        self.assertEqual(decode(), [(0xFF00, 2, sample)])
        for change in (dict(ps=0), dict(pc=0x7EFF00), dict(opcode=0)):
            data["observations"] = [dict(asdict(sample), **change)]
            with self.assertRaises(ValueError):
                decode()

    def test_overlap(self):
        s = Sample(BASE, 0, 0, 32, 126, 0, 0, 0, 0, 8129, 0, 1, 0)
        groups = dict(one=[(0, 2, s)], two=[(0, 2, s)])
        live, contexts, modes, summary = join.merge(bytes(4), {0: 2}, [], groups)
        self.assertEqual(live, {0: 2})
        self.assertEqual(contexts[0], {"one", "two"})
        self.assertEqual(len(modes[0]), 1)
        self.assertEqual(summary["two"]["reviewed"], 1)
        for refs in ({0: 3}, {1: 1}):
            with self.assertRaises(ValueError):
                join.merge(bytes(4), refs, [], groups)
        for kind in ("table", "events"):
            with self.assertRaises(ValueError):
                join.merge(bytes(4), {}, [Span(1, 2, kind, "Data", "data.asm")], groups)
        with self.assertRaises(ValueError):
            join.merge(bytes(4), {}, [], dict(groups, three=[(1, 1, s)]))

    def test_indexed_transfer(self):
        rom = bytes([0xFC, 4, 0, 0x60, 6, 0, 0x60])
        def cpu(pc, op):
            return (1, "reach", BASE+pc, op, 32, 126, 0, 0, 0, 0, 8000)
        rows = [cpu(0, 252), (1, "index", BASE, 0), cpu(6, 96)]
        self.assertEqual(reach.observe(rows, rom)[2], [[BASE, 0, BASE+4, BASE+6]])
        with self.assertRaises(ValueError):
            reach.observe(rows[:2], rom)
        self.assertEqual(len(reach.observe(rows+[(1, "reach", 0x7E2345, 96)], rom)[1]), 1)

    def test_generated_copy(self):
        image = bytes(0x200000)
        rows = [(1, "move", 223, 0xB1A0, 0x4000, 0x547EDF6B, 0),
                (1, "move", 222, 0xCC00, 0x4080, 0x547EDE6B, 0),
                (1, "moves", 0xC4C466, 146)]
        self.assertEqual(reach.portrait(rows, image)["entry"], 0x7E0A0A)
        for bad in (rows[0][:-1]+(1,), rows[0][:-2]+(0x547EDE6B, 0)):
            with self.assertRaises(ValueError):
                reach.portrait([bad]+rows[1:], image)

    def test_ledger_guard(self):
        path = Path("analysis/ownership.json")
        valid = b'[\n  {"start":"000000","end":"400000","kind":"opaque"}\n]\n'
        check_files.check(path, valid)
        for item in (valid+b" ", valid.replace(b'400000', b'3FFFFF'),
                     valid.replace(b'}', b',"extra":1}')):
            with self.assertRaises(ValueError):
                check_files.check(path, item)
        with self.assertRaises(ValueError):
            check_files.check(Path("src/wram.asm"), b'.DB $12')
