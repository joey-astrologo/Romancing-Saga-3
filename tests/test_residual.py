"""Invented examples for residual packet, driver-independent and display formats."""
from functools import partial
import unittest

from tools.resources import conditional, residual_battle as battle, residual_field as field
from tools.resources import residual_scenes as scenes
from tools.resources.records import decode,encode
from tools.resources.packing import Reader,read_lz


class Records(unittest.TestCase):
    def cycle(self,schema,block):
        s = Reader(block)
        result = decode(schema,s)
        self.assertEqual(s.p,len(block))
        self.assertEqual(encode(schema,result),block)
        with self.assertRaises(ValueError):
            decode(schema,Reader(block[:-1]))
        return result

    def test_stateful(self):
        raw = bytes.fromhex("05 00 00 00 00 03 00")
        data,plan = read_lz(Reader(raw),6,b"abcdef")
        self.assertEqual(data,b"abcabc")
        fields = conditional.describe(data,plan)
        self.assertEqual(conditional.compile_stream(fields,6),(raw,[-1,-2,-3,-1,-2,-3]))
        for capacity in (0,5):
            with self.assertRaises(ValueError):
                conditional.compile_stream(fields,capacity)
        for rule in (dict(copy=0,length=3),dict(copy=1,length=4),dict(inherit=19)):
            with self.assertRaises(ValueError):
                conditional.compile_stream(dict(operations=[rule],unused=0),32)

    def test_animations(self):
        self.cycle(battle.threshold,bytes([4,2,20,1,255,4,255]))
        for bad in ([1,1,4,3,255],[1,2,9,5,5,1,255],[8,0,255]):
            with self.assertRaises(ValueError):
                decode(battle.threshold,Reader(bytes(bad)))

    def test_label(self):
        self.cycle(battle.menu_packet,bytes([5,4,1,0,2,255]))
        self.cycle(partial(field.tile_row,n=2),bytes.fromhex("fe ff 00 20"))
        with self.assertRaises(ValueError):
            decode(battle.menu_packet,Reader(bytes([1,1,0,255])))

    def test_line_shapes(self):
        for repeat in (True,False):
            f = partial(battle.curve,repeat_axis=repeat)
            self.cycle(f,bytes([2,3,0,128]+([17] if repeat else [])))
            with self.assertRaises(ValueError):
                decode(f,Reader(bytes([10,40])+bytes(40)))

    def test_effect_grid(self):
        for repeated in (True,False):
            prefix = [1,2] if repeated else []
            cells = self.cycle(partial(battle.grid,repeated=repeated),bytes(prefix+[1,2,128,64]))
            self.assertEqual(cells["lines"][0]["cells"][0]["flip_y"],1)
            with self.assertRaises(ValueError):
                decode(partial(battle.grid,repeated=repeated),Reader(bytes(prefix+[0,1])))

    def test_terrain(self):
        data = self.cycle(field.terrain,bytes([65,0,142,1]))
        self.assertEqual((data["east"],data["forced"],data["pace"],data["direction"]),(1,1,3,1))
        self.assertEqual(field.reverse(dict(width=8,order="reverse"))[3],192)

    def test_army_panel(self):
        self.cycle(scenes.panel,bytes([1,5,255]))
        with self.assertRaises(ValueError):
            decode(scenes.panel,Reader(bytes([10,255])))
        seq = self.cycle(scenes.motion,bytes([0,255,6,0,254,1,4,128,255]))
        self.assertEqual(seq["steps"][0]["wait"],6)
        self.assertEqual(seq["steps"][1]["toggle_y"],1)

    def test_portrait_and_pointer(self):
        self.cycle(scenes.portrait,bytes([7,64,0,32])*8)
        self.cycle(scenes.pointer_effect,bytes([5,8,7,6,128,0]))
        self.cycle(partial(scenes.hdma,fields="main sub"),bytes([30,1,2,0]))

    def test_legend(self):
        self.cycle(partial(scenes.layout,wide=True),bytes([2,1,8,15,255,255]))
        self.cycle(partial(scenes.layout,wide=False),bytes([2,1,8,255]))
        with self.assertRaises(ValueError):
            decode(partial(scenes.layout,wide=True),Reader(bytes([99,0])))

    def test_bands(self):
        raw = b"".join(i.to_bytes(2,"little") for i in [1]*5+[1,2,3,4,5]+[0]*20+[32768])
        band = self.cycle(scenes.bands,raw)
        band["starts"][0]["offset"] = 3
        with self.assertRaises(ValueError):
            encode(scenes.bands,band)
