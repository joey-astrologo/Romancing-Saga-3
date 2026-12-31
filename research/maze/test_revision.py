"""Chapter 1 safeguards using synthetic tables only."""
from types import SimpleNamespace
import unittest
from unittest.mock import patch

from . import revision as rev,revision_checks as checks,starts


class Graphics(unittest.TestCase):
    image = bytes(0x26e400)+bytes([0x32]*4)

    def test_duplicate_required(self):
        for n in (155,156,157):
            self.assertEqual(rev.bounds(self.image,n,[0,1,2,2]),bytes([25,17,13,17,13,7,25,7]))
            with self.assertRaisesRegex(ValueError,"identical"):
                rev.bounds(self.image,n,[0,1,2,3])

    def test_budget(self):
        with self.assertRaisesRegex(ValueError,"exhausted"):
            rev.bounds(self.image,146,[0,1,2,2])
        with self.assertRaisesRegex(ValueError,"size"):
            rev.bounds(bytes(len(self.image)),149,[0,1,2])

    def test_screen_and_intersection(self):
        for bad,reason in [((-1,1),"Outside"),((7,1),"Outside"),((5,9),"Outside"),
                           ((4,3),"Overlapping")]:
            with patch.dict(rev.ORIGINS,{149:[(4,1),bad,(0,0)]}):
                with self.assertRaisesRegex(ValueError,reason):
                    rev.bounds(self.image,149,[0,1,2])

    def test_untouched_layout(self):
        rom = bytearray(0x3e7600)
        rom[0x26e400] = 0x11
        pos = 0x3e756b+13*4+3
        rom[pos:pos+6] = bytes([3,3,3,7,7,3])
        self.assertFalse(rev.bounds(rom,145,[0,0,0]))
        rom[pos+3] = 3
        with self.assertRaisesRegex(ValueError,"Overlapping"):
            rev.bounds(rom,145,[0,0,0])


class Patrols(unittest.TestCase):
    row = dict(floor=1,slot=1,script=768,group=145,sequence=165,
               spawn=(2,3),path=[(3,2),(4,2)])

    def test_offsets(self):
        last = dict(self.row,floor=5,slot=10)
        data = rev.directory([self.row,last])
        self.assertEqual(data[:4],bytes([0,0,160,0]))
        self.assertEqual(data[148:150],bytes([167,0]))
        self.assertEqual(data[160:167],bytes([145,165,4,3,2,4,2]))

    def test_rejected_records(self):
        for bad in (dict(floor=0),dict(slot=0),dict(slot=17),dict(group=144),
                    dict(path=[(1,1)]*2),dict(path=[(1,1),(2,1),(1,1)])):
            with self.assertRaises(ValueError):
                rev.directory([dict(self.row,**bad)])
        with self.assertRaises(ValueError):
            rev.directory([self.row,self.row])

    def test_aligned_trace(self):
        steps = [(2,3),(2,3),(2,2),(3,2),(4,2),(3,2),(4,2)]
        self.assertEqual(checks.observed_path(self.row,steps),5)
        for bad in (steps[:-1],steps[:2]+steps[3:],steps+[(4,3)]):
            with self.assertRaises(ValueError):
                checks.observed_path(self.row,bad)

    def test_starter(self):
        vm = SimpleNamespace(labels={"sphinx":5,"wish":9})
        old = starts.cases(vm)
        self.assertFalse(old["map"].actor)
        vm.fixed_patrols = True
        new = starts.cases(vm)
        self.assertEqual(new["map"].actor,old["sphinx"].actor)
        self.assertEqual([k for k in old if old[k]!=new[k]],["map"])
