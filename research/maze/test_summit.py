"""Offline checks on synthetic event bytes and launcher descriptors."""
from struct import pack
from types import SimpleNamespace
import unittest
from . import eclipse, episode, fourth, library, starts, summit, summit_guide, summit_trace


class Finale(unittest.TestCase):
    def test_existing_numbers(self):
        previous = fourth.Script()
        current = summit.Script()
        for vm in (previous,current):
            for label in ("sphinx","wish","family","child","woods","summit"):
                vm.ref(label)
            vm.names = ["00"*8]*8
        old,new = starts.cases(previous),starts.cases(current)
        self.assertEqual(list(old),list(new)[:51])
        self.assertEqual(list(summit_guide.HELP),list(new))
        self.assertTrue(all(s.finale==-1 for s in old.values()))
        self.assertEqual(new["yama"].actor,(1,32,33,3328+current.labels["summit"],74))
        self.assertEqual(new["master-claim"].finale,summit.PENDING)
        self.assertEqual(new["summit-cleared"].finale,summit.DONE)
        self.assertFalse(new["summit-cleared"].actor)
        self.assertFalse(new["yama-loss"].strong)
        self.assertEqual(new["yama-sarah"].role,"sarah")

    def test_four_memories(self):
        self.assertEqual(len(set(summit.MEMORIES)),4)
        self.assertEqual(len({a for a,_ in summit.MEMORIES}|{summit.STATE}),5)
        flags = summit.PENDING|summit.DONE
        self.assertEqual(flags,48)
        for old in range(256):
            code = episode.assign(summit.DONE,summit.STATE,summit.PENDING)
            self.assertEqual((old&code[4])|code[5],(old&~flags)|summit.DONE)

    def test_mixed_companions(self):
        first = b"\x4b\x02\x28\x88\x2c\x2a"
        second = b"\x4b\x00\x4d\x28\x89\x2c\x2a\x4f\x1d"
        take = pack("<BBBH",78,255,1,4)
        vm = SimpleNamespace(labels={"master":9},blocks={"reactions":b"\x4e\xf0"+pack("<8H",*range(10,18))},
             library=SimpleNamespace(entries={10:take+library.tail(5),4:first+library.tail(5),5:second+b"\x4e\x09"}))
        self.assertEqual(list(summit_trace.windows(vm,0,[])),[second])
        self.assertEqual(list(summit_trace.windows(vm,0,[1])),[first,second])
        vm.library.entries[5] = library.tail(5)
        with self.assertRaises(ValueError):
            list(summit_trace.windows(vm,0,[]))

    def test_separate_directions(self):
        self.assertEqual(set(eclipse.FLAGS.values()),{0,1,3,4})
        self.assertEqual(len(set(eclipse.LEADS)),8)
        self.assertEqual({d for d,_ in eclipse.STEPS.values()},set(range(4)))
        self.assertEqual({d^1 for d in eclipse.RETURN.values()},set(range(4)))
