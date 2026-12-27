"""Independent edge, CPU context and operand-base fixtures."""
from dataclasses import replace
import unittest

from tools import frontier, survey
from tools.cartridge import BASE
from tools.flow import CallSummary, Instruction, OPS, State, length, traverse
from tools.pilot import candidate

NATIVE = State(0, 1, 0, None, 0x7E, 0)


class Traversal(unittest.TestCase):
    def test_instruction_matrix(self):
        self.assertEqual(set(OPS), set(range(256)))
        for code, spec in OPS.items():
            _, _, mode = spec.partition(" ")
            wide = length(mode, State(0, 0, 0))
            narrow = length(mode, State(0, 1, 1))
            self.assertIn(wide, (1, 2, 3, 4))
            self.assertEqual(wide-narrow, int(mode in ("m", "x")))
            self.assertEqual(length(mode, State(1, 0, 0)), narrow)
        self.assertEqual(OPS[0xFC], "jsr table")
        self.assertEqual(OPS[0x62], "per per")

    def test_call_summary_is_scoped(self):
        raw = bytes.fromhex("20 07 00 A9 01 23 60 C2 20 60")
        summary = CallSummary("jsr", BASE+7, NATIVE, State(0, 0, 0))
        def walk(rule):
            return traverse(raw, [(BASE, NATIVE)], [(BASE, BASE+len(raw))], returns={BASE: rule})
        g = walk(summary)
        self.assertEqual(g.instructions[BASE+3].size, 3)
        self.assertIn((BASE, "verified return", BASE+3), g.edges)
        for bad in (replace(summary, target=BASE+1), replace(summary, op="jsl"),
                    replace(summary, entry=State(0, 0, 0))):
            self.assertNotIn(BASE+3, walk(bad).instructions)
        self.assertIn(3, walk(replace(summary, returned=State(0, None, 0))).conflicts)

    def test_non_linear_instructions(self):
        for raw in ("00 42", "02 33", "42 99", "DB", "CB", "FC 00 10"):
            image = bytes.fromhex(raw+" EA 60")
            g = traverse(image, [(BASE, NATIVE)], [(BASE, BASE+len(image))])
            self.assertEqual(list(g.instructions), [BASE])
        self.assertIsNone(NATIVE.after("tcd", 0).direct)
        self.assertEqual(NATIVE.after("mvn", 0xC37F).dbr, 0x7F)
        self.assertIsNone(State(0, 0, 0, 1).after("ror", 0).carry)

    def test_word_table_aliases_and_banks(self):
        self.assertEqual(frontier.table(bytes.fromhex("34 12 34 12"), BASE, 2), [0xC01234]*2)
        for pc, count in ((BASE, 3), (BASE+0xFFFF, 1), (BASE, 0)):
            with self.assertRaises(ValueError):
                frontier.table(bytes(4), pc, count)

    def test_candidates_use_names_and_collapse_mirrors(self):
        image = bytes(32768)+bytes.fromhex("20 03 80 60")
        g = traverse(image, [(p, NATIVE) for p in (0x8000, 0xC08000)],
                     [(0x8000, 0x8004), (0xC08000, 0xC08004)])
        source = candidate(g, {0x8003: "Example"})
        self.assertEqual(source.count("jsr.w Example"), 1)
        self.assertEqual(source.count("Example:"), 1)

    def test_operand_bases_are_not_dynamic_destinations(self):
        for op, mode, value, expected in [
                ("sta", "dpx", 0x17, (0x7E0017, "write", "dpx")),
                ("inc", "abs", 0xF817, (0x7EF817, "modify", "abs")),
                ("sta", "ptry", 0x78, (0x7E0078, "pointer", "ptry")),
                ("lda", "long", 0x801300, (0x7E1300, "read", "long")),
                ("sta", "long", 0x002100, (0x002100, "write", "long")),
                ("jsr", "abs", 0x1234, None)]:
            ins = Instruction(BASE, op, mode, length(mode, NATIVE), value)
            self.assertEqual(survey.memory(ins, NATIVE), expected)


