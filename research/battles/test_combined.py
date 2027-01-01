"""Combined build invariants. No ROM, game resources or emulator required."""
from types import SimpleNamespace
from unittest import TestCase

from english.layout import pointer
from . import combined_checks, help_review, integration, prototype


class CombinedTests(TestCase):
    def test_contract(self):
        approved = {k for k,(kind,_,_) in help_review.SUGGEST.items() if kind=="Effect"}
        visits = {k for _,pages in combined_checks.HELP.values() for k,_ in pages.values()}
        self.assertEqual(approved,{135,192,188,208,57,210})
        self.assertEqual(set(integration.EFFECTS),approved)
        self.assertEqual(visits,approved)
        self.assertIn((57,1),combined_checks.HELP["arts"][1].values())

    def test_shorten_across_banks(self):
        rom = bytearray(0x500000)
        p = help_review.INDEX+8*188
        first,second = 0x462000,0x480000
        rom[p:p+8] = bytes((4,1))+pointer(first)+pointer(second)
        rom[second] = 12
        f = SimpleNamespace(width={"x":1},ink={"x":{(1,1)}})
        edits = help_review.fit(rom,f,188,["x","x"])
        self.assertEqual(set(edits),{p+1,first})
        for pos,(before,after) in edits.items():
            self.assertEqual(rom[pos:pos+len(before)],before)
            rom[pos:pos+len(before)] = after
        self.assertEqual(rom[p:p+8],bytes((4,0))+pointer(first)*2)
        self.assertEqual(help_review.readback(rom,188),help_review.pack(f,["x","x"]))
        self.assertEqual(rom[second],12)
        with self.assertRaises(ValueError):
            help_review.fit(rom,f,188,["x"]*3)

    def test_loadout(self):
        b = bytearray(2730)
        with self.assertRaises(ValueError):
            integration.outfit(b)
        b[2:248:41] = bytes([0,1,2,3,4,6])
        b[262:264] = bytes((1,3))
        b[0x110],b[0x11a] = 6,1
        integration.outfit(b)
        self.assertEqual(b[39:43],bytes([97,177,187,192]))
        self.assertEqual(b[0x121:0x125],bytes([144,1,169,1]))
        self.assertEqual((*b[19:21],*b[27:30],b[68]),integration.EFFECTS)
        self.assertEqual(len(b),2730)

    def test_number_cells(self):
        cells = combined_checks.expected_tiles
        self.assertEqual(len({cells(n) for n in range(61)}),61)
        self.assertEqual(cells(0)[1],(0x2000,0x2002,0x2000))
        self.assertEqual(cells(10)[1],(0x2000,0x2032,0x2056))
        self.assertEqual(cells(60)[1],(0x2000,0x2046,0x2056))
        for bad in (-1,61):
            with self.assertRaises(ValueError):
                cells(bad)

    def test_markers(self):
        with self.assertRaises(ValueError):
            prototype.drill(b"","delta",first=integration.FIRST)
        with self.assertRaises(ValueError):
            prototype.drill(b"","spells",first=9999)
