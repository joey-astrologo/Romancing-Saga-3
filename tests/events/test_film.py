import unittest
from tools.cartridge import fixture
from tools.resources import captions, cinema, staff, tracks


class Film(unittest.TestCase):
    def test_cinematic(self):
        image = fixture()
        nodes,dispatch = captions.code(image)
        self.assertEqual((len(nodes),len(dispatch)),(4023,217))
        for source in (captions.extract,cinema.extract,staff.views):
            for unit in source(image):
                self.assertEqual(unit.pack(unit.fields),image[unit.start:unit.end])
        self.assertNotIn(0x901B,nodes)
        self.assertEqual(len([u for u in cinema.extract(image) if u.family=="MovieFrames"]),125)

    def test_choreography(self):
        image = fixture()
        groups,nodes = tracks.discover(image,tracks.descriptors(image))
        self.assertEqual((len(groups),len(nodes)),(763,30273))
        total = 0
        for unit in tracks.extract(image):
            self.assertEqual(unit.pack(unit.fields),image[unit.start:unit.end])
            total += len(unit.fields.get("instructions",[]))
        self.assertEqual(total,30374)
        bad = bytearray(image)
        bad[0x26CA5D:0x26CA5F] = bytes(2)
        with self.assertRaises(ValueError):
            list(tracks.extract(bad))
