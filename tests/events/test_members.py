import unittest

from tools import members as m
from tools.cartridge import fixture


class Templates(unittest.TestCase):
    def test_all_records(self):
        rom = fixture()
        rows = [m.template(rom, number) for number in range(48)]
        self.assertEqual(rows[33:41], [rows[33]]*8)
        for number, row in enumerate(rows):
            for progress in (0, 7, 8, 15, 16, 255):
                a = m.initialize(bytes(128), number, row, progress)
                self.assertEqual(a[71:79], row[31:39])
                self.assertEqual(a[0], number)
                self.assertEqual(a[20:22], a[22:24])
                b = m.restore(m.pack(a, bytes(48), progress), row, progress)
                self.assertEqual(a[37:49], b[37:49])
                self.assertEqual(a[55:79], b[55:79])
