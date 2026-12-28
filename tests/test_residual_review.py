"""Synthetic boundary checks with no private images."""
import unittest

from tools.resources.boundaries import pack_tile, clear_source, search_prefix
from tools.resources.records import encode
from tools.resources.probe import harness
from tools.review.residual import baseline, witnesses, dma_candidates


class BoundaryTests(unittest.TestCase):
    def test_overlay_members(self):
        source = dict(comparisons=212,local_tests=[dict(action=255)]*90)
        self.assertEqual(encode(search_prefix,source), bytes([212])+bytes([255])*90)
        for invalid in (dict(comparisons=211),dict(local_tests=[]),
                        dict(local_tests=[dict(action=256)]*90)):
            with self.assertRaises(ValueError):
                encode(search_prefix,dict(source,**invalid))

    def test_clear(self):
        self.assertEqual(encode(clear_source,dict(fill=0)),bytes(1))
        for invalid in (True,1,-1):
            with self.assertRaises(ValueError):
                encode(clear_source,dict(fill=invalid))

    def test_tile(self):
        self.assertEqual(pack_tile(dict(pixels=["F0000000"]*8)),b"\x80"*32)
        with self.assertRaises(ValueError):
            pack_tile(dict(pixels=["F0000000"]*7))

    def test_scratch_windows(self):
        self.assertIn(".ORG $6000",harness(0xC1,[],0x6000))
        for addr in (0x6010,-256,0xF000):
            with self.assertRaises(ValueError):
                harness(0xC1,[],addr)

    def test_bank_and_source(self):
        code = bytes.fromhex("a9 10 00 8f 02 43 00 a9 d0 8f 04 43 00")
        self.assertEqual(list(dma_candidates(code,{0:3,7:2})),[(0x100010,"C00000","C00007")])
        self.assertFalse(list(dma_candidates(code.replace(b"\x04",b"\x14"),{0:3,7:2})))

    def test_residual(self):
        self.assertEqual(list(witnesses(0x2DC3C0,15424))[0]["count"],384)
        with self.assertRaises(ValueError):
            baseline({0x19DAA0:1376,0x3E38CF:1})
