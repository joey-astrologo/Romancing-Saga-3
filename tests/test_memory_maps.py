"""Synthetic memory-map, pointer-space and packing boundaries."""
import unittest

from tools.review import memory, snapshots
from tools import persistence


class Mapping(unittest.TestCase):
    def test_port_and_ram(self):
        p = dict(e=0,x=1,y=4,dbr=126,direct=0x2100)
        self.assertEqual(memory.location(memory.effective("dp",4,p)),("registers",0x2104))
        self.assertEqual(memory.location(memory.effective("absy",0x2100,p)),("WRAM",0x7E2104))
        self.assertEqual(memory.location(0x800005),("WRAM",0x7E0005))
        self.assertEqual(memory.location(0xB06001),("SRAM",0x306001))
        self.assertEqual(memory.location(0xC06001)[0],"unclassified")

    def test_context(self):
        p = dict(e=0,x=1,y=4,dbr=127,direct=0x600)
        self.assertEqual(memory.effective("ptry",0x75,p),0x675)
        self.assertEqual(memory.storage_width("sta","ptry",0),3)
        self.assertEqual(memory.storage_width("ldx","dp",32),2)
        self.assertEqual(memory.storage_width("lda","dp",32),1)
        self.assertEqual(memory.effective("longx",0xE0FFFF,p),0xE10000)
        with self.assertRaises(ValueError):
            memory.effective("dp",0xFF,dict(p,e=1))

    def test_field_placement(self):
        item = dict(value="1C",locations=["7E001C"],uses=["C00000"])
        row = dict(base="7E001C",count=1,stride=3,lifetime="field",notes="context",
                   fields={"Pointer":[0,3,"ptr24","Points to grid"]})
        self.assertIn("Pointer",memory.validate({"Test":row},{"Pointer":item},{})[0])
        for bad in (dict(row,stride=2),dict(row,count=0),dict(row,base="7E061C"),
                    dict(row,fields=dict(Pointer=[0,2,"ptr24","Mismatched field width"]))):
            with self.assertRaises(ValueError):
                memory.validate({"Test":bad},{"Pointer":item},{})

    def test_save_repetition(self):
        table = memory.save_map(persistence.RUNS)
        self.assertEqual(len(table["7EFA49"]),2)
        self.assertEqual(table["7EF372"][0][0],table["7EF373"][0][0])
        self.assertNotIn("7EF30D",table)
        with self.assertRaises(ValueError):
            memory.save_map(persistence.RUNS[:-1])


class Snapshot(unittest.TestCase):
    def test_lookbehind_and_inactive(self):
        rows = [bytearray(64) for _ in range(32)]
        rows[0] = snapshots.actor(0,0x3B,2)
        rows[1] = snapshots.actor(1,0x3B,254)
        result = snapshots.pack(rows,bytes([4,5]),6)
        self.assertEqual(result[5:7],bytes([4,5]))
        self.assertEqual(result[29:31],result[5:7])
        self.assertEqual(result[22:25],bytes([6,0x3B,0]))
        self.assertEqual(result[48:50],bytes([0,0xDE]))
        rows[0][31]=2
        with self.assertRaises(ValueError):
            snapshots.pack(rows,bytes(2),0)
