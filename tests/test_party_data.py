import unittest

from tools.resources import party
from tools.resources.party_checks import delta
from tools.resources.records import decode, encode
from tools.resources.packing import Reader


class PartyData(unittest.TestCase):
    def verify(self,schema,data):
        row = decode(schema,Reader(data))
        self.assertEqual(encode(schema,row),data)
        with self.assertRaises(ValueError):
            decode(schema,Reader(data[:-1]))
        return row

    def test_member(self):
        row = self.verify(party.member,bytes(31)+bytes([255])*8+bytes(8)+bytes([255]))
        row["growth_order"] = 8
        with self.assertRaises(ValueError):
            encode(party.member,row)
        row["growth_order"] = 1
        row["armor"][0]["id"] = 32
        with self.assertRaises(ValueError):
            encode(party.member,row)
        mods = self.verify(party.modifiers,bytes([131])+bytes(7))
        self.assertEqual(delta(mods["strength"]),-3)

    def test_growth(self):
        self.verify(party.parameters,bytes([1])*15)
        self.verify(party.order,bytes(reversed(range(16))))
        self.verify(party.affinity,bytes([255])*16)
        self.verify(party.increases,bytes(range(8)))
        for schema,bad in ((party.parameters,bytes(15)),(party.order,bytes(16)),(party.increases,bytes(reversed(range(8))))):
            with self.assertRaises(ValueError):
                decode(schema,Reader(bad))

    def test_formation(self):
        self.verify(party.positions,bytes(range(12)))
        self.verify(party.formation,bytes([1,2,4,8,255])+bytes(6))
        self.verify(party.navigation,bytes([0,2,1,5,255,255]))
        for schema,bad in ((party.navigation,bytes([0,2,2,5,255,255])),(party.formation,bytes(11))):
            with self.assertRaises(ValueError):
                decode(schema,Reader(bad))

    def test_commander(self):
        self.verify(party.pairings,bytes([42,90])*6)
        self.verify(party.partner,bytes([89,5,9,10,255,255]))
        self.verify(party.moves,bytes([37]*6+[128]))
        for schema,bad in ((party.pairings,bytes([42,255])*6),(party.partner,bytes(6)),(party.moves,bytes(7))):
            with self.assertRaises(ValueError):
                decode(schema,Reader(bad))
