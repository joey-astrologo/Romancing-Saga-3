"""Synthetic DMA lane, queue and timing boundaries."""
import unittest
from tools import interrupts as service
from tools.draft import constant


class Services(unittest.TestCase):
    def test_dma_endianness_and_wrap(self):
        regs = {0x2116: 0x10, 0x2117: 0x52}
        row = service.transfer(4, bytes.fromhex("09 18 88 E1 7E 00 00 00"), regs)
        self.assertEqual((row["address"], row["source"], row["size"], row["channel"]),
                         (0x5210, "7EE188", 65536, 2))
        self.assertTrue(row["fixed"])
        for mask, data in [(0, bytes(8)), (3, bytes(8)), (4, bytes(7)), (4, bytes(8)),
                           (1, bytes.fromhex("00 04 00 00 00 00 00 00"))]:
            with self.assertRaises(ValueError):
                service.transfer(mask, data, regs)

    def test_direct_hdma_runs(self):
        self.assertEqual(service.hdma([0x80, 0x81, 0x82, 0]),
                         dict(lines=131, data_bytes=8, table_bytes=12))
        for invalid in ([], [1], [0, 1, 0], [256, 0]):
            with self.assertRaises(ValueError):
                service.hdma(invalid)

    def test_unexpected_interrupt_or_writer(self):
        for event in ("X 1 225 0 50 00FF0A 00FF0A "+"00 "*11,
                      "W 1 225 3 50 004200 C00000 B1",
                      "W 1 225 3 50 004200 C00000 81\nW 1 225 4 51 001300 C00000 00",
                      "W 1 262 0 50 00420B C00000 00"):
            with self.assertRaisesRegex(ValueError, "stack|IRQ|replacement|timing"):
                service.parse(event+"\nDONE 1290")

    def test_draft_base_offsets(self):
        names = {"Base": 0x7E0400}
        self.assertEqual(constant("Base+16", names), constant("Base+$10", names))
        self.assertEqual(constant("Base", names), names["Base"])
        self.assertIsNone(constant("Other", names))

    def test_slot_scan_needs_an_instruction(self):
        from tools.slots import scan
        image = bytes.fromhex("8F 00 13 7E 8F 03 13 C0 8E 05 13 9C 06 13")
        stores = list(scan(image, {0: 4, 8: 2}))
        self.assertEqual([(e["bank"], e["byte"], e["reviewed"]) for e in stores],
                         [("7E", 0, True), ("DBR", 5, False)])
        self.assertFalse(list(scan(bytes(65534)+image[:4], {})))

    def test_table_reader_and_stride(self):
        from tools.tables import inspect
        from tools.cartridge import Span
        row = Span(0x51D71, 0x51D7B, "table", "PacketRowDestinations", "test.asm")
        data = bytearray(0x51E60)
        data[0x51E58:0x51E5C] = bytes.fromhex("BF 71 1D C5")
        data[row.start:row.end] = b"".join((0x7400+0xC0*i).to_bytes(2, "little") for i in range(5))
        self.assertEqual(inspect(row, data, {0x51E58: 4})["slots"], 5)
        with self.assertRaisesRegex(ValueError, "reader"):
            inspect(row, data, {})
        data[row.start+2] += 1
        with self.assertRaisesRegex(ValueError, "Nonlinear"):
            inspect(row, data, {0x51E58: 4})
