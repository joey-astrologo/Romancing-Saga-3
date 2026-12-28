"""Synthetic messages, monochrome rows and malformed control sequences."""
import unittest

from tools.data import GLYPHS
from tools.resources import font, text


class Japanese(unittest.TestCase):
    def test_fixed_width_and_aliases(self):
        data = b"\x51\x20\xb0\x50"
        row = text.fixed(data)
        self.assertEqual(row, dict(text="あ魔",padding=1))
        self.assertEqual(text.pack_fixed(row,4),data)
        self.assertTrue(GLYPHS.items() <= text.JP.items())
        for block in [b"\x20", b"\x20\x50", b"\x24"]:
            with self.assertRaises(ValueError):
                text.fixed(block)
        with self.assertRaises(ValueError):
            text.pack_fixed(row,3)
        with self.assertRaises(ValueError):
            text.pack_fixed(dict(text="あ　",padding=0),2)

    def test_alphabets(self):
        for k,c in text.JP.items():
            self.assertEqual(text.message(text.encode_text(c),"jp"),dict(tokens=[c]))
        self.assertNotEqual(text.message(b"\x51","staff"), text.message(b"\x51","jp"))
        with self.assertRaises(ValueError):
            text.encode_text("あ","staff")

    def test_control_width(self):
        for mode,operations in text.COMMANDS.items():
            for code,name in operations.items():
                operand = code in text.ARGUMENTS.get(mode,())
                block = bytes([code])+b"\x2e"*operand
                if mode=="army" and name!="end":
                    block += b"\x2e"
                row = text.message(block,mode)
                self.assertEqual(row["tokens"][0]["op"],name)
                self.assertEqual(text.pack_message(row,mode),block)
                if operand:
                    with self.assertRaises(ValueError):
                        text.message(bytes([code]),mode)
        for bad in (b"\x2e\x2e", b"\x47\x2e", b"\x51", b"\x23"):
            with self.assertRaises(ValueError):
                text.message(bad,"army")

    def test_pages(self):
        row = dict(glyphs=[None,0,37])
        self.assertEqual(text.pack_message(row,"pageB"),bytes([0,16,53]))
        with self.assertRaises(ValueError):
            text.message(bytes([54]),"pageB")
        self.assertEqual(text.pack_offsets(dict(lengths=[1,0,2]),[1,0,2]),bytes([0,0,1,0,1,0,3,0]))
        with self.assertRaises(ValueError):
            text.pack_offsets(dict(lengths=[1,2,0]),[1,0,2])

    def test_strip(self):
        source = bytes([128]+[0]*14+[1])
        rows = font.pixels(source)
        self.assertEqual((rows[0],rows[7]),("#"+"."*15,"."*15+"#"))
        self.assertEqual(font.bitmap(rows),source)
        for mask in ["x"*16,"."*15,"#"*17]:
            with self.assertRaises(ValueError):
                font.bitmap([mask]+rows[1:])
        with self.assertRaises(ValueError):
            font.pack_strip(dict(glyphs=[dict(letter="X",rows=rows)]),["Y"],8)
