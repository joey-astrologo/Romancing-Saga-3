"""ROM-free negative and positive controls for the opt-in link."""
from dataclasses import replace
import unittest

from english import patch
from english.layout import HEADERS, physical
from tools.cartridge import SIZE
from enhanced import START, STOP, ITEM_START, ITEM_STOP, MEDIA
from enhanced.build import BML, apply
from enhanced.layout import Part, Planner, header


class Placement(unittest.TestCase):
    def setUp(self):
        self.parts = [Part("stock",0x50000,b"x"*65536,"shared",0x50000),
                      Part("mirror",0x450000,b"x"*65536,"shared",0x50000),
                      Part("mirror",START,bytes(STOP-START),"shared",START-SIZE)]
        self.plan = Planner(self.parts)

    def place(self,name="module",pc=START,n=12,alignment=4):
        self.plan.place(name,pc,bytes(n),"enhanced/asm","tested reader",alignment)

    def test_partition(self):
        self.place(pc=START+4)
        self.place(name="tail",pc=STOP-4,n=4)
        pieces = list(self.plan.partition())
        self.assertEqual([p.name for p in pieces[2:]],["mirror","module","mirror","tail"])
        self.assertEqual(b"".join(p.data for p in pieces[2:]),self.parts[-1].data)
        self.assertEqual(pieces[-2].source,START-SIZE+16)
        with self.assertRaises(ValueError):
            self.plan.link(False)

    def test_collision(self):
        self.place()
        for args in (("module",START+16),("overlap",START+4),("bad",START-4),
                     ("end",STOP-8),("align",START+17),("outside",0x440000),
                     ("wrap",0x4dfffc),("large",START,16385),("empty",START,0)):
            with self.subTest(args=args), self.assertRaises(ValueError):
                self.place(*args)

    def test_armor_space(self):
        parts = [Part("mirror",ITEM_START,bytes(ITEM_STOP-ITEM_START),"shared",ITEM_START-SIZE)]
        p = Planner(parts)
        p.place("record",ITEM_START,b"1234","gear","index",256)
        for addr in (ITEM_START-4,ITEM_START,ITEM_STOP-2,ITEM_STOP):
            with self.subTest(address=addr), self.assertRaises(ValueError):
                p.place("bad",addr,bytes(4),"gear","index")
        p.place("tail",ITEM_STOP-4,bytes(4),"gear","index")

    def test_foreign_owner(self):
        self.parts[-1] = replace(self.parts[-1],name="Event",kind="field")
        with self.assertRaises(ValueError):
            self.place()

    def test_alias(self):
        self.assertEqual(physical(START),START)
        self.assertNotEqual(physical(START+2*SIZE),START)
        with self.assertRaises(ValueError):
            physical(START-SIZE)
        args = ("SaveHook",0xc5ecca,b"xxxx",b"abcd","caller","callee")
        for shadow in (None,"not-this-shadow"):
            with self.assertRaises(ValueError):
                self.plan.hook(*args,shadow=shadow)
        self.plan.hook(*args,shadow="mirror")
        self.assertEqual(set(self.plan.replacements),{0x5ecca,0x45ecca})
        with self.assertRaises(ValueError):
            self.plan.hook(*args,shadow="mirror")

    def test_stale_hook(self):
        for pc,before in ((0xc5ecca,b"bad!"),(0xc5ecca,b"xx"),(0x85ecca,b"xxxx"),
                          (0x05ecca,b"xxxx"),(0x7eecca,b"xxxx"),(0xc0ff00,b"xxxx")):
            with self.assertRaises(ValueError):
                self.plan.hook("x",pc,before,b"test","asm","caller",shadow="mirror")

    def test_header(self):
        data = bytearray(80)
        with self.assertRaises(ValueError):
            header(data)
        data[37:41] = bytes((53,2,13,3))
        new = header(data)
        self.assertEqual(len(new),80)
        self.assertEqual(1024<<new[40],MEDIA)
        self.assertEqual(new[48:],data[48:])
        self.assertIn(b"ram name=save.ram size=0x8000",BML)
        self.assertEqual(HEADERS,(0xffb0,0x40ffb0))

    def test_patch_input(self):
        for n in (SIZE-1,SIZE,SIZE+1):
            with self.assertRaises(ValueError):
                apply(bytes(n),b"",b"")
        source = bytes(range(64))
        bps = patch.encode(source,source*2)
        self.assertEqual(patch.apply(source,bps),source*2)
        for bad in (bps[:-1],bps+b"x",bps[:9]+bytes([bps[9]^1])+bps[10:]):
            with self.assertRaises(ValueError):
                patch.apply(source,bad)
