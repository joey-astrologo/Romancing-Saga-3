import unittest

from tools.resources import actions, enemies, encounters
from tools.resources.combat_checks import scaled_hp
from tools.resources.packing import Reader
from tools.resources.records import decode,encode


class EnemyData(unittest.TestCase):
    def verify(self, schema, data):
        s = Reader(data)
        fields = decode(schema,s)
        self.assertEqual(s.p,s.end)
        self.assertEqual(encode(schema,fields),data)
        with self.assertRaises(ValueError):
            decode(schema,Reader(data[:-1]))
        return fields

    def test_template_and_scale(self):
        record = self.verify(enemies.profile,b"\x02\x04\x01\xe6\x20\x00"+bytes(19))
        self.assertEqual((record["pattern"],record["rank"]),(6,7))
        self.assertEqual(scaled_hp(record["hp"],16,2),68)
        self.assertEqual(scaled_hp(50000,8,2),65535)
        self.assertEqual(scaled_hp(31,255,1),31)
        with self.assertRaises(ValueError):
            encode(enemies.profile,dict(record,status=4))

    def test_modes(self):
        for payload in ("00 ff 11 0000 ff 21 81","04 01 12 0200 ff 01c0","0d ff 01 0000 00 02 0100 0000",
                        "11 00 12 0401 04 01 0200 07 00"):
            self.verify(encounters.record,bytes.fromhex(payload))
        for payload in ("04 02 11 0000 08 4001","11 01 11 0000 08 01 0100 00 08",
                        "11 ff 11 0000 08 06","04 08 11 0000 ff 0000"):
            with self.assertRaises(ValueError):
                decode(encounters.record,Reader(bytes.fromhex(payload)))

    def test_stage_gate(self):
        row = self.verify(enemies.transform,bytes.fromhex("01c0 ffff fe"))
        with self.assertRaises(ValueError):
            encode(enemies.transform,dict(row,effect=1))
        self.verify(enemies.row_pair,bytes.fromhex("08 bfe1 cfe1"))
        with self.assertRaises(ValueError):
            decode(enemies.row_pair,Reader(bytes.fromhex("09 bee1 cfe1")))

    def test_groups(self):
        self.verify(enemies.layout,bytes([4])+bytes(12))
        self.verify(enemies.navigation,bytes(15))
        self.verify(enemies.lead,bytes(range(16))*2)
        self.verify(enemies.companions,bytes(96))
        with self.assertRaises(ValueError):
            decode(enemies.companions,Reader(bytes(range(96))))

    def test_script(self):
        self.verify(enemies.choices,bytes(range(8)))
        self.verify(enemies.available_actions,bytes(32))
        script = self.verify(enemies.rule,bytes([129,135,42])+bytes(6))
        self.assertEqual(script["options"][0],dict(participants=7,flags=0,any_ready=1,combination=42))
        with self.assertRaises(ValueError):
            decode(enemies.rule,Reader(bytes([0,1,96])+bytes(6)))

    def test_action(self):
        self.verify(actions.extra,bytes(6))
        a = self.verify(actions.wide,bytes.fromhex("1112 2101 0204 0810 8490 2021 05a2 0100"))
        self.assertEqual((a["attempts"],a["scale"],a["cost"],a["jp"]),(2,1,2,1))
        self.assertTrue(a["class80"] and a["fallback"])
        for k,v in [("parameter",48),("environment_a",4),("environment_b",5),("reserved",1)]:
            with self.assertRaises(ValueError):
                encode(actions.wide,dict(a,**{k:v}))
