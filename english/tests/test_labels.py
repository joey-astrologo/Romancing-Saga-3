"""Synthetic tests. No private inputs or historical work tree."""
from struct import unpack_from
import unittest

from english import army, combat, interface, menus, techniques, trade
from english.audit.army import grid, decode
from english.bold import Font


class Labels(unittest.TestCase):
    def setUp(self):
        self.font=Font([[" ",0,["."]],["X",1,["#.#",".#.","#.#"]]])

    def test_help_width(self):
        self.assertEqual(len(interface.help_line(self.font,"X"*52)),416)
        for line in ("X"*53," ","!"):
            with self.assertRaises(ValueError):
                interface.help_line(self.font,line)

    def test_quadrants(self):
        self.assertEqual([interface.quadrant(x,y)for y in (0,8)for x in (0,8)],[0,8,16,24])
        self.assertEqual(interface.quadrant(31,15),63)

    def test_raster(self):
        self.assertEqual(menus.raster(self.font,"X",1)[2:8],bytes.fromhex("a0004000a000"))
        with self.assertRaises(ValueError):
            menus.raster(self.font,"X"*5,1)

    def test_number(self):
        font=[{(0,3)} for i in range(10)]
        for n,cells in ((0,2),(99,2),(100,3),(9999,3)):
            data=interface.number(font,n,cells)
            self.assertEqual(len(data),64*cells)
            self.assertEqual(sum(bin(v).count("1")for v in data),len(str(n)))
        for n,cells in ((-1,2),(100,2),(10000,3)):
            with self.assertRaises(ValueError):
                interface.number(font,n,cells)

    def test_strips(self):
        a,b=combat.strips({(1,2)},8)
        self.assertEqual(len(a),len(b))
        self.assertEqual(a[4],0xe0)
        self.assertEqual(b[0:2],bytes([0,0x55]))
        with self.assertRaises(ValueError):
            combat.strips({(0,0)},8)

    def test_best_fit(self):
        gaps=[[0,40],[50,100],[120,160]]
        combat.exclude(gaps,10,25)
        self.assertEqual([combat.take(gaps,n)for n in (10,11,4,40)],[0,25,36,120])
        with self.assertRaises(ValueError):
            combat.take(gaps,51)

    def test_columns(self):
        data=techniques.columns(self.font,"XXX",1)
        self.assertEqual(len(data),2)
        self.assertEqual(data[0][0],0xaa)
        self.assertEqual(data[1][0],0xa0)
        with self.assertRaises(ValueError):
            techniques.columns(self.font,"XXXXX",1)

    def test_transfer(self):
        for n,short,ahead in ((2,True,None),(2,False,None),(3,False,None),
                              (3,False,[7,500]),(4,False,None)):
            args=[2,3,1,n,256,short,ahead]
            blob=army.descriptor(*args)
            self.assertEqual(decode(0x651200,blob)[1:],args)
            self.assertEqual(sum(unpack_from("<HHH",blob,10)),37 if short else 68)
        for tile,n,short in ((1,3,True),(15,2,False),(0,5,False)):
            with self.assertRaises(ValueError):
                army.descriptor(0,1,tile,n,500,short,None)

    def test_planes(self):
        for art,notice in ((".+#."*4,False),("..##"*32,True)):
            rows=[art[i:]+art[:i]for i in range(16)]
            self.assertEqual(grid(army.picture(rows,notice),notice),rows)
        with self.assertRaises(ValueError):
            army.picture(["?"*16]*16,False)

    def test_unbound(self):
        with self.assertRaises(ValueError):
            list(army.render(dict(tiles=[],transfers=[[0x650100,2,3,1,2,400,False,None]])))

    def test_business(self):
        self.assertEqual(trade.encoded(self.font,"X X"),bytes([12,1,0,1,255]))
        with self.assertRaises(ValueError):
            trade.encoded(self.font,"X"*65)
