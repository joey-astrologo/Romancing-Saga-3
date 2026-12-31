"""Synthetic checks for the opt-in third relay. No cartridge or private data."""
from types import SimpleNamespace
import unittest

from . import encounters, episode, interlude, revision, second, staging, starts, third


class Third(unittest.TestCase):
    def test_roster(self):
        events = set(encounters.THIRD)
        self.assertEqual(len(events),21)
        self.assertFalse(events.intersection(encounters.SCRIPTS+encounters.SECOND))
        self.assertEqual({n-6400 for n in events}-{179,249},set(third.POSITIONS)-set(second.POSITIONS))
        self.assertEqual(third.POSITIONS[192],((2,9),(1,1),(5,1)))

    def test_layout(self):
        raw = bytearray(0x26e500)
        raw[0x26e409] = 0x42
        raw[0x26e40b] = 0x23
        self.assertEqual(third.Chapter.placement(raw,192,[11,9,9]),bytes([25,15,17,9,17,17]))
        for i in (27,25,20):
            raw[0x26e400+i] = 0x33
        self.assertEqual(third.Chapter.placement(raw,248,[27,25,20]),bytes([17,17,9,7,25,7]))
        for group,roster in [(248,[25,27,20]),(192,[9,11,9]),(188,[27,25,20])]:
            with self.assertRaises(ValueError):
                third.Chapter.placement(raw,group,roster)

    def test_final_slot(self):
        row = dict(floor=15,slot=10,group=249,sequence=6,path=[(3,1),(4,1)])
        data = revision.directory([row])
        self.assertEqual(data[468:470],bytes((224,1)))
        self.assertEqual(data[480:],bytes((249,6,4,3,1,4,1)))
        for edit in [dict(floor=16),dict(slot=15),dict(group=250),dict(group=186),
                     dict(group=219),dict(group=179),dict(floor=8)]:
            with self.assertRaises(ValueError):
                revision.directory([dict(row,**edit)])

    def test_gate_and_owners(self):
        vm = third.Script()
        interlude.script(vm)
        self.assertIn(bytes.fromhex("4efdb0f4f050"),vm.blocks["cleared"])
        self.assertEqual(vm.blocks["landed"],episode.assign(32,0xf4fd)+episode.END)
        self.assertEqual(vm.blocks["direct11"],bytes((16,5))+episode.END)
        self.assertEqual(len(set(vm.labels[k] for k in interlude.OWNERS)),5)

    def test_choreography(self):
        for mask in (28,120):
            for appear in (False,True):
                code = staging.flash(mask,appear)
                for i in range(9):
                    self.assertEqual(code[:4],bytes((78,244,appear^(i&1),mask)))
                    code = code[4:]
                    if i<4:
                        self.assertEqual(code[:2],bytes((43,9 if i<2 else 4)))
                        code = code[2:]
                self.assertFalse(code)

    def test_shortcuts(self):
        vm = SimpleNamespace(labels=dict(sphinx=1,wish=2,family=3,child=4),
                             fixed_patrols=True,second=True)
        old = starts.cases(vm)
        vm.third = True
        cases = starts.cases(vm)
        self.assertEqual(list(cases)[:27],list(old))
        self.assertFalse(cases["floor5-arts"].training)
        self.assertTrue(old["floor5-arts"].training)
        self.assertEqual(list(cases)[27],"boy-open")
        self.assertEqual(list(cases)[31],"floor11")
        self.assertTrue(all(cases[k].sword_arts for k in list(cases)[26:40]))
        self.assertEqual(cases["point3"].third,248)
        self.assertEqual(cases["boy-retry"].pending,32)
        self.assertEqual(len(cases),41)
