"""Fast synthetic checks, no ROM, Unity resources, emulator or saves."""
from struct import pack
import unittest
from unittest.mock import patch

from tools import persistence
from tools.cartridge import sha
from . import floors, managed, media, space, stress
from .compare import grants, signature, label, deltas


class ResearchTests(unittest.TestCase):
    def test_directory(self):
        header = pack("<4sIII4sI", b"THDR",8,1,16,b"TFIL",16)
        index = header + pack("<III",2,1,5) + bytes(8)
        self.assertEqual(floors.directory(index,32), {2:(16,5)})
        for bad in [index[:-1], index[:28]+bytes(4)+index[32:], bytes(len(index))]:
            with self.assertRaises(ValueError):
                floors.directory(bad,32)

    def test_registry(self):
        row = pack("<5h",7,1,2,3,4) + b"map\0room\0"
        buf = pack("<4sII", b"FLOR",4+len(row),1)+row
        self.assertEqual(floors.registry(buf)["map"]["id"],7)
        with self.assertRaises(ValueError):
            floors.registry(buf[:-1])

    def test_template_and_exit(self):
        words = [0,0,0,0x8200,29,5,6,0,0,0,0,0,42,90, 4,99,255, 16,3, 16,0,255, 20,1,2,3]
        a = floors.field(words)
        self.assertEqual([v["event"] for v in a["actors"]],[90,99])
        self.assertEqual(a["exit_jump"],4099)
        self.assertEqual(signature(a,True), (((5,6,42),(5,6,42)),((16,0),),((2,3),),()))
        for broken in [words[:-1], words[:8], [0,0,0,0x4000,500]]:
            with self.assertRaises(ValueError):
                floors.field(broken)

    def test_constants(self):
        ops = list(enumerate([("int",1),("newarr","t"),("dup",""),("int",0),("int",7),
                              ("newobj","t..ctor"),("stelem.ref",""),("stsfld","items")]))
        a = [(i,k,v) for i,(k,v) in ops]
        self.assertEqual(managed.literals(a,{"t"}),{"t":[[7]]})
        for change in [(4,"call","x"),(3,"int",1),(0,"int",2),(6,"dup",""),(2,"int",1)]:
            b = a.copy()
            b[change[0]] = change
            with self.assertRaises(ValueError):
                managed.literals(b,{"t"})

    def test_sparse(self):
        rows = [(1,"ldfld","sp_battle_data._script_id"),(2,"int",99),(3,"bne.un","9"),
                (4,"int",8),(5,"stfld","sp_battle_data._main_monster_id_0"),
                (6,"int",7),(7,"stfld","sp_battle_data._main_monster_id_4")]
        self.assertEqual(managed.orders(rows)[99]["enemies"],{0:8,4:7})
        rows[5] = (6,"call","get")
        with self.assertRaises(ValueError):
            managed.orders(rows)

    def test_links(self):
        self.assertEqual([label(list(range(i))) for i in range(3)],["unmatched","unique","ambiguous"])
        self.assertEqual(deltas({"a":1},{"a":3}),{"a":[1,3]})
        with self.assertRaises(ValueError):
            deltas({},{"a":3})

    def test_grants(self):
        ops = [(0x41,[0,0x12a],0), (0x42,[0],0), (0x40,[0,8],0), (0x42,[1],0)]
        self.assertEqual(list(grants([dict(id="abc",ops=ops)])), [(42,"abc")])

    def test_slot(self):
        slot = bytearray(2730)
        slot[0x110] = 1
        raw = bytes(2)+media.seal(slot,0)+bytes(5460)
        self.assertEqual(media.inspect(raw,0)["count"],1)
        with self.assertRaises(ValueError):
            media.interrupted(raw,0,0,raw[2:2732])
        bad = bytearray(raw)
        bad[2731] ^= 1
        for blob,index in [(raw,3), (raw,-1), (persistence.BLANK,0), (raw[:-1],0), (bad,0)]:
            with self.assertRaises(ValueError):
                media.inspect(blob,index)
        slot[0x110] = 7
        with self.assertRaises(ValueError):
            media.inspect(bytes(2)+media.seal(slot,0)+bytes(5460),0)

    def test_spans(self):
        data = bytes(128*65536)
        with self.assertRaises(ValueError):
            space.owners(data,data[:4194304],[[0,8,"stock","shared",0,sha(bytes(8))]])
        with patch("english.layout.validate"):
            ledger = [[0x400000,0x800000,"mirror","shared"]]
            for a,b in [(0x430000,0x430100),(0x407fff,0x408002),(0x700000,0x700002)]:
                with self.assertRaises(ValueError):
                    stress.scramble(data,data[:4194304],ledger,[(a,b)])
            with self.assertRaises(ValueError):
                stress.scramble(data,data[:4194304],[],[(0x400000,0x400100)])
            changed = stress.scramble(data,data[:4194304],ledger,[(0x401000,0x401002)])
            self.assertEqual(changed[0x400fff:0x401003],bytes([0,165,165,0]))

    def test_observation(self):
        trace = ("exec 0 FF00\nread 59 FFEA\ndma 70 E2 10 2 1 18 440000 04\n"
                 "end 8100 7 1 25F 128 70 0\nDONE 8100 room")
        seen,stats = space.inspect(trace,"room")
        self.assertEqual(seen["dma"],set(range(0x440000,0x440004)))
        self.assertEqual(stats["peak"],4)
        for wrong in [trace[:-5],trace.replace("25F","260"),trace.replace("FFEA","C0FFEA")]:
            with self.assertRaises(ValueError):
                space.inspect(wrong,"room")
