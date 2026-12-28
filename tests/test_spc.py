import tempfile
import unittest
from pathlib import Path

from tools.resources import audio
from tools.resources.records import encode
from tools.spc import validate_listing
from tools.spc700 import decode, OPS


class Sound(unittest.TestCase):
    def test_operand_order(self):
        self.assertEqual(len(OPS),256)
        for op in range(256):
            c = decode(bytes([op,1,2]),0)
            self.assertTrue(1<=c.end<=3)
            if c.end>1:
                with self.assertRaises(ValueError):
                    decode(bytes(c.end-2)+bytes([op]),c.end-2)
        self.assertEqual(decode(bytes.fromhex("8F 05 06"),0).render({}),"mov $06,#$05")
        self.assertEqual(decode(bytes.fromhex("FA 01 02"),0).render({}),"mov $02,$01")

    def test_control(self):
        self.assertEqual(decode(bytes.fromhex("03 29 FD"),0).target(),0)
        self.assertEqual(decode(bytes.fromhex("3F 00 20"),0).target(),8192)
        self.assertEqual(decode(bytes.fromhex("2F FC"),0).target(),65534)
        self.assertEqual(decode(bytes.fromhex("1F 00 20"),0).target(),None)

    def test_listing_rejects_raw(self):
        with tempfile.TemporaryDirectory() as d:
            f = Path(d)/"bad.asm"
            f.write_text(".DB 0\n")
            f.with_suffix(".lst").write_text("    1 0000 0000 0000 0000   "+"00".ljust(32)+".DB 0\n")
            with self.assertRaisesRegex(ValueError,"Missing SPC mnemonic"):
                validate_listing(Path(d),bytes(1),{0:decode(bytes(1),0)})

    def test_directory(self):
        p = audio.BANK
        data = bytearray(p+16)
        data[p:p+6] = bytes.fromhex("0B 00 C6 06 00 C6")
        data[p+6] = data[p+11] = 3
        self.assertEqual(audio.directory(data,0,2,p+6,p+16)[0],(p+11,p+16))
        for i in (0,6,10,12,17):
            data[p] = i
            with self.assertRaises(ValueError):
                audio.directory(data,0,2,p+6,p+16)

    def test_loop(self):
        for flag,loop in ((1,18),(3,9)):
            audio.sample(bytes(9)+bytes([flag])+bytes(8),0,18,loop)
        for flag,loop in ((0,0),(1,3),(3,18),(3,27)):
            with self.assertRaises(ValueError):
                audio.sample(bytes(9)+bytes([flag])+bytes(8),0,18,loop)

    def test_slot_bounds(self):
        rows = [{"sample":0} for _ in range(16)]
        rows[0]["sample"] = 82
        self.assertEqual(encode(audio.needed,dict(slots=rows)),bytes([82])+bytes(31))
        rows[2]["sample"] = 1
        with self.assertRaises(ValueError):
            encode(audio.needed,dict(slots=rows))
        with self.assertRaises(ValueError):
            encode(audio.bounds,dict(start=0x4F00,loop=0x4F01))
