import unittest

from tools import dialogue, routes


class Dialogue(unittest.TestCase):
    def test_font_boundaries(self):
        self.assertEqual(dialogue.glyph_address(0x50), (0, 0))
        self.assertEqual(dialogue.glyph_address(0x2008), (8, 256))
        self.assertEqual(dialogue.glyph_address(0x23ff), (1023, 0x7f70))
        for n in (0x4F, 0x123, 0x2400):
            with self.assertRaises(ValueError):
                dialogue.glyph_address(n)

    def test_last_phase_and_wrap(self):
        self.assertEqual(dialogue.after_glyph(64, 9, 3, 7, 1, 0x2A30, 2),
                         (64, 7, 1, 0x2A30, 0))
        self.assertEqual(dialogue.after_glyph(0, 9, 3, 8, 1, 0x2A32, 14),
                         (0, 0, 2, 0x2A62, 0))
        with self.assertRaises(ValueError):
            dialogue.after_glyph(0, 9, 3, 9, 1, 0x2A32, 2)

    def test_missing_or_changed_color(self):
        screen = bytearray(256*239*3)
        with self.assertRaises(ValueError):
            dialogue.fingerprint(screen, "options")
        p = (103*256+16)*3
        screen[p:p+3] = bytes([255, 99, 99])
        first = dialogue.fingerprint(screen, "options")
        screen[p:p+3] = bytes([255, 132, 132])
        self.assertEqual(dialogue.fingerprint(screen, "options"), (first[0], 132))
        screen[p+3:p+6] = bytes([255, 99, 99])
        with self.assertRaises(ValueError):
            dialogue.fingerprint(screen, "options")

    def test_name_bitplanes(self):
        class TestFont:
            def __getitem__(self, key):
                return 0x80 if key in (0x2C0000, 0x2C0088) else 0
        screen = bytearray(256*239*3)
        for x, y in ((17, 143), (25, 151)):
            p = 3*(y*256+x)
            screen[p:p+3] = bytes([255]*3)
        self.assertEqual(dialogue.verify_name_pixels(screen, TestFont(), [0x50]), 2)
        screen[p] = 0
        with self.assertRaises(ValueError):
            dialogue.verify_name_pixels(screen, TestFont(), [0x50])

    def test_trace_shape(self):
        for trace in ("", "event 9 ABC\nevent 1 DEF\nDONE 10 test",
                      "screen 1 example 00\nDONE 10 test"):
            with self.assertRaises(ValueError):
                routes.read(trace, "test", 10)
        with self.assertRaises(ValueError):
            routes.crop(bytes(256*239*3), 254, 0, 3, 5)
