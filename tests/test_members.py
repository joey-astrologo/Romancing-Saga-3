"""Synthetic boundaries for the roster and equipment models."""
import unittest

from tools import members as m
from tools.characters import summary


class Members(unittest.TestCase):
    def setUp(self):
        self.row = bytearray(48)
        self.row[3:6] = bytes([120, 128, 10])
        self.row[13:21] = bytes([129, 130, 131, 132, 133, 0xA3, 0xA2, 128])
        self.row[47] = 255

    def test_initialized_and_preserved_offsets(self):
        out = m.initialize(bytes([99])*128, 3, self.row, 16)
        self.assertEqual(out[20:26], bytes([150, 0, 150, 0, 10, 10]))
        self.assertEqual(out[37:42], bytes(range(2, 7)))
        self.assertEqual(out[26:30], bytes([32, 32, 15, 15]))
        self.assertEqual(out[42:49], bytes([0, 4, 0, 0, 0, 3, 1]))
        self.assertEqual(out[89:91]+out[122:], bytes([99])*8)
        self.assertEqual(m.points([50]*5), 250)

    def test_bit_boundaries(self):
        member = bytearray(128)
        member[7] = 255
        for bit in range(24):
            member[38:42] = bytes((1 << bit) >> shift & 63 for shift in range(0, 24, 6))
            packed = m.pack(member, bytes([77])*48, 0)
            self.assertEqual(packed[9], 128)
            self.assertEqual(int.from_bytes(packed[10:13], "little"), 1 << bit)
            self.assertEqual(packed[42:], bytes([77])*6)
            out = m.restore(packed, self.row, 0)
            self.assertEqual(out[38:42], member[38:42])
            self.assertEqual(out[7], 128)

    def test_one_school_per_group(self):
        member = bytearray(128)
        member[42:48] = bytes([0, 2, 8, 5, 4, 9])
        packed = m.pack(member, bytes(48), 1)
        self.assertEqual(packed[13:15], bytes([66, 4]))
        self.assertEqual(m.restore(packed, self.row, 1)[42:48], bytes([0, 2, 0, 0, 4, 0]))

    def test_delta_growth(self):
        p = bytearray(48)
        p[41] = 250
        for progress, hp, level in ((1, 0, 0), (2, 15, 0), (9, 15, 0), (10, 30, 1)):
            out = m.restore(p, self.row, progress)
            self.assertEqual(m.hp(out, 22), hp)
            self.assertEqual(m.hp(out, 20), 0)
            self.assertEqual(out[37], level)

    def test_reject_malformed_records(self):
        for data in (bytes(47), bytes([255])*48, bytes(49)):
            with self.assertRaises(ValueError):
                m.restore(data, self.row, 0)
        with self.assertRaises(ValueError):
            m.pack(bytes(127), bytes(48), 0)
        with self.assertRaises(ValueError):
            m.template(b"", 48)
        with self.assertRaises(ValueError):
            m.Party.sample([7]+[0]*6)
        with self.assertRaises(ValueError):
            m.Party.sample([2]+[0]*6).apply((42, 5, 0), b"")

    def test_armor_stats(self):
        rom = bytearray(0x3E0180+9)
        rom[-9:] = bytes([70, 0, 20, 0, 0, 0, 0, 33, 5])
        self.assertEqual(summary(rom, [96, 96, 255, 255], 12), bytes([99, 40, 22]))
        self.assertEqual(summary(rom, [96, 96], 0), bytes([99, 40, 0]))
        with self.assertRaises(ValueError):
            summary(rom, [95], 12)


class Awards(unittest.TestCase):
    def test_inclusive_random_range(self):
        from tools.growth import roll
        data = bytearray(0x17E63C+1024)
        data[-1] = 255
        self.assertEqual(roll(data, 1023, 0, 255), (0, 255))
        self.assertEqual(roll(data, 1023, 1, 3), (0, 1))
        self.assertEqual(roll(data, 1, 9, 9), (1, 0))
        self.assertEqual(roll(data, 1, 9, 8), (1, 0))
        with self.assertRaises(ValueError):
            roll(data, 1024, 0, 255)

    def test_growth_curve_clamps(self):
        from tools.growth import chance
        image = bytes(0x3E31AA)+bytes(range(21))
        for score, target, expected in ((20, 3, 20), (5, 8, 7), (5, 5, 10), (3, 95, 0)):
            self.assertEqual(chance(image, score, target), expected)

    def test_growth_order_bounds(self):
        from tools.growth import thresholds
        with self.assertRaises(ValueError):
            thresholds(b"", bytes([48])+bytes(127), 2)
