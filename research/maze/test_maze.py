"""Synthetic format, navigation and export tests. No private inputs required."""
import json
from pathlib import Path
from struct import pack
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch

import numpy as np

from . import native, navigation, palette, source, verify
from . import __main__ as lab


def chunk(tag, body):
    return pack("<4sI", tag, len(body))+body


def gif_codes(codes):
    bits = sum(n << (i*9) for i, n in enumerate(codes))
    return bits.to_bytes((9*len(codes)+7)//8, "little")


class Readers(unittest.TestCase):
    def test_boundaries(self):
        raw = chunk(b"TEST", bytes(8))+bytes(4)
        self.assertEqual(source.chunks(raw), [("TEST", bytes(8))])
        for bad in (raw[:-1], raw+b"\0", raw[:-1]+b"1", chunk(b"TEST", b"")+bytes(4),
                    b"TEST"+b"\xff"*4+bytes(4)):
            with self.assertRaises(ValueError):
                source.chunks(bad)

    def test_atr(self):
        area = 32*64
        head = chunk(b"ATHD", pack("<12h", 32, 64, -2, 6, 0, 0, 23, 48, 0, 0, 23, 48))
        ev = chunk(b"ATEV", bytes(2*area+8))
        def body(cell):
            return head+ev+chunk(b"ATCO", pack("<H", cell)+bytes(2*area+6))+bytes(4)
        meta, events, codes = source.attributes(body(31))
        self.assertEqual((meta["offset"], codes[0, 0], events.shape), ([-2, 6], 31, (64, 32)))
        for raw in (body(256), body(1)[32:], body(1)[:-5]+b"1"+bytes(4), body(0).replace(b"ATEV", b"ABCD")):
            with self.assertRaises(ValueError):
                source.attributes(raw)

    def test_layer_and_names(self):
        head = chunk(b"MHDR", pack("<14i", 36, 36, 36, 36, 64, 64, 1, 1, 1, 1, 2048, 0, 0, 0))
        def raw(n=1, key=0, name=b"bg1\0"):
            return (head+chunk(b"MLAY", pack("<5ihh", n, 0, 0, 36, 36, key, 0))+
                    chunk(b"MLAN", name.ljust(8, b"\0"))+bytes(4))
        self.assertEqual(source.background(raw())[0]["pitch"], 2016)
        for bad in (raw(2), raw(key=1), raw(key=-2), raw(name=b"bg3"), raw(name=b"badlayer"),
                    raw()[:-4]+chunk(b"MLAN", bytes(8))+bytes(4), raw()[:64]+bytes(4)):
            with self.assertRaises(ValueError):
                source.background(bad)

    def test_door_bounds(self):
        data = pack("<4i", 1, 1, 6, 2)+b"door_x\0\0"
        self.assertEqual(source.doors(data, 7, 4)[0]["xy"], [6, 2])
        for bad in (data[:16], data[:18], data[4:], data[:-2]+b"xx"):
            with self.assertRaises(ValueError):
                source.doors(bad, 7, 4)
        with self.assertRaises(ValueError):
            source.doors(data, 6, 4)

    def test_gif_clear_and_dictionary(self):
        buf = gif_codes([256, 7, 258, 256, 3, 257])
        self.assertEqual(source.expand_lzw(buf, 4), bytes([7, 7, 7, 3]))
        for codes in ([256, 8, 490, 257], [1, 257], [256, 8], [256, 8, 8, 257]):
            with self.assertRaises(ValueError):
                source.expand_lzw(gif_codes(codes), 1)
        with self.assertRaises(ValueError):
            source.alpha(b"GIF89a", [64, 64], 1)

    def test_order(self):
        data = np.array([[8, 128], [0x8008, 136]], dtype="<u2")
        rows, n = navigation.links(data, [(16, 1), (12, 4), (16, 0)], [0, 0])
        self.assertEqual(n, 3)
        self.assertEqual([p.get("exit") for p in rows], [1, None, None, 0])
        self.assertEqual([p["effective"] for p in rows], [0, 0, 0, 136])
        with self.assertRaises(ValueError):
            navigation.links(data, [(16, 1)], [0])

    def test_no_wrap(self):
        mask = np.array([[1, 0, 1], [1, 0, 1]], dtype=bool)
        self.assertEqual(navigation.region(mask, (0, 0)).sum(), 2)
        self.assertFalse(navigation.region(mask, (-1, 0)).any())
        self.assertEqual(navigation.project((4, 2), (-2, 8), 8), (16, 80))
        self.assertEqual(navigation.signed(65528), -8)


class Packing(unittest.TestCase):
    def test_native_fill_literal(self):
        for word in (0x0400, 0x00ff, 0x0100, 0xc27f):
            blob, _ = native.program(np.full((32, 32), word, dtype="<u2"))
            self.assertEqual(blob, b"\x11"+pack("<HH", word+256, 5))
            with self.assertRaisesRegex(ValueError, "stamp"):
                verify.layout(blob[:1]+b"\x00\x04"+blob[3:])

    def test_bias_and_clipping(self):
        plane = np.array([[0x401, 0x401, 0x600, 0xC67F]], dtype="<u2")
        blob, size = native.program(plane)
        self.assertEqual(size, [32, 32])
        np.testing.assert_array_equal(verify.layout(blob)[0, :4], plane[0])
        with self.assertRaises(ValueError):
            verify.layout(blob[:-1])
        with TemporaryDirectory() as tmp:
            path = Path(tmp)
            meta = lab.project_plane(plane, {"grid": [32, 32], "offset": [3, 0]}, path)
            self.assertEqual(meta["words_outside_grid"], 1)
            self.assertEqual(json.loads((path/"margins.json").read_text())["patches"], [[-1, 0, 0x600]])

    def test_all_mirrors(self):
        a = np.arange(64, dtype="u1").reshape(8, 8) % 15+1
        data = np.array([a, a[:, ::-1], a[::-1], a[::-1, ::-1]]).reshape(4, 64)
        raw, refs = native.encode(data, [0]*4, (2, 2))
        self.assertEqual(len(raw), 32)
        self.assertEqual(set((refs >> 14).ravel()), set(range(4)))
        pal = pack("<16H", *range(16))+bytes(192)
        actual = native.decode(raw, refs, pal)
        np.testing.assert_array_equal(actual, verify.raster(native.pack_pages(raw), refs, pal))
        self.assertEqual(actual[0, 0].tolist(), [8, 0, 0])
        for bad, words, colors in ((raw[:-1], refs, pal), (raw, refs+1, pal), (raw, refs, pal[2:]),
                                   (raw, refs & 1023, pal)):
            with self.assertRaises(ValueError):
                native.decode(bad, words, colors)

    def test_override_survives_rebuild(self):
        samples = np.random.default_rng(42).integers(0, 256, (12, 64, 3), dtype="u1")
        lib = {str(i): cell for i, cell in enumerate(samples)}
        row = [[0, 0, 0]]+[[3, 12, 7]]*15
        patch_data = {"tiles": {"2": {"bank": 3, "rows": ["11CC1122"]*8}},
                      "palettes": {"demo": {"3": row}}}
        with TemporaryDirectory() as tmp, patch.object(lab, "OUTPUT", Path(tmp)):
            path = Path(tmp)/"fixes.json"
            data = json.dumps(patch_data)
            path.write_text(data)
            for _ in range(2):
                changes, overrides = lab.edits(path, {"demo": lib})
                banks, groups, indices, _, _, vec, _ = lab.train("demo", lib, changes, overrides["demo"])
                self.assertEqual(banks[2].tolist(), row)
                self.assertEqual(groups[2], 2)
                self.assertEqual(indices[2, 2], 12)
                self.assertEqual(palette.representatives(vec, [2], 3)[2], 2)
                self.assertEqual(path.read_text(), data)
                self.assertEqual(json.loads((Path(tmp)/"demo-tiles.json").read_text())["2"],
                                 patch_data["tiles"]["2"])
            for bad in ({"tiles": {"unknown": {}}}, {"tiles": {"2": {"bank": 0, "rows": []}}},
                        {"tiles": {"2": None}}, {"palettes": {"demo": []}},
                        {"tiles": {"2": {"bank": 1, "rows": ["00000000"]*8}}}, {"unknown": 1}):
                path.write_text(json.dumps(bad))
                with self.assertRaises(ValueError):
                    lab.edits(path, {"demo": lib})
            with self.assertRaises(ValueError):
                lab.train("demo", lib, {}, {"2": []})

    def test_selection(self):
        v = np.arange(60, dtype="f4").reshape(10, 6)
        self.assertEqual(set(palette.representatives(v, [0, 9], 2)), {0, 9})
        with self.assertRaises(ValueError):
            palette.representatives(v, [0, 1, 2], 2)
