import unittest

from tools.cartridge import Span
from tools.resources.discovery import candidates, dma_sources, index, inventory, sequences


class Discovery(unittest.TestCase):
    def test_patterns_are_not_proof(self):
        data = b"".join((0xE25000+3*i).to_bytes(3, "little") for i in range(12))+b"\xff"*44
        spans = [Span(0,len(data),"opaque","raw","opaque.asm")]
        rows, queue = inventory(data, spans, {})
        self.assertEqual(rows[0]["confidence"], "unresolved")
        self.assertEqual(rows[0]["candidates"][0]["count"], 12)
        self.assertEqual(queue[0]["priority"], 2)
        self.assertEqual(rows[0]["repeated"], [["C00024", 44]])
        self.assertEqual(inventory(data, spans, {}), (rows, queue))
        self.assertFalse(list(sequences(b"\xee"*48, 0, 48, 3)))

    def test_anchors_and_boundaries(self):
        data = bytes(i//2 if not i%2 else 0 for i in range(24))
        s = Span(0,24,"opaque","raw","opaque.asm")
        self.assertFalse(list(candidates(data, s, {})))
        self.assertEqual(list(candidates(data, s, {0: []}))[0]["count"], 12)
        with self.assertRaises(ValueError):
            inventory(data[:-1], [s], {})
        with self.assertRaises(ValueError):
            inventory(data, [s,s], {})

    def test_matching_pair(self):
        row = dict(source="C08000", fixed=False, size=16, channel=1, target="VRAM",
                   mode=1, address=512, pc_after="C00000")
        pair = dict(original=dict(dma=[row]), rebuilt=dict(dma=[row.copy()]))
        self.assertEqual(list(dma_sources(pair))[0]["rom"], "C08000")
        row.update(size=8)
        with self.assertRaises(ValueError):
            list(dma_sources(pair))

    def test_bank_ambiguity_and_mirrors(self):
        code = bytes.fromhex("ad0080 af008000 8d0b42 97ff 220080c0")
        spans = [Span(0,len(code),"cpu","test","test.asm")]
        bases, refs = index(code, spans, {0:3,3:4,7:3,10:2,12:4})
        self.assertEqual(bases, {32768: ["C00003"]})
        self.assertEqual(refs["dma_registers"], ["C00007"])
        self.assertEqual(refs["indirect"], ["C0000A"])
        self.assertEqual(refs["transfers"], {"C08000":["C0000C"]})
        self.assertEqual(refs["access"]["C0000A"][1], "write")
        with self.assertRaises(ValueError):
            index(code, spans, {len(code)-1:3})
