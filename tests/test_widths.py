import unittest

from tools.widths import inspect


class Widths(unittest.TestCase):
    def test_cross_section_branch(self):
        # REP then BRA over SEP. Both listings encode identical bytes.
        image = bytes.fromhex("C2 20 80 02 E2 20 29 00 01 EA")
        self.assertEqual(inspect(image, {0: 2, 2: 2, 6: 3, 9: 1})["constrained"], 1)
        with self.assertRaisesRegex(ValueError, "M width"):
            inspect(image, {0: 2, 2: 2, 6: 2, 8: 2})

    def test_entry_vs_return(self):
        image = bytes.fromhex("E2 10 20 09 00 A2 34 12 60 A2 10 60")
        rows = {0: 2, 2: 3, 5: 3, 8: 1, 9: 2, 11: 1}
        self.assertEqual(inspect(image, rows)["unconstrained"], 1)
        with self.assertRaisesRegex(ValueError, "X width"):
            inspect(image, {**rows, 9: 3})

    def test_status_boundary(self):
        for op in (0x28, 0xFB):
            self.assertEqual(inspect(bytes([0xE2, 0x20, op, 0xA9, 1, 0]),
                                     {0: 2, 2: 1, 3: 3})["constrained"], 0)

    def test_branch_over_wide_margin_path(self):
        # C0:A5B6 pattern. A short immediate followed by STA direct
        # can also be parsed as a wide immediate and a single-byte TYA.
        # Only the narrow path reaches the store. Both arms rejoin wide.
        image = bytes.fromhex("C9 07 F0 07 C2 20 A9 40 00 80 06 A9 02 85 98 C2 20 29 FF 00")
        rows = {0: 2, 2: 2, 4: 2, 6: 3, 9: 2, 15: 2, 17: 3}
        inspect(image, {**rows, 11: 2, 13: 2})
        with self.assertRaisesRegex(ValueError, "M width"):
            inspect(image, {**rows, 11: 3, 14: 1})
