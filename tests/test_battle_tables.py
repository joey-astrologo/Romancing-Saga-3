import struct
import unittest

from tools import battle_tables as tables


class BattleDisplayTests(unittest.TestCase):
    def test_shift_entries(self):
        shifts = [992, 65535, 896, 65535, 800, 65535, 704]
        self.assertEqual(tables.shifts(shifts, 992), shifts[::2])
        for i in range(7):
            bad = shifts.copy()
            bad[i] -= 1
            with self.assertRaises(ValueError):
                tables.shifts(bad, 992)

    def test_two_destinations(self):
        pairs = [(0, 255), (255, 0), (2, 6), (6, 2), (4, 4), (2, 255)]
        data = bytes(v for p in pairs+pairs[:2] for v in p)
        self.assertEqual(tables.phases(data)[:6], pairs)
        for bad in (data[2:], bytes([1, 7])+data[2:], bytes([2, 4])+data[2:],
                    bytes([255, 255])+data[2:], bytes([4, 4])*8):
            with self.assertRaises(ValueError):
                tables.phases(bad)

    def test_parallel_strips(self):
        values = [16]*4+[0, 8, 16, 24]+[64, 80, 96, 112]
        def parse(words):
            return tables.strips(struct.pack("<12H", *words), 64, 0, 16)
        self.assertEqual(parse(values)[2], dict(source=96, vram=16, size=16))
        for i in range(12):
            changed = values.copy()
            changed[i] += 1
            with self.assertRaises(ValueError):
                parse(changed)
