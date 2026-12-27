"""Synthetic army table invariants."""
from unittest import TestCase

from tools import army_tables as army


class ArmyTables(TestCase):
    def test_grid(self):
        raw = b"".join((32*k).to_bytes(2, "little")+bytes([252, 255, 0, 16, 0, 1])
                       for k in range(16))
        self.assertEqual(army.layout(raw, False)[15]["byte_offset"], 480)
        for i in range(8):
            bad = bytearray(raw)
            bad[i] ^= 1
            with self.assertRaises(ValueError):
                army.layout(bad, False)
        with self.assertRaises(ValueError):
            army.layout(raw, True)

    def test_packed(self):
        raw = bytearray()
        for k in range(18):
            bit = (16-2*k) % 16
            mask = 65536-2**(bit or 2)
            raw.extend((k*14//16*32).to_bytes(2, "little"))
            raw.extend(mask.to_bytes(2, "little"))
            raw.extend([bit, 16-bit, k % 8 == 7, not k % 8])
        rows = army.layout(raw, True)
        self.assertEqual([r["right"] for r in rows[:4]], [0, 14, 12, 10])
        self.assertTrue(rows[15]["hold"])
        raw[62] = 0
        with self.assertRaises(ValueError):
            army.layout(raw, True)

    def test_mixed_vectors(self):
        self.assertEqual(army.slots("ArmyBonusChecks"), (1, 3, 6, 8, 11))
        self.assertTrue(army.field("ArmyBonusChecks", 5, ".db", 1))
        self.assertFalse(army.field("ArmyBonusChecks", 5, ".dw", 2))
        self.assertFalse(army.field("ArmyBonusChecks", 1, ".dw", 2))
        self.assertEqual(len(army.slots("ArmyButtonVectors")), 36)
