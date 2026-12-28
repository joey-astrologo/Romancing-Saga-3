"""Synthetic tests. No fixture or historical build required."""
import unittest

from english.audit.history import literal_ips
from english.layout import BANK, SIZE, Layout, Region, address, extent, physical, pointer, sram, validate


class Map(unittest.TestCase):
    def test_bank_roundtrip(self):
        for bank in range(128):
            for pos in (bank*BANK,bank*BANK+32767,bank*BANK+32768,bank*BANK+65535):
                if bank>=126 and pos%BANK<32768:
                    with self.assertRaises(ValueError):
                        address(pos)
                else:
                    self.assertEqual(physical(address(pos)),pos)

    def test_aliases(self):
        for bank in range(64):
            self.assertEqual(physical(bank*BANK+0xfffc),SIZE+bank*BANK+0xfffc)
            self.assertEqual(physical(0x80fffc+bank*BANK),bank*BANK+0xfffc)
        for pc in (-1,0x1000000,0x7e8000,0x7f0080,0x202100,0xbf6000):
            with self.assertRaises(ValueError):
                physical(pc)

    def test_pointers(self):
        self.assertEqual(pointer(0x3f4567),bytes.fromhex("6745ff"))
        self.assertEqual(pointer(0x418000,local=1),bytes.fromhex("0080"))
        self.assertEqual(pointer(0x7f8000),bytes.fromhex("00803f"))
        for bank in (0x81,0xc1,0x42,256,-1):
            with self.assertRaises(ValueError):
                pointer(0x418000,local=bank)

    def test_sram(self):
        for bank in (0x20,0x3f,0xa0,0xbf):
            for pos in (0,2730,5460,8191):
                self.assertEqual(sram(bank*BANK+24576+pos),pos)
        for pc in (0x806000,0xc06000,0x208000,0x7f6000,0x1f7fff):
            with self.assertRaises(ValueError):
                sram(pc)

    def test_dma(self):
        extent(0x417800,2048,1024,4)
        for args in ((0x41ffff,2),(0x410000,0),(0,8,3),(2,4,4),(0,5,2,4),(0,4,1,3)):
            with self.assertRaises(ValueError):
                extent(*args)


class Link(unittest.TestCase):
    def setUp(self):
        self.stock=bytes(SIZE)
        self.layout=Layout(self.stock,[(30,40)])
        self.region=Region("small",0x418000,0x418010)
        self.layout.place("reader",0x418004,b"ab","code","test")

    def test_forbidden(self):
        for pos in (0xffaf,0x40ffb0,29,39,0x418003,0x418004,0x418005,0x7e1234):
            with self.assertRaises(ValueError):
                self.layout.place("bad",pos,b"ab","code","test")
        with self.assertRaises(ValueError):
            self.layout.place("reader",0,b"ab","code","test")
        for name,offset in (("other",0),("reader",2),("reader",-1)):
            with self.assertRaises(ValueError):
                self.layout.ref(name,offset=offset)

    def test_first_fit(self):
        alloc=self.layout.allocate
        self.assertEqual(alloc("tiles",[self.region],bytes(8),"gfx","test",alignment=4,dma=2),0x418008)
        self.assertEqual(alloc("map",[self.region],bytes(4),"map","test",local=1),0x418000)
        self.assertEqual(self.layout.ref("map",local=0x41),bytes.fromhex("0080"))
        with self.assertRaises(ValueError):
            alloc("full",[self.region],bytes(3),"gfx","test")
        with self.assertRaises(ValueError):
            alloc("wrong",[self.region],bytes(1),"gfx","test",local=0x42)

    def test_checksum_and_vectors(self):
        # Complement pairs contribute 510 per header including on the first link.
        stock=bytearray(self.stock)
        stock[0xffdc:0xffde]=bytes([255,255])
        image,ledger=Layout(bytes(stock)).link()
        self.assertEqual(sum(b-a for a,b,*_ in ledger),2*SIZE)
        for pos in (0,0xffdc,0x40fffc):
            wrong=bytearray(image)
            wrong[pos]^=1
            with self.assertRaises(ValueError):
                validate(wrong,stock)


class Migration(unittest.TestCase):
    def test_ordered_literal(self):
        row=bytes.fromhex("0000010002aabb")
        self.assertEqual(literal_ips(b"x",b"PATCH"+row+b"EOF",3),bytes.fromhex("78aabb"))
        for data in (row[:-1],row*2,b"",row[:4],bytes.fromhex("0000020001aa")):
            with self.assertRaises(ValueError):
                literal_ips(b"x",b"PATCH"+data+b"EOF",3)
