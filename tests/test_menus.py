"""Synthetic UI constraints and negative evidence checks."""
import unittest
from pathlib import Path
from unittest.mock import patch

from tools import items, menus, routes, tables
from tools.cartridge import Span
from tools.route_coverage import Coverage, samples


class Menus(unittest.TestCase):
    def test_consume_mask_and_amount(self):
        self.assertIsNone(tables.item_effect(0))
        self.assertEqual(tables.item_effect(0x80FA),
                         dict(single=False, consume=True, fields=[26, 28, 24], amount="full"))
        for word in (0x0108, 0xC9, 0x40C1, 0xFFFA, 0x30CB):
            with self.assertRaises(ValueError):
                tables.item_effect(word)

    def test_ramp(self):
        steps = list(items.steps(bytes([3, 7, 1, 34, 10, 12]), tables.item_effect(0x1ED9)))
        self.assertEqual(len(steps), 32)
        self.assertEqual(steps[0], bytes([3, 7, 1, 34, 10, 12]))
        self.assertEqual(steps[15], bytes([3, 7, 16, 34, 11, 12]))
        self.assertEqual(steps[-1], bytes([3, 7, 31, 34, 12, 12]))
        with self.assertRaises(ValueError):
            list(items.steps(bytes([0, 0, 5, 4, 0, 0]), tables.item_effect(0x1EC9)))

    def test_shop_structure(self):
        self.assertEqual(tables.offers(bytes(range(10))), list(range(10)))
        self.assertEqual(tables.offers(bytes([255])*10), [])
        for record in (bytes(9), bytes(11), bytes([255])+bytes(9)):
            with self.assertRaises(ValueError):
                tables.offers(record)

    def test_purchase_reservation(self):
        self.assertEqual(menus.inventory("sale", 8100)[1][16:18], bytes([255, 0]))
        self.assertEqual(menus.inventory("sale", 8460)[1][16:18], bytes([9, 0]))
        self.assertEqual(menus.inventory("sale", 8700)[1][16:18], bytes([9, 1]))
        for case in ("full", "limit", "poor"):
            self.assertEqual(menus.inventory(case, 8100), menus.inventory(case, 8700))

    def test_wallet_boundaries(self):
        self.assertEqual(menus.sale_credit(5001, 99, 9999), (10000, 99))
        self.assertEqual(menus.sale_credit(9999, 65535, 5), (10000, 65536))
        self.assertEqual(menus.sale_credit(10000, 0xFFFFFFFE, 6), (10000, 0xFFFFFFFF))
        with self.assertRaises(ValueError):
            menus.sale_credit(10001, 0, 1)

    def test_hires_requires_opt_in(self):
        trace = "screen 2 ui "+"010203"*(512*478)+"\nDONE 3 room"
        with self.assertRaises(ValueError):
            routes.read(trace, "room", 3)
        self.assertEqual(len(routes.read(trace, "room", 3, hires=True)[1]["ui"]), 512*478*3)

    @patch("tools.route_coverage.reviewed", return_value=({0: 2}, {}))
    def test_bank_probe(self, _):
        spans = [Span(3, 4, "table", "test", "test.asm")]
        c = Coverage(Path("."), spans, bytes([0xA9, 0xEA, 0xEA, 0xEA]))
        def row(pos=0, op=0xA9, ps=32):
            return (1, "cpu", 0xC00000+pos, op, ps, 126, 0, 0, 0, 0, 511)
        self.assertEqual(c.record("one", [row(), row(2, 0xEA)])["pending"], 1)
        c.record("two", [row()])
        self.assertEqual(c.totals()["observed_bytes"], 3)
        for bad in ([row(), row()], [row(ps=0)], [row(1, 0xEA)], [row(3, 0xEA)], [row(op=0)]):
            with self.assertRaises(ValueError):
                c.record("bad", bad)
        with self.assertRaises(ValueError):
            samples([])
