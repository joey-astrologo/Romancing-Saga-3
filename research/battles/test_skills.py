"""Offline checks for the private evasion and menu review."""
from collections import Counter
from types import SimpleNamespace
from unittest import TestCase

from english.layout import pointer
from . import evasion, help_review, skills_audit


class LearningTests(TestCase):
    def test_edge_and_counter(self):
        self.assertEqual(evasion.chances(9,0),(0,1,1))
        self.assertEqual(evasion.chances(8,4),(1,2,1))
        self.assertEqual(evasion.chances(0,1),(24,25,21))
        self.assertEqual(evasion.chances(100,0),(0,0,0))
        self.assertEqual(evasion.chances(-100,0),(49,50,50))
        self.assertEqual(evasion.chances(-100,9),(49,50,0))

    def test_all_bytes_at_every_threshold(self):
        for d in range(-10,11):
            for n in range(9):
                old,base,new = evasion.chances(d,n)
                self.assertEqual(old,sum(x+1<base for x in range(256)))
                self.assertEqual(new,sum(8*(x+1)<=base*(8-n) for x in range(256)))
                if n:
                    self.assertLessEqual(new,old)

    def test_unknown_parent(self):
        with self.assertRaises(ValueError):
            evasion.link(bytes(64))


class ReviewTests(TestCase):
    def test_help_rows(self):
        self.assertEqual(Counter(r[0] for r in help_review.SUGGEST.values()),
                         {"Effect":6,"Range":4,"Copy":2})
        f = SimpleNamespace(width={"x":1},ink={"x":{(1,1)}})
        self.assertEqual(len(help_review.pack(f,["x"*208,"x"])),832)
        self.assertEqual(len(help_review.pack(f,["x","x","x"])),1664)
        with self.assertRaises(ValueError):
            help_review.pack(f,["x"*209,"x"])

    def test_independent_page_pointers(self):
        image = bytearray(0x500000)
        p = help_review.INDEX+8*192
        image[p:p+8] = bytes([4,1])+pointer(0x462000)+pointer(0x480000)
        image[0x462000] = 14
        image[0x480000] = 27
        self.assertEqual(help_review.readback(image,192)[::832],bytes((14,27)))
        image[p+1] = 2
        with self.assertRaises(ValueError):
            help_review.readback(image,192)

    def test_speed_sign_and_slots(self):
        from enhanced import ITEM_START,rules
        raw = bytearray(ITEM_START+160*9)
        for pc in (0x5675c,0x56f26,0x21244):
            raw[pc:pc+4] = b"\xbf"+(ITEM_START+8).to_bytes(3,"little")
        ids = [*range(96,224),*rules.ACCESSORIES]
        armor = [[i]+[0]*40 for i in ids]
        raw[ITEM_START+8] = 0xc6
        armor[0][40] = 6
        menu = dict(items=[(i,str(i)) for i in ids],forms=[(i,"Test") for i in range(21)])
        for i in range(21):
            p = 0x3e68cb+11*i+5
            raw[p:p+3] = bytes((0x22,5,0))
        t = dict(item_armor_data=armor,speed=(0,1,2,3,-1,-2,-3),
                 formation_base_data=[[0,2,0,0,4,0,0,0,0,-1,-1,-1,-1,-1,-1]]*21)
        stats = skills_audit.modifiers(raw,t,menu)
        self.assertEqual(stats["forms"][0]["steps"],[2,-1,0])
        self.assertEqual(stats["armor"][0]["weight"],6)
        raw[p+1] = 1
        with self.assertRaises(ValueError):
            skills_audit.modifiers(raw,t,menu)
