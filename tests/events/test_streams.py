import unittest

from tools.cartridge import fixture
from tools.resources import archive, streams


class JapaneseStreams(unittest.TestCase):
    def test_all_streams(self):
        image = fixture()
        units = list(streams.extract(image))
        import json
        rebuilt = archive.produce(image,units,json.loads(archive.serialize(units)))
        self.assertEqual((len(rebuilt),sum(len(data) for _,data in rebuilt)), (96,190374))
        self.assertEqual(sum(u.fields.get("last_distance") is not None for u in units),11)
        self.assertEqual(sum("planes" in u.fields for u in units),54)
