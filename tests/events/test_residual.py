import unittest
from pathlib import Path

from tools.cartridge import fixture,ledger
from tools.resources import archive, conditional, replicas, residual_battle, residual_field, residual_scenes


class Residual(unittest.TestCase):
    def test_population(self):
        image = fixture()
        units = [u for mod in (conditional,residual_battle,residual_field,residual_scenes) for u in mod.extract(image)]
        self.assertEqual(len(units),6304)
        self.assertEqual(sum(u.end-u.start for u in units),56106)
        owners = archive.owners(ledger(Path("analysis/ownership.json")))
        self.assertTrue(archive.layout(units).items()<=owners.items())
        for u in units:
            self.assertEqual(u.pack(u.fields),image[u.start:u.end])

    def test_duplicate_sources(self):
        image = fixture()
        spans = ledger(Path("analysis/ownership.json"))
        self.assertEqual(len(replicas.copy_products(image,spans)),33)
        bad = bytearray(image)
        bad[0x21B000] ^= 1
        with self.assertRaises(ValueError):
            replicas.copy_products(image,spans,bad)

    def test_overlap(self):
        u, = conditional.extract(fixture())
        fields = dict(u.fields)
        fields["operations"] = fields["operations"][:-1]
        with self.assertRaises(ValueError):
            u.pack(fields)
