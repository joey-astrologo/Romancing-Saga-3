"""Invented, ROM-free boundary and representation tests."""
import struct
import unittest

from tools import data, proof
from tools.build import ROOT, binary_source
from tools.cartridge import ledger
from tools.events import windows, sfc


class SyntheticData(unittest.TestCase):
    def test_producer_map(self):
        spans = ledger(ROOT / "analysis/ownership.json")
        self.assertEqual({s.start: (s.kind, s.size) for s in spans if s.source == "data.asm"},
                         data.LAYOUT)
        script = binary_source(spans, "data.asm")
        self.assertEqual(script.count(".INCBIN"), 9)
        self.assertNotIn("Raw_", script)
        self.assertEqual(sum(size for _, size in data.LAYOUT.values()), 147719)

    def test_name_boundaries(self):
        block = data.glyph_bytes("異") + data.glyph_bytes("　")*6
        row = data.name_record(17, block)
        self.assertEqual(row, dict(slot=17, text="異", padding=6))
        self.assertEqual(data.pack_name(17, row), block)
        for bad in (block[:-1], block[:7]+b"\x20", bytes(8)):
            with self.assertRaises(ValueError):
                data.name_record(17, bad)
        for bad in (dict(row, padding=5), dict(row, text="異　", padding=5), dict(row, slot=18)):
            with self.assertRaises(ValueError):
                data.pack_name(17, bad)

    def test_bank_resets_repeated_ends_and_wrap(self):
        cart = bytearray(0x3D0000)
        self.assertEqual([a for i, _, a, _ in sfc.event_ranges(cart) if not i % 1024],
                         [b+2048 for b in sfc.BANKS])
        for first, second in ((5, 4), (0xF801, 0xF801)):
            struct.pack_into("<2H", cart, sfc.BANKS[0], first, second)
            with self.assertRaisesRegex(ValueError, "Invalid end"):
                list(sfc.event_ranges(cart))

    def test_bad_menu_and_truncated_tokens(self):
        for code in ("25 26 27 2f", "20", "4f", "48 00 02 03", "26", "30 01 23"):
            raw = bytes.fromhex(code)
            with self.subTest(code=code), self.assertRaises(ValueError):
                windows.decode(raw, 0, len(raw))

    def test_picture_change_alone_is_insufficient(self):
        mask = b"0"*2304
        for altered in (mask, b"1"+mask[1:], mask[:-1]):
            with self.assertRaises(ValueError):
                proof.compare_ink(mask, altered)
