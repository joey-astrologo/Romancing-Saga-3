"""Synthetic paths independent of game bytes, Mesen and WLA."""
import unittest

from tools.flow import State, traverse
from tools.pilot import candidate, discrepancies
from tools.route import decode, dispatch, event_range

BASE = 0xC00000
NATIVE = State(0, 1, 0)


def walk(code, state=NATIVE, *, seeds=None, data=()):
    image = bytes.fromhex(code)
    return traverse(image, seeds or [(BASE, state)], [(BASE, BASE+len(image))], data)


class ContextTests(unittest.TestCase):
    def test_transition_and_explicit_assembly(self):
        graph = walk("18 FB C2 30 A9 12 34 A2 12 34 E2 30 A9 12 A2 12 60", State(1, 1, 1))
        self.assertFalse(graph.conflicts)
        self.assertEqual([i.size for i in graph.instructions.values()], [1,1,2,3,3,2,2,2,1])
        for op in ("lda.w #$3412", "ldx.w #$3412", "lda.b #$12", "ldx.b #$12"):
            self.assertIn(op, candidate(graph))

    def test_emulation_forces_narrow(self):
        graph = walk("38 FB C2 30 A9 12 A2 34 60", State(0, 0, 0))
        self.assertEqual(graph.instructions[BASE+4].size, 2)
        self.assertEqual(graph.instructions[BASE+6].size, 2)

    def test_unknown_carry_and_restored_status(self):
        for prefix, at in (("FB", 1), ("28", 1), ("69 01 02 FB", 4)):
            g = walk(prefix+" A9 01 60", State(0,0,0))
            self.assertIn(at, g.conflicts)
            self.assertNotIn(BASE+at, g.instructions)
        g = walk("28 C2 20 A9 01 02 60")
        self.assertEqual(g.instructions[BASE+3].size, 3)

    def test_real_join_retracts_downstream(self):
        # BEQ can reach LDA directly or through REP. Its length is disputed.
        g = walk("F0 02 C2 20 A9 77 EA 60")
        self.assertIn("conflicting widths", g.conflicts[4])
        self.assertEqual(set(g.instructions), {BASE, BASE+2})
        with self.assertRaises(ValueError):
            candidate(g)

    def test_context_join_with_equal_lengths(self):
        g = walk("F0 02 C2 20 E2 20 A9 01 60")
        self.assertEqual(len(g.contexts[BASE+4]), 2)
        self.assertEqual(g.instructions[BASE+6].size, 2)
        self.assertFalse(g.conflicts)

    def test_data_overlap_in_operand(self):
        g = walk("EA A2 11 22 60", data=[(3, 4)])
        self.assertIn("code/data overlap", g.conflicts[1])
        self.assertEqual(set(g.instructions), {BASE})

    def test_unsupported_target_inside_operand(self):
        # Conditional branch reaches the final operand byte of LDX.
        for byte in ("FF", "EA"):
            g = walk(f"F0 02 A2 00 {byte} 60")
            self.assertIn(2, g.conflicts)
            self.assertIn(4, g.conflicts)
            self.assertEqual(set(g.instructions), {BASE})

    def test_mirror_conflict_and_bus_identity(self):
        data = bytes(0x8000) + bytes.fromhex("A9 01 EA 60")
        alt = BASE+0x8000
        regions = [(0x8000, 0x8004), (alt, alt+4)]
        g = traverse(data, [(0x8000,NATIVE), (alt,State(0,0,0))], regions)
        self.assertIn(0x8000, g.conflicts)
        self.assertFalse(g.instructions)
        g = traverse(data, [(0x8000,NATIVE), (alt,NATIVE)], regions)
        self.assertEqual(set(g.instructions), {0x8000, alt, 0x8002, alt+2, 0x8003, alt+3})

    def test_bank_wrap_and_non_rom(self):
        data = bytearray(65536)
        data[0] = 0x60
        data[-2:] = bytes.fromhex("80 00")
        g = traverse(data, [(BASE+65534,NATIVE)], [(BASE,BASE+65536)])
        self.assertIn((BASE+65534, "taken", BASE), g.edges)
        g = traverse(data, [(0x7E0000,NATIVE)], [(0x7E0000,0x7F0000)])
        self.assertIn((0x7E0000, "non-ROM"), g.stops)
        self.assertIn(0, walk("A2 FF").conflicts)

    def test_calls_and_indirect_stops(self):
        for code, pos, kind in [("20 04 00 EA 60", 4, "jsr"), ("22 05 00 C0 EA 6B", 5, "jsl")]:
            g = walk(code)
            self.assertIn((BASE,kind,BASE+pos), g.edges)
            self.assertNotIn(BASE+pos-1, g.instructions)
            self.assertIn((BASE+pos-1,"unknown return state"), g.stops)
        for code in ("7C 00 01", "DC 00 01", "6C 00 01", "40", "60", "6B"):
            self.assertEqual(len(walk(code+" EA").instructions), 1)

    def test_compare_rejects_faulty_predictions(self):
        g = walk("EA 60")
        metrics = discrepancies(g, [(BASE, State(0,0,0)), (BASE+2,NATIVE)], {0: 2, 2: 1})
        self.assertEqual(metrics["false_starts"], ["000001"])
        self.assertEqual(metrics["missed_observed"], ["000002"])
        self.assertEqual(metrics["wrong_lengths"], ["000000"])
        self.assertEqual(metrics["incompatible_states"], ["C00000"])


class TraceTests(unittest.TestCase):
    def test_directory_arithmetic(self):
        image = bytes(0x3C0000) + bytes.fromhex("03 00 03 00 09 00")
        self.assertEqual(event_range(image, 0x800), (0xFC,0x800,0x803))
        self.assertEqual(event_range(image, 0x801), (0xFC,0x803,0x803))
        self.assertEqual(event_range(image, 0x802), (0xFC,0x803,0x809))

    def test_dispatch_guards(self):
        rows = decode("""VM 90 0846 FC 1400
X 90 C01BC6 A7 24 0 7E 0000 0000 0000 0000
R 90 FC1400 21
X 90 C01BDA 7C 24 0 7E 0000 0000 0002 0000
R 90 C03AD8 01
R 90 C03AD9 00
HANDLER 90 C00001 EA
DONE 91""")
        image = bytes([0,0xEA])
        self.assertEqual(dispatch(rows,image), ("21","C00001"))
        for i, field in [(2,2),(3,9),(4,2),(5,2),(6,2)]:
            bad = list(rows)
            row = list(rows[i])
            row[field] ^= 1
            bad[i] = tuple(row)
            with self.assertRaises(ValueError):
                dispatch(bad,image)

    def test_missing_completion(self):
        with self.assertRaises(ValueError):
            decode("LOOP 32768")
