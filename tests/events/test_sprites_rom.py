import json
import unittest
from collections import Counter

from tools.cartridge import fixture
from tools.resources import actors, archive, pictures


class JapaneseSprites(unittest.TestCase):
    def test_populations(self):
        image = fixture()
        units = [*pictures.extract(image),*actors.extract(image)]
        packed = archive.produce(image,units,json.loads(archive.serialize(units)))
        sizes = Counter()
        for unit,b in packed:
            sizes[unit.family] += len(b)
        self.assertEqual(sizes["EffectPages"],94545)
        self.assertEqual(sizes["ActorGraphics"],14860*32)
        self.assertEqual(sum(sizes.values()),831643)
        self.assertFalse(any(u.start<=0x22FFFE<u.end for u in units))
        archive.layout(units)
