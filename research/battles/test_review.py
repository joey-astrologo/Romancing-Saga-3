"""No emulator, generated report, cartridge or managed assembly needed."""
import unittest

from research import managed
from .audit import candidate, original
from .checks import check, trace


class BattleTests(unittest.TestCase):
    def test_mixed_attack_and_exclusions(self):
        row = [0]*32
        row[6] = 1
        self.assertFalse(candidate(row, 15))
        for field in range(9, 13):
            row[field] = 1
            self.assertTrue(candidate(row, 15))
            row[field] = 0
        row[12] = row[31] = 1
        self.assertFalse(candidate(row, 15))
        row[31], row[25] = 0, 23
        self.assertFalse(candidate(row, 15))

    def test_missing_inputs(self):
        with self.assertRaises(ValueError):
            original(bytes(10))
        for lines in ([], ["DONE 2400 bolt"], ["menu 12 1 1", "gate 11 2", "DONE 1420 reverse"]):
            with self.assertRaises(ValueError):
                trace(lines, "reverse")

    def test_menu(self):
        lines = ["menu 1224 021A4B 1", "last 1420 301 4 0 1 0", "DONE 1420 crescent"]
        self.assertEqual(check("crescent", lines)["learned_bit"], 9)
        with self.assertRaises(ValueError):
            check("reverse", lines[:-1] + ["DONE 1420 reverse"])

    def test_initializers_with_double(self):
        ops = [(1, "int", 1), (2, "newarr", "row"), (3, "dup", None),
               (4, "int", 0), (5, "ldc.r8", "0.5"), (6, "newobj", "row..ctor"),
               (7, "stelem.ref", None), (8, "stsfld", "rows")]
        self.assertEqual(managed.literals(ops, {"row"})["row"], [[0.5]])

    def test_delayed_charge_and_hit(self):
        def event(tag, flags, points):
            return f"{tag} 2 153D 52 80 {flags} 1 3A2 2710 {points} 32 0 0 0 3A2"
        log = ["menu 1 0304515F 1", event("charge", 0, "32"), event("paid", 0, "29"),
               event("charge", 1, "29"), event("paid", 1, "29"), event("damage", 1, "29"),
               event("endturn", 0, "29"), "last 2700 301 6", "DONE 2700 slam"]
        self.assertEqual(check("slam", log)["wp"], [50, 41, 41])
        for at in (4, 5):
            bad = log.copy()
            bad[at] = event("paid", 1, "20") if at == 4 else event("damage", 0, "29")
            with self.assertRaises(ValueError):
                check("slam", bad)

    def test_diagnostic_cannot_pass_as_original(self):
        def event(tag, flags):
            return f"{tag} 2 1588 51 8B {flags} 1 3A2 2710 A 0 0 0 0 3A2"
        action = " 2 1597 CD 0 4 1 3A2 2710 A 0 0 0 0 3A2"
        log = ["menu 1 0304515F 1", event("accepted", 0), event("prepared", 4),
               "action"+action, "charge"+action, "paid"+action, "gate 2 FE29D0 4 8B 0",
               "decision 2 FE29D0 2 8B", "endturn 3 FFFF 0 0 4 1 255 2710 A 0 0 0 20 3A2",
               "reset 4 0 2 0 FF", "last 2400 301 6", "DONE 2400 bolt"]
        self.assertEqual(check("bolt", log)["hp"], 597)
        for extra in ("roll"+action, "bypass 2 FE29D0", "returnhit"+action):
            with self.assertRaises(ValueError):
                check("bolt", log[:7] + [extra] + log[7:])
