"""Synthetic rejection checks for Phase 6 native evidence."""
import unittest
from tools.review import native, edge_cases
from tools.routes import forest_phase


class NativeReview(unittest.TestCase):
    def test_clock(self):
        self.assertEqual(forest_phase("40 53 1189 161 464\nDONE phase\n"),(40,53,1189,161,464))
        for bad in ("40 53 1189 161\nDONE phase","40 53 1189 161 464\nDONE other"):
            with self.assertRaises(ValueError):
                forest_phase(bad)

    def test_edge_banks(self):
        cat = dict(direct=[["C00000","bra","C00000"]],indirect=[])
        native.pointer_review(bytes([128,254]),{0:2},cat)
        with self.assertRaises(ValueError):
            native.pointer_review(bytes([128,255]),{0:2},cat)
        cat["direct"] = [["C00000","jml","C0FF00"]]
        native.pointer_review(bytes.fromhex("5C00FF00")+bytes(65536),{0:4,0xFF00:1},cat)
        with self.assertRaises(ValueError):
            native.pointer_review(bytes.fromhex("5C00FF01")+bytes(65536),{0:4,0xFF00:1},cat)

    def test_width(self):
        self.assertEqual(native.immediate_width(169,16),3)
        self.assertEqual(native.immediate_width(160,16),2)
        self.assertIsNone(native.immediate_width(194,0))

    def test_queue(self):
        row = dict(id="question",at="C00000")
        entry = dict(at="C00000",state="bounded",finding="Evidence from the stack matching test.",next="Trace")
        review = {"question":entry}
        native.reconcile([row],review)
        for stale in ([row,row],[],[dict(row,at="C00100")]):
            with self.assertRaises(ValueError):
                native.reconcile(stale,review)
        entry["next"]=""
        with self.assertRaises(ValueError):
            native.reconcile([row],review)

    def test_bad_action_words(self):
        with self.assertRaises(ValueError):
            edge_cases.check_field(bytes.fromhex("fe ca 32 54 00 00 25 c0 3f 00 ff")+bytes(68))

    def test_push_before_return(self):
        cat = dict(isolated_sections=[],synthetic_returns={"C00000":"C00004"})
        native.stack_scan(bytes.fromhex("A0 03 00 5A 60"),{0:3,3:1,4:1},cat,set())
        with self.assertRaises(ValueError):
            native.stack_scan(bytes.fromhex("A0 03 00 DA 60"),{0:3,3:1,4:1},cat,set())
