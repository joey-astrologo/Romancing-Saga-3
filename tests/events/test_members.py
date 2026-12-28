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

    def test_formation_cross_references(self):
        from tools.resources import party
        rom = fixture()
        partners,actions = set(),set()
        for source in (party.extract,party.views):
            for r in source(rom):
                self.assertEqual(r.pack(r.fields),rom[r.start:r.end])
                if r.family=="SchoolPairs":
                    partners.update(v["action"] for v in r.fields["options"] if v["action"]!=255)
                elif r.family=="CombinedSchools":
                    self.assertEqual(r.fields["action"],r.slot)
                    actions.add(r.slot)
        self.assertEqual(partners,actions)
