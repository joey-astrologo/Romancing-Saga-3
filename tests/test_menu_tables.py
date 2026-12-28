import unittest

from tools import menu_tables as tables


class MenuTableTests(unittest.TestCase):
    def test_page(self):
        header = bytes([30, 30, 2, 1])
        tile = bytes([1, 2, 3, 255, 255, 1])
        end = bytes([255])
        rows = tables.page(header+tile+end, [0, 2])
        self.assertEqual(rows, [dict(column=30, row=30, width=2, string=1),
                                dict(column=1, row=2, width=3, tile=511)])
        for data in (end, header, header+end+end, tile[:-1], header[:3],
                     bytes([31, 30, 2, 1])+end, bytes([0, 31, 2, 1])+end,
                     bytes([0, 0, 0, 1])+end, bytes([0, 0, 3, 1])+end,
                     bytes([0, 0, 1, 2])+end):
            with self.subTest(data=data), self.assertRaises(ValueError):
                tables.page(data, [0, 2])

    def test_paths(self):
        row = bytes([240, 0, 10, 132, 241, 242])
        data = row*6 + bytes([240])
        self.assertEqual(tables.paths(data), [[[(0, 10, 132)], [], []]]*6)
        for bad in (data[:-1], data[6:], data[:2], row+data, data[1:],
                    bytes([240, 4])+data[2:], bytes([240, 0, 11])+data[3:],
                    bytes([240, 0, 0, 2])+data[4:]):
            with self.subTest(bad=bad), self.assertRaises(ValueError):
                tables.paths(bad)

    def test_graphic_records(self):
        self.assertEqual(tables.inspect("MenuIcons", b"", {}, bytes([2, 6])), [[2, 6]])
        for name, values in (("MenuIcons", [3, 6]), ("MenuIcons", [2, 7]),
                             ("MenuPoseMap", [19]), ("MenuPoseMap", [28]),
                             ("BracketGrid", [7]), ("BracketGrid", [17]),
                             ("MirrorPoses", list(range(48))),
                             ("BracketCells", [0]*14)):
            with self.subTest(name=name), self.assertRaises(ValueError):
                tables.inspect(name, b"", {}, bytes(values))
        self.assertTrue(tables.field("MirrorPoses", 12, ".db", 12))
        self.assertFalse(tables.field("MirrorPoses", 2, ".db", 12))
        self.assertFalse(tables.field("CommandPage", 0, ".db", 2))
