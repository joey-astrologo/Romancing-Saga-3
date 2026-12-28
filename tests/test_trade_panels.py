from struct import pack
import unittest

from tools import trade_panels as panel


class TradePanel(unittest.TestCase):
    def test_plane_pair_and_cursor(self):
        for key, (_, _, _, _, n, start, step) in panel.RINGS.items():
            for suffix, factor in (("Planes", 1), ("TextBases", 2)):
                name = key+suffix
                data = pack(f"<{n}H", *(v//factor for v in range(start, start+n*step, step)))
                self.assertEqual(panel.inspect(name, b"", {}, data)[0], start//factor)
                with self.assertRaises(ValueError):
                    panel.inspect(name, b"", {}, data[2:]+data[:2])
        self.assertTrue(panel.field("QualifiedRowY", ".db", 3))
        self.assertFalse(panel.field("QualifiedRowY", ".dw", 6))
        with self.assertRaises(ValueError):
            panel.inspect("QualifiedRowY", b"", {}, bytes([128]*15))

    def test_scroll_consumer(self):
        data = bytearray(4*34)
        for i in range(30):
            row = i//4 if i < 24 else i-24
            data[16+i*4:20+i*4] = bytes([32, 128+row*16, 234, 48])
        image, ins = bytearray(0x50000), {0x4358B: 4}
        image[0x4358B:0x4358F] = bytes.fromhex("bf78c8c4")
        for r in panel.SPRITES["ReportSprites"][3]:
            pc = 0x40000+r
            ins.update({pc+k: 3 for k in (-3, 0, 3, 6)})
            image[pc-3:pc+9] = bytes.fromhex("a98700a267c8a03018547ec4")
        self.assertEqual(len(panel.inspect("ReportSprites", image, ins, data)), 34)
        for target, k in ((image, 0x4358C), (image, pc-2), (image, pc+4), (data, 17)):
            target[k] ^= 1
            with self.assertRaises(ValueError):
                panel.inspect("ReportSprites", image, ins, data)
            target[k] ^= 1

    def test_masks_and_bit_order(self):
        rows = panel.expected_rows("TradeReverseBits", 256)
        self.assertEqual(rows[0x85], 0xA1)
        self.assertTrue(all(rows[rows[i]] == i for i in range(256)))
        with self.assertRaises(ValueError):
            panel.inspect("TradeReverseBits", b"", {}, bytes(range(256)))
