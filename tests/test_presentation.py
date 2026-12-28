"""Synthetic C1 effect tracks. No cartridge required."""
from struct import pack_into
import unittest

from tools.presentation import check, check_jump


class Presentation(unittest.TestCase):
    def setUp(self):
        self.image = bytearray(0x2B0000)
        self.image[0x290123:0x290126] = bytes([170, 13, 3])
        pack_into("<HH", self.image, 0x1B2CB+680, 0x4100, 0x0301)
        pack_into("<H", self.image, 0x165AF+6, 0x67A5)
        pack_into("<H", self.image, 0x167A7, 0x4444)
        common = [0x301, 0x30D, 0x123, 128, 1]
        self.first = [0xC13ADE, 680, 31, 0x4100]+common
        self.second = [0xC165AC, 0x67A7, 31, 0x4444]+common
        self.targets = [0xC14100, 0xC14444]
        self.rows = [[0, "presentation", *self.first], [0, "arrived", *([self.targets[0]]*2)],
                     [0, "presentation", *self.second], [0, "arrived", *([self.targets[1]]*2)]]

    def test_pair_and_arrival(self):
        self.assertEqual(check(self.rows, self.image, self.targets),
                         [(0xC13ADE, 170, 0xC14100), (0xC165AC, 0x67A7, 0xC14444)])
        for invalid in (self.rows[:3], self.rows[2:], self.rows[:1]+self.rows[2:],
                        self.rows*2, self.rows[:3]+[self.rows[1]]):
            with self.assertRaises(ValueError):
                check(invalid, self.image, self.targets)
        with self.assertRaises(ValueError):
            check(self.rows, self.image, self.targets[:1])

    def test_track_and_gate(self):
        for record, field, bad in ((self.first, 1, 681), (self.first, 2, 1), (self.first, 4, 0),
                                   (self.first, 5, 7), (self.first, 7, 0), (self.first, 8, 128),
                                   (self.second, 1, 0x6702), (self.second, 3, 0x4100),
                                   (self.second, 5, 0x40E), (self.second, 7, 144)):
            row = record.copy()
            row[field] = bad
            with self.subTest(row=row), self.assertRaises(ValueError):
                check_jump(self.image, *row)

    def test_alternate_bank_and_directory(self):
        self.image[0x2A0123:0x2A0126] = bytes([171, 12, 3])
        pack_into("<H", self.image, 0x1662B+6, 0x88A9)
        pack_into("<H", self.image, 0x188A9, 0x4444)
        self.second[1] = 0x88A9
        self.second[5] = 0x30C
        self.second[7] |= 16
        self.assertEqual(check_jump(self.image, *self.second), 0x88A9)


class EffectLayouts(unittest.TestCase):
    def test_descriptors(self):
        from tools.effect_tables import command, field, COMMANDS
        self.assertTrue(field(COMMANDS, 4, ".dw", 2))
        self.assertTrue(field(COMMANDS, 6, ".db", 2))
        self.assertFalse(field(COMMANDS, 4, ".dw", 4))
        self.assertFalse(field(COMMANDS, 2, ".dw", 2))
        self.assertEqual(command(0x19, 0x4F42, 128, 0)["advance"], 0)
        for i, f, n in [(0x19, 128, 1), (1, 3, 2), (2, 4, 1), (3, 0, 6), (4, 0, 0)]:
            with self.assertRaises(ValueError):
                command(i, 0, f, n)

    def test_method_limits_and_overlap(self):
        from tools.effect_tables import method_slot, inspect
        self.assertEqual(method_slot(170, 249, 0x86DE), method_slot(171, 1, 0x86DE))
        for i, v, p in [(170, 3, 0x6645), (171, 52, 0x8A42), (170, 0, 0x6646)]:
            with self.assertRaises(ValueError):
                method_slot(i, v, p)
        for name in ["EffectDirectoryB", "FxDisableLineEffectsMethods"]:
            with self.assertRaises(ValueError):
                inspect(name, b"", {}, bytes(6))


class NativeEffectParameters(unittest.TestCase):
    def test_picture_masks(self):
        from tools.effect_parameters import parse
        raw = b"".join(((1 << n)-1).to_bytes(8, "little") for n in range(4, 65, 4))
        self.assertEqual(len(parse("DissolveMasks", raw)), 16)
        for changed in (raw[1:], bytes([240])+raw[1:8]+bytes([15, 15])+raw[10:], raw[:-1]+bytes([127])):
            with self.assertRaises(ValueError):
                parse("DissolveMasks", changed)

    def test_signed_magnitude_cycle(self):
        from tools.effect_parameters import parse
        wave = bytes(range(12))+bytes([0])+bytes(range(129, 140))
        self.assertEqual(len(parse("ColumnWaveCycle", wave)), 24)
        for b in (1, 128):
            with self.assertRaises(ValueError):
                parse("ColumnWaveCycle", wave[:12]+bytes([b])+wave[13:])

    def test_points(self):
        from struct import pack
        from tools.effect_parameters import field, parse
        name = "PairWindowB"
        valid = bytes([4])+pack("<BHhh", 12, 512, -24, 24)*4
        self.assertEqual(parse(name, valid)[1]["dx"], -24)
        for bad in (bytes([3])+valid[1:], valid[:-2]+bytes([25, 0])):
            with self.assertRaises(ValueError):
                parse(name, bad)
        self.assertTrue(field(name, 0, ".db", 1))
        self.assertTrue(field(name, 2, ".dw", 6))
        self.assertFalse(field(name, 2, ".db", 6))
        self.assertFalse(field(name, 3, ".dw", 6))