class Survey(unittest.TestCase):
    trace = ("X 00FF00 78 1 34 00 0000 0000 0000 0000 01FF 0 1 0\n"
             "X 00FF01 18 1 34 00 0000 0000 0000 0000 01FF 0 1 0\n"
             "E 00FF00 00FF01 1\nDONE 65\n")

    def test_completion_traffic_and_bytes(self):
        for bad in (self.trace[:-10], self.trace.replace("00FF01 1\n", "00FF01 2\n"),
                    self.trace.replace("1 34", "1 24"), self.trace.replace("E 00FF00", "E 00FF02")):
            with self.assertRaises(ValueError):
                survey.parse(bad)
        rows, edges = survey.parse(self.trace)
        image = bytes(0xFF00)+bytes.fromhex("78 18")
        graph = survey.decode(image, rows, edges, [])
        self.assertIn((0xFF00, "next", 0xFF01), graph.edges)
        with self.assertRaisesRegex(ValueError, "in data"):
            survey.decode(image, rows, edges, [(0xFF01, 0xFF02)])
        with self.assertRaisesRegex(ValueError, "Opcode"):
            survey.decode(image[:-1]+b"\x38", rows, edges, [])
        with self.assertRaisesRegex(ValueError, "transition"):
            survey.decode(image, rows, {(0xFF00, 0xFF00): 1}, [])

    def test_mismatched_live_and_static_widths(self):
        rows, edges = survey.parse(self.trace)
        image = bytes(0xFF00)+bytes.fromhex("78 18")
        graph = survey.decode(image, rows, edges, [])
        window = [(0xFF00, 0xFF02)]
        with self.assertRaisesRegex(ValueError, "Listing"):
            frontier.compare(graph, rows, {0xFF00: 2}, window)
        graph.contexts[0xFF00] = {NATIVE}
        with self.assertRaisesRegex(ValueError, "state"):
            frontier.compare(graph, rows, {}, window)

    def test_opening_tolerance(self):
        rows, edges = survey.parse(self.trace)
        graph = survey.decode(bytes(0xFF00)+bytes.fromhex("78 18"), rows, edges, [])
        original = survey.opening_signature(rows, graph)
        graph.edges.update({(0xFF01, "interrupt", 0xFF07), (0xFF07, "rti", 0xFF01)})
        self.assertEqual(original, survey.opening_signature(rows, graph))
        graph.edges.add((0xFF00, "call", 0xFF07))
        self.assertNotEqual(original, survey.opening_signature(rows, graph))
        rows[0xFF00][0] = replace(rows[0xFF00][0], dbr=0x7E)
        self.assertNotEqual(original[0], survey.opening_signature(rows, graph)[0])

    def test_missing_or_wrong_hardware(self):
        for trace in ("", "IO write C00B9E 002100 00"):
            with self.assertRaisesRegex(ValueError, "startup I/O"):
                frontier.hardware(trace)


class Promotion(unittest.TestCase):
    def test_listing_wrap_and_long_line_numbers(self):
        from tools.audit import listing
        for n in (9999, 10000, 100000):
            line = f"{n:5} 00C0 0000 0000 00AA 00AA   " + "78".ljust(32) + "sei"
            self.assertEqual(listing(line, ["sei"]*n), {0xAA: ("sei", b"\x78")})
            wrapped = line[:-3]+".db 1\n12 34"
            self.assertEqual(listing(wrapped, [".db 1"]*n), {0xAA: (".db", b"\x78\x12\x34")})
        with self.assertRaisesRegex(ValueError, "continuation"):
            listing("12 34", [])

    def test_split_opaque_only(self):
        from tools.claim import claim
        original = [dict(start="000000", end="020000", kind="opaque")]
        rows = claim(original, 4, 10, "Name", "test.asm")
        self.assertEqual(len(original), 1)
        self.assertEqual([r["kind"] for r in rows], ["opaque", "cpu", "opaque"])
        self.assertEqual(rows[0]["end"], rows[1]["start"])
        self.assertEqual(rows[1]["end"], rows[2]["start"])
        for a, b, name in [(1, 1, "New"), (3, 7, "New"), (5, 6, "New"),
                           (12, 20, "Name"), (65535, 65537, "New")]:
            with self.assertRaises(ValueError):
                claim(rows, a, b, name, "test.asm")


class BootTiming(unittest.TestCase):
    @staticmethod
    def example(n):
        rows, edges = frontier.boot_timing(n)
        return {"instructions": [dict(pc=k, observations=[dict(v, sp=123)]) for k,v in rows.items()],
                "edges": [[a, "test", b, value] for (a,b), value in edges.items()]}

    def test_only_two_complete_profiles(self):
        first, second = self.example(28), self.example(26)
        self.assertEqual(frontier.timing_signature(first)[1], frontier.timing_signature(second)[1])
        self.assertNotEqual(first, second)
        second["instructions"][1]["observations"][0]["sp"] += 1
        self.assertNotEqual(frontier.timing_signature(first)[1], frontier.timing_signature(second)[1])
        with self.assertRaises(ValueError):
            self.example(27)
        for key in ("instructions", "edges"):
            bad = self.example(28)
            bad[key][1] = self.example(26)[key][1]
            with self.assertRaises(ValueError):
                frontier.timing_signature(bad)
