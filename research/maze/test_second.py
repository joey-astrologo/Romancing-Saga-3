"""Synthetic regression cases for the second private relay."""
import unittest
from unittest.mock import patch
from types import SimpleNamespace

from . import encounters,episode,library,revision,second,starts


class Second(unittest.TestCase):
    def test_union(self):
        groups = (*encounters.SCRIPTS,*encounters.SECOND)
        self.assertEqual(len(set(groups)),39)
        self.assertEqual(set(encounters.SECOND),set(range(6563,6576))|{6578}|set(range(6583,6588)))
        self.assertEqual(set(second.POSITIONS)-set(revision.ORIGINS),
                         {s-6400 for s in encounters.SECOND if s!=6578})

    def test_shared_back_row(self):
        image = bytearray(0x26e500)
        image[0x26e424:0x26e427] = bytes([0x32,0x23,0x22])
        self.assertEqual(second.Chapter.placement(image,165,[36,38,37,37]),
                         bytes([25,19,11,19,11,11,23,11]))
        for roster in [[36,38,37,38],[36,38,37],[38,36,37,37]]:
            with self.assertRaisesRegex(ValueError,"sharing"):
                second.Chapter.placement(image,165,roster)

    def test_last_slot(self):
        row = dict(floor=10,slot=14,group=187,sequence=6,path=[(3,1),(4,1)])
        data = revision.directory([row])
        self.assertEqual(data[316:320],bytes([64,1,0,0]))
        self.assertEqual(data[320:],bytes([187,6,4,3,1,4,1]))
        for edit in [dict(floor=11),dict(slot=15),dict(group=188),dict(path=[(3,1)]*2)]:
            with self.assertRaises(ValueError):
                revision.directory([dict(row,**edit)])

    def test_independent_starts(self):
        vm = SimpleNamespace(labels=dict(sphinx=1,wish=2,family=3),fixed_patrols=True)
        before = starts.cases(vm)
        vm.second = True
        after = starts.cases(vm)
        self.assertEqual(len(after),27)
        self.assertEqual(list(after.items())[:15],list(before.items()))
        self.assertTrue(all(a.number<=906 for a in after.values()))
        self.assertEqual((after["seal-low"].gate,after["seal-open"].gate),(4,5))
        self.assertEqual((after["ring-storage"].vault,after["ring-pending"].vault),(0,9))
        self.assertEqual(list(after)[26],"floor5-arts")
        self.assertEqual([k for k,v in after.items() if v.sword_arts],["floor5-arts"])
        self.assertEqual(after["floor5-arts"].actor,after["khalid-member"].actor)

    def script(self):
        story = second.Chapter({})
        story.vm = second.Script()
        story.vm.add("resume",episode.END)
        story.vm.add("checkpoint",bytes([16,3]))
        with patch.object(second,"say",return_value=b"s"), \
                patch.object(second.dialogue,"speech",return_value=b"t"), \
                patch.object(second.dialogue,"line",return_value=b"l"):
            story.relays()
        return story.vm

    def test_transfer_limit(self):
        vm = self.script()
        self.assertTrue(vm.blocks["checkpoint"].startswith(bytes([16,3])))
        self.assertEqual(vm.blocks["resume2"],bytes([16,4]))
        self.assertEqual(vm.blocks["stepback"],bytes([16,3]))
        self.assertTrue(vm.blocks["cleared"].startswith(
            episode.assign(128)+bytes.fromhex("4efdb0f4f050")))

    def test_masked_claim(self):
        grant = episode.assign(second.DONE,second.FAMILY,second.CLAIM)
        for other in range(32):
            self.assertEqual(((other|96)&grant[-2])|grant[-1],other|160)

    def test_pages(self):
        self.assertTrue(issubclass(second.Script,library.Paged))
        self.assertEqual(library.tail(256),bytes([78,251,0,1]))
        self.assertEqual(second.DOORS,(1,2,3,4,6,7,8,9))
