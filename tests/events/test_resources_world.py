"""Private directory and physical span checks for 5F."""
import unittest
from tools.cartridge import fixture
from tools.resources import archive,blocks,layouts,maps,tasks,world


class FieldData(unittest.TestCase):
    def test_coverage(self):
        image = fixture()
        ds = list(maps.extract(image))
        units = [*ds,*layouts.extract(image,ds),*blocks.extract(image),*world.extract(image),*tasks.extract(image)]
        archive.layout(units)
        self.assertEqual(sum(len(r.fields["exits"]) for r in ds),1443)
        self.assertEqual(sum(len(r.fields["ids"]) for r in ds),896)
        self.assertEqual(sum(len(r.fields["stamps"]) for r in units if r.family=="BlockSets"),5841)
        self.assertEqual(sum(len(r.fields["commands"]) for r in units if r.family=="ActorTasks"),3783)
        self.assertEqual(sum(r.end-r.start for r in units),693418)
        for r in units:
            self.assertEqual(r.pack(r.fields),image[r.start:r.end],r.key)
