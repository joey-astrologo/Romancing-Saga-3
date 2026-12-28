from struct import pack
import unittest

from tools import trade_exit, trade_grid, trade_print
from tools.cartridge import physical


class TradeGrid(unittest.TestCase):
    def test_plane_layout(self):
        for cash in (True, False):
            rows = [(i, j) for j in range(32, 80, 16) for i in range(0, 512, 128)]
            data = b"".join(pack("<4H", x, y, 2048+256*k, 64*(k//3)+20*(k%3))
                            + (bytes(16) if cash else b"")
                            for k, (x, y) in enumerate(rows) if not cash or k in (0, 2, 4, 6))
            self.assertEqual(len(trade_grid.cells(data, cash)), 4 if cash else 12)
            for k in (0, 2, 4, 6, 15, 95):
                bad = data[:k]+bytes([data[k] ^ 1])+data[k+1:]
                with self.assertRaises(ValueError):
                    trade_grid.cells(bad, cash)

    def test_adjacent_target(self):
        name, p, _, _ = trade_print.SLOTS[0]
        trade_print.inspect(name, b"", {p+2: 1}, [(p+2) & 65535])
        for delta in (0, 1, 3):
            with self.assertRaises(ValueError):
                trade_print.inspect(name, b"", {p+delta: 1}, [(p+delta) & 65535])

    def test_bid_exit(self):
        image = bytearray(0x47000)
        image[0x467BB:0x467C3] = bytes.fromhex("a90414bdc23068a9")
        for back in (True, False):
            start, join = trade_exit.START, trade_exit.JOIN
            pcs = [trade_exit.ENTRY]+([start, start+2, start+4] if back else
                                      [0xC46740, 0xC467AA, start, start+3])+[join, join+1, 0xC467E7]
            rows = [(i, "cpu", p, image[physical(p)], 48 if back and p < join else 0,
                     126, 2560, 0x659D if p == join+1 else 0, 32 if back else 16, 0,
                     100 if p == trade_exit.ENTRY or p > join else 98) for i, p in enumerate(pcs)]
            report, _ = trade_exit.verify(rows, image, back)
            self.assertEqual(len(report["assembly"]), 3 if back else 2)
            for k in (4, 7, 10):
                bad = list(rows)
                pos = -2 if k > 4 else pcs.index(start)
                bad[pos] = tuple(v ^ 48 if j == k else v for j, v in enumerate(rows[pos]))
                with self.assertRaises(ValueError):
                    trade_exit.verify(bad, image, back)
