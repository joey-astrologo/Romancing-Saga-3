"""Offline checks. No private game material or controller settings required."""
from struct import pack
from types import SimpleNamespace
import unittest
from unittest.mock import patch

from enhanced.tests.integration import decode
from . import aftermath, aftermath_guide, dialogue, intro_fix, party_names, party_release, quest, quest_guide


class QuestTests(unittest.TestCase):
    def test_inn(self):
        for text,width,opening in [("Narrator.",22,b"\x4f\x1a\x28"),
                                   ("Hello "*30,32,b"\x28")]:
            with patch.object(dialogue,"presets",return_value={}),patch.object(aftermath,"text",return_value=text):
                log = []
                ordinary = dialogue.fitted(text,(1,),log)
                v = quest.Script()
                v.windows = []
                fixed = v.narrate(1)
                self.assertEqual(v.windows,log)
                self.assertEqual(fixed[:4],bytes((60,5,10,35) if width==22 else (60,0,9,34)))
                self.assertTrue(ordinary.startswith(opening))
                self.assertEqual(fixed[4:],ordinary[len(opening):].removesuffix(b"\x4f\x1d"))

    def test_result_operands(self):
        base = bytearray(quest.DIVERSION+quest.SIZE)
        pos = 0x410000+5*0xa10
        base[pos:pos+5] = quest.pointer(quest.DIVERSION)+pack("<H",(quest.DIVERSION&65535)+quest.SIZE)
        base[-len(quest.TAIL):] = quest.TAIL
        cart = SimpleNamespace(stock=bytes(base),image=base.copy(),writes=[])
        quest.diversion(cart)
        self.assertEqual(len(cart.image),len(base))
        self.assertEqual([(i,a,b) for i,(a,b) in enumerate(zip(base[-30:],cart.image[-30:])) if a!=b],
                         [(6,114,115),(13,114,115),(20,114,115)])
        with self.assertRaises(ValueError):
            quest.diversion(cart)
        cart.image = base.copy()
        with self.assertRaises(ValueError):
            quest.diversion(cart)
        cart.writes = []
        cart.stock = bytes(base[:-1])+b"\0"
        with self.assertRaises(ValueError):
            quest.diversion(cart)

    def test_first_guard(self):
        p = quest.LILITH
        record = quest.ACTOR+bytes.fromhex("00ca01102201c9013c14")
        rom = bytes(0x380000+p)+record
        idx = [0]*448+[p,p,p+len(record)]
        rooms = {p:dict(actors=[dict(offset=0)],continuation=len(quest.ACTOR))}
        with patch.object(quest.field_maps,"scan",return_value=(idx,rooms,None)):
            self.assertEqual(quest.first_guard(rom),record[:2]+b"\x03"+record[3:])
            with self.assertRaises(ValueError):
                quest.first_guard(rom[:-1])
            idx[1] = p
            with self.assertRaises(ValueError):
                quest.first_guard(rom)

    def test_gon_history(self):
        for old in range(256):
            body = bytearray([old])*0x249
            quest_guide.after_gon(body)
            self.assertEqual(body,bytes([old])*0x247+bytes([old|1,old]))

    def test_intro_call(self):
        rom = bytearray(0x52d900)
        rom[0x52d838:0x52d845] = bytes.fromhex("c9c03b901bc9403eb016694099")
        ledger = [(0x52d800,0x52d85c,"battle_calls_52D800","assembly"),
                  (0x52d3e8,0x52d500,"mirror","shared"),(0x50955a,0x509d38,"mirror","shared")]
        labels = {"battle":{"moves":[(0x3b8e,(0,"Twin Spike"))],"pad":{}},
                  "windows":{"calls":{"82":[[0xd445,0xdd1d]],"80":[[0x9660,0x9cf8]]}}}
        strips = (b"a"*128,b"b"*128)
        with patch.object(intro_fix,"changes"),patch.object(intro_fix,"sources",return_value={"labels":labels}), \
             patch.object(intro_fix,"font"),patch.object(intro_fix,"shout",return_value=(60,strips)), \
             patch.object(intro_fix,"bubble",return_value=(9,33)):
            edits = intro_fix.edits(rom,ledger)
            self.assertEqual(edits,{0x52d839:b"\x8e",0x509680:b"".join(strips),
                             0x52d4ce:bytes.fromhex("092180960097507f5253")+bytes(40)})
            with self.assertRaises(ValueError):
                intro_fix.edits(rom,ledger[:-1])
            rom[0x509680] = 1
            with self.assertRaises(ValueError):
                intro_fix.edits(rom,ledger)

    def test_party_update(self):
        old = bytes(8388608)
        new = bytearray(old)
        new[0xffdc:0xffe0] = b"abcd"
        new[0x541000:0x541200] = b"x"*512
        spans = [(0x541000,0x541200),(0xffdc,0xffe0)]
        patch = party_release.update(old,new,spans)
        self.assertEqual(decode(old,patch),new)
        with self.assertRaises(ValueError):
            decode(new,patch)
        with self.assertRaises(ValueError):
            party_release.update(old,new,spans[:1])
        with self.assertRaises(ValueError):
            party_release.update(old,new,spans[1:])

    def test_order(self):
        self.assertEqual(len(aftermath_guide.HELP),14)
        rows = quest_guide.ROOMS
        self.assertEqual(len(set(row[0] for row in rows)),8)
        self.assertEqual([r[1] for r in rows],[769,769,769,448,458,458,460,460])
        self.assertEqual([r[-1] for r in rows[3:]],[(89,),(86,75),(86,),(88,),()])

    def test_dream_name_reader(self):
        image = bytearray(party_names.PUB_MEMBER+32)
        image[party_names.PUB_MEMBER:] = bytes.fromhex("bd00f029ff00c92a00b0ea0a0a0a0aaaa57bdf0a1269")
        for row in range(6):
            image[0x3cc66f+9*row:0x3cc671+9*row] = bytes((0x39,row))
            if row:
                image[0x3cc636+9*row:0x3cc638+9*row] = bytes((0x39,row))
        self.assertEqual(party_names.roster_reader(image),party_names.PUB_MEMBER)
        for p in (0x3cc640,0x3cc66f,0x3cc69d,party_names.PUB_MEMBER):
            image[p] ^= 1
            with self.assertRaises(ValueError):
                party_names.roster_reader(image)
            image[p] ^= 1

    def test_name_patch_owners(self):
        p = party_names
        cart = SimpleNamespace(image=bytearray(0x700000),writes=[])
        ledger = [(p.RESERVE,p.LIMIT,"Reserve_tavern_84c_541000","padding")]
        destinations = {}
        for i,(a,old,label,owner) in enumerate(p.HOOKS):
            cart.image[a:a+4] = bytes.fromhex(old)
            ledger.append((a,a+4,owner,"assembly"))
            destinations[label] = p.RESERVE+i
        cart.stock = bytes(cart.image)
        with patch.object(p,"program",return_value=(b"abc",destinations)), \
             patch.object(p,"roster_reader"),patch.object(p,"names"):
            with self.assertRaises(ValueError):
                p.install(cart,ledger[1:])
            cart.writes = [(p.HOOKS[-1][0]-1,p.HOOKS[-1][0],"other")]
            with self.assertRaises(ValueError):
                p.install(cart,ledger)
            self.assertEqual(cart.image,cart.stock)
            cart.writes = []
            p.install(cart,ledger)
            self.assertEqual(len(p.audit(cart.stock,cart.image,cart.writes,ledger)),4)
            cart.image[p.RESERVE] ^= 1
            with self.assertRaises(ValueError):
                p.audit(cart.stock,cart.image,cart.writes,ledger)
