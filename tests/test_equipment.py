from functools import partial
import unittest

from tools.resources import gear, skills
from tools.resources.gear_checks import defenses
from tools.resources.packing import Reader
from tools.resources.records import decode, encode


class Equipment(unittest.TestCase):
    def verify(self,schema,data):
        row = decode(schema,Reader(data))
        self.assertEqual(encode(schema,row),data)
        with self.assertRaises(ValueError):
            decode(schema,Reader(data[:-1]))
        return row

    def test_defense(self):
        row = self.verify(gear.armor,bytes.fromhex("80 95 0f 53 01 82 19 83 45"))
        self.assertEqual(defenses(row["physical"]),bytes([255,128,128,255]))
        self.assertEqual(defenses(row["magic"]),bytes([15,22,15,22]))
        self.assertEqual((row["weight"],row["locked"],row["strength"],row["charm"]),(5,1,1,1))
        with self.assertRaises(ValueError):
            encode(gear.armor,dict(row,weight=64))

    def test_equipment(self):
        self.verify(gear.weapon,bytes([42,45,4,255]))
        self.verify(gear.guard,bytes([96,61,129,16]))
        self.verify(gear.property_flags,bytes([1,0,7,63]))
        self.verify(gear.field_item,bytes([193,128]))
        self.verify(gear.unlock,bytes([1,50])+bytes(8))
        for schema,bad in ((gear.property_flags,b"\x01\x00\x08\x00"),(gear.unlock,bytes([0,101])+bytes(8))):
            with self.assertRaises(ValueError):
                decode(schema,Reader(bad))

    def test_shop(self):
        self.verify(gear.spell,b"\xff"*3)
        self.verify(gear.spell,bytes([173,0,2]))
        self.verify(gear.stock,bytes([3,1])+b"\xff"*8)
        for schema,bad in ((gear.spell,bytes([255,1,0])),(gear.stock,b"\xff"+bytes(9))):
            with self.assertRaises(ValueError):
                decode(schema,Reader(bad))

    def test_actions(self):
        self.verify(skills.combination,bytes(12))
        self.verify(skills.choices,bytes([1,0,255]))
        self.verify(skills.category,bytes([15,1,22]))
        self.verify(skills.level,bytes(16))
        self.verify(skills.gates,bytes([9,2,9,3,255]))
        for schema,bad in ((skills.choices,bytes([1,255,8])),(skills.combination,bytes([3])+bytes(11)),
                           (skills.gates,bytes([3,96,255]))):
            with self.assertRaises(ValueError):
                decode(schema,Reader(bad))

    def test_learning(self):
        schema = partial(skills.keyed,upgrades=True)
        row = self.verify(schema,bytes([1,2,8,10,9,7,255]))
        row["sources"][0]["count"] = 1
        with self.assertRaises(ValueError):
            encode(schema,row)
        for seq in ([0,0,255],[1,1,96,1,255],[1,1,2,3,1,1,4,5,255]):
            with self.assertRaises(ValueError):
                decode(schema,Reader(bytes(seq)))
