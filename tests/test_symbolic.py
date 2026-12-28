import unittest

from tools.events import symbolic as vm
from tools.resources import story
from tools.resources.packing import Reader
from tools.resources.records import decode,encode


class Symbols(unittest.TestCase):
    def test_masks(self):
        for c,values in ((51,[11,0x3D]),(52,[23,130]),(53,[15,4]),(60,[2,3,0x81]),
                         (48,[0,0x4D4D,0x2E2E]),(72,[2,6,4,0]),(-1,[3071])):
            self.assertEqual(vm.arguments(c,vm.operands(c,values)),values)
        for c,values in ((51,[1,0x32]),(52,[0,16]),(72,[255,1,2]),(-1,[3072])):
            with self.assertRaises(ValueError):
                vm.operands(c,values)
        with self.assertRaises(ValueError):
            vm.resolve("Event_c00")

    def test_boundaries(self):
        view = dict(start="FA:0800",length=3,context={},script=[
            dict(at="FA:0800",op="Call",event="Event_1EF"),dict(at="FA:0802",text=vm.JP[80])])
        self.assertEqual(vm.pack(view,0x3A0800,({"Call":-2},{}),{}),bytes([1,239,80]))
        view["script"][1]["at"] = "FA:0801"
        with self.assertRaises(ValueError):
            vm.pack(view,0x3A0800,({"Call":-2},{}),{})
        with self.assertRaises(ValueError):
            vm.invert(["A","A"],[0,1])

    def test_queue_order(self):
        resources = {"Maps/1234":{"map":{"chests":[{"interaction":0x3401}],
                     "actions":[dict(command=1,argument=0x34)],"trigger_word":0x3300}},
                     "ActorTasks/0100":{"commands":[dict(offset=5,action=0x3417),dict(offset=8,interaction=0x3401)]}}
        self.assertEqual([n for n,_ in vm.map_links(resources)],[0x134,0x134,0x33,0x134])

    def test_fields(self):
        for schema,raw in [(story.window,bytes(16)),(story.flag,b"\x41"),(story.journal,b"\xff"*3),
                           (story.timed,bytes([251,1,2,3,252,253,0,254,9,255])),(story.bag,bytes([4,99]))]:
            self.assertEqual(encode(schema,decode(schema,Reader(raw))),raw)
            with self.assertRaises(ValueError):
                decode(schema,Reader(raw[:-1]))
        for schema,bad in [(story.journal,bytes([1,33,1])),(story.bag,bytes([0,100])),(story.timed_index,bytes(128))]:
            with self.assertRaises(ValueError):
                decode(schema,Reader(bad))
        fields = decode(story.timed_index,Reader(b"\x00\xee"*64))
        with self.assertRaises(ValueError):
            story.pack_index(fields,[0xEE01]*64)
