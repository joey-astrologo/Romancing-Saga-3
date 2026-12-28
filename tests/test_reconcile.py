"""Private probes have synthetic failure cases, including a valid but wrong return."""
import unittest

from tools import reconcile, resume
from tools.cartridge import BASE, Span


class ReconcileTest(unittest.TestCase):
    def test_redirect(self):
        regs = (8, 16, 24, 126, 2304)
        dest = BASE+1
        rows = [(1, "resume", 0xFEA032, 100, 32, dest, 0, 4, *regs),
                (1, "resume", 0xFEA0B1, 100, 32, 0xFEB859, dest, 4, *regs),
                (1, "resume", 0xFEB859, 104, 0, 0, dest, 32, *regs),
                (1, "resume", 0xFEB884, 104, 0, 0, dest, 32, *regs),
                (1, "land", dest, 169, 104, 32, *regs)]
        def check(data, size=2):
            return resume.check(data, bytes((0, 169, 0, 0)), {1: size})
        self.assertEqual(check(rows)["destinations"], {"C00001": 1})
        for pos, field in ((0, 5), (1, 5), (2, 6), (3, 3), (4, 2), (4, 5), (4, -1)):
            bad = list(rows)
            changed = list(bad[pos])
            changed[field] ^= 1
            bad[pos] = tuple(changed)
            with self.assertRaises(ValueError):
                check(bad)
        with self.assertRaises(ValueError):
            check(rows[:-1])
        with self.assertRaises(ValueError):
            check(rows, 3)

    def test_quadrants(self):
        image, refs = bytearray(0x20000), {}
        for i, p in enumerate((0x1B16A, 0x1B17F, 0x1B191, 0x1B1A6)):
            t = 0x1AF41+6*i
            refs[t] = 1
            image[p:p+6] = bytes([169, t & 255, 175, 141, 176, 17])
            refs[p] = refs[p+3] = 3
        self.assertEqual(reconcile.quadrants(image, refs)[-1], "C1AF53")
        for pc in (p+1, p+4):
            image[pc] ^= 1
            with self.assertRaises(ValueError):
                reconcile.quadrants(image, refs)
            image[pc] ^= 1
        del refs[t]
        with self.assertRaises(ValueError):
            reconcile.quadrants(image, refs)

    def test_contract(self):
        span = Span(0, 2, "cpu", "Call", "code/entry.asm")
        catalog = dict(functions=[dict(name="Call", reviewed=True, observed=True,
                                       pc="C00000", sources=[["C00010", "jsr"]])])
        row = dict(name="Call", at="C00000", caller="C00010", mode=[0, 32, 126, 0],
                   purpose="Wait", inputs="None", result="None", effects="Delay",
                   limits="Synthetic", exit="rts")
        def check(data):
            return reconcile.contracts(data, bytes((234, 96)), [span], {0: 1, 1: 1},
                                       {0: {(0, 32, 126, 0)}}, catalog)
        self.assertEqual(check([row])[0]["size"], 2)
        for change in (dict(at="C00001"), dict(mode=[0, 0, 126, 0]), dict(caller="C00011"),
                       dict(exit="rtl"), dict(name="Different"), dict(limits="")):
            with self.assertRaises(ValueError):
                check([dict(row, **change)])
        with self.assertRaises(ValueError):
            check([row, row])

    def test_raw_shapes_are_not_edges(self):
        catalog = dict(functions=[], direct=[], indirect=[], synthetic_returns={})
        gaps = [dict(start="C00002", size=4)]
        reconcile.leads(bytes.fromhex("ea60220000c0"), {0: 1, 1: 1}, [], catalog, gaps)
        self.assertEqual(gaps[0]["long_shapes"][0]["target"], "C00000")
        self.assertFalse(catalog["direct"])

    def test_copy_roles(self):
        data = dict(moves=[[f"{pc:06X}", "mvn", bank, 126, []]
                           for pc, (bank, _) in reconcile.COPIES.items()])
        reconcile.moves(data)
        self.assertEqual(len(data["copy_roles"]), 15)
        data["moves"][0][3] = 127
        with self.assertRaises(ValueError):
            reconcile.moves(data)

    def test_phase_gate(self):
        from tools.native_report import verify
        checks = ("conflicts", "pending", "destinations", "unbound_indexed",
                  "additional_wram", "unresolved_slots", "unnamed_entries")
        baseline = dict(dict.fromkeys(checks, 0), bound_indirect=1, indirect=1,
                        contracts=1, observed=1, reviewed_observed=1)
        verify(baseline)
        for field in baseline:
            with self.assertRaises(ValueError):
                verify({**baseline, field: 1-baseline[field]})
