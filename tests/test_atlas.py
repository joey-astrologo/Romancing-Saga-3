import unittest

from tools import atlas_tables as atlas


class AtlasTests(unittest.TestCase):
    def test_selection(self):
        row = bytes([10, 20, 10, 11, 12, 20, 22, 7])
        held = bytes([254]*6+[22, 9])
        end = bytes([255])
        rows = atlas.regions(row+held+end)
        self.assertEqual(rows, [dict(x=10, y=20, bounds=[10, 11, 12, 20], parameter=7),
                                dict(placeholder=True, parameter=9)])
        for bad in (row, row+row, row+end+end, row+end+held, held[:4]+row[4:]+end,
                    bytes([9])+row[1:]+end, row[:6]+bytes([23, 7])+end, end+row[1:]+end):
            with self.subTest(data=bad), self.assertRaises(ValueError):
                atlas.regions(bad)

    def test_sky_limits(self):
        self.assertEqual(atlas.inspect("AtlasSky", b"", {}, bytes([49])+bytes(7))[0],
                         [3, 1]+[0]*14)
        for name, data in (("AtlasSky", bytes([0x50])), ("AtlasSky", bytes([17])*25),
                           ("AtlasWaveX", bytes([2])), ("AtlasWaveY", bytes([4]))):
            with self.subTest(name=name), self.assertRaises(ValueError):
                atlas.inspect(name, b"", {}, data)

    def test_fields(self):
        self.assertTrue(atlas.field("AtlasShort", 120, ".db", 1))
        self.assertTrue(atlas.field("AtlasExtended", 120, ".db", 6))
        self.assertTrue(atlas.field("AtlasExtended", 126, ".dw", 2))
        self.assertFalse(atlas.field("AtlasExtended", 120, ".db", 1))
        self.assertFalse(atlas.field("AtlasShort", 6, ".db", 2))
        self.assertFalse(atlas.field("AtlasStars", 1, ".db", 3))
