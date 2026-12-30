"""Synthetic coverage, layer encoding and patch tests. No game assets."""
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest

import numpy as np

from . import depth, memories, memory_fit, review, verify, woodland


class MarkerTests(unittest.TestCase):
    def test_bridge_uses_offstage_script_and_separate_return(self):
        stage = dict(xy=[32, 72], in_art=False, line=22200)
        event = dict(xy=[44, 47], in_art=True, effective=136, exit=0)
        scene = dict(inbound=[stage], triggers=[event], exits=[dict(target="town", xy=[17, 40])])
        floor = dict(inbound=[dict(xy=[58, 52], in_art=True, line=22380)])
        records = {"d40ev4": dict(navigation=scene), "d40in16": dict(navigation=floor)}
        entry, other = review.waypoints("d40ev4", records)
        self.assertEqual((entry["kind"], entry["visible"], entry["xy"]), ("script", False, [32, 72]))
        self.assertEqual(other["kind"], "record")
        self.assertEqual(review.return_point("d40ev4", records)["xy"], (58, 52))

    def test_hub_and_checkpoint_triggers(self):
        at = dict(in_art=True, candidate=True, effective=8)
        nav = dict(inbound=[], triggers=[dict(at, xy=[32, 23], action=[11, 249]),
                                         dict(at, xy=[32, 61], action=[22, 42])])
        hub = review.waypoints("d40in1", {"d40in1": dict(navigation=nav)})
        self.assertEqual([(p["kind"], p["xy"]) for p in hub],
                         [("arrival", [32, 60]), ("warp", [32, 23]), ("exit", [32, 61])])
        nav["triggers"] = [dict(at, xy=[58, 8], action=[12, 5]),
                           dict(at, xy=[1, 4], action=[12, 12]),
                           dict(at, xy=[1, 5], action=[12, 5], effective=0)]
        nav["actors"] = [dict(at, xy=[58, 51], event=3068)]
        points = review.waypoints("d40in16", {"d40in16": dict(navigation=nav)})
        self.assertEqual([p["kind"] for p in points], ["warp", "memory"])
        self.assertIn("djump03b", points[0]["notes"][0])

    def test_woodland_return_uses_the_receiving_floor(self):
        lines = review.RETURNS["d40ev5"]
        jumps = [dict(line=line, xy=[58, 42], in_art=True) for line in lines]
        records = {"d40ev5": dict(navigation=dict(inbound=[dict(line=5658, xy=[12, 62], in_art=False)])),
                   "d40in21": dict(navigation=dict(inbound=jumps))}
        self.assertEqual(review.return_point("d40ev5", records),
                         dict(room="d40in21", xy=(58, 42), lines=lines))
        jumps[0]["xy"] = [12, 62]
        with self.assertRaisesRegex(ValueError, "return changed"):
            review.return_point("d40ev5", records)
        for jump in jumps:
            jump["in_art"] = False
            jump["xy"] = [12, 62]
        with self.assertRaisesRegex(ValueError, "outside floor"):
            review.return_point("d40ev5", records)

    def test_source_cells_and_scene_positions(self):
        at = dict(xy=[16, 32], in_art=True, candidate=False)
        source = dict(exits=[dict(source_cells=[]), dict(source_cells=[[1, 2]])])
        nav = dict(inbound=[dict(at, line=21), dict(at, line=42),
                            dict(at, source="floor", slot=0), dict(at, source="floor", slot=1)],
                   triggers=[dict(at, exit=0, effective=8, in_art=False)],
                   exits=[dict(target="elsewhere", xy=[6, 1])])
        records = {k: dict(navigation=v) for k, v in
                   [("floor", source), ("d40ev4", nav), ("d40in4", nav)]}
        scene = review.waypoints("d40ev4", records)
        self.assertEqual([p["kind"] for p in scene], ["script", "slot", "arrival", "record"])
        self.assertEqual(scene[0]["notes"], ["L21", "L42"])
        self.assertFalse(scene[0]["candidate"])
        self.assertFalse(scene[-1]["visible"])
        self.assertEqual(review.waypoints("d40in4", records)[-1]["kind"], "exit")
        nav["triggers"][0]["effective"] = 0
        self.assertEqual(review.waypoints("d40in4", records)[-1]["kind"], "record")


class Occlusion(unittest.TestCase):
    def test_tiles_and_stencil(self):
        mask = np.zeros((16, 24), bool)
        mask[:8, :8] = True
        mask[0, 8] = mask[7, 15] = mask[15, 23] = True
        full, mixed = depth.split(mask)
        raw = depth.stencil(mixed)
        self.assertEqual(raw, bytes([1, 0, 128])+bytes(6)+bytes([1, 5, 0])+bytes(7)+b"\1")
        recovered = verify.decode_edges(raw, full.shape)
        np.testing.assert_array_equal(recovered | full.repeat(8, 0).repeat(8, 1), mask)
        for bad in (raw[:-1], raw*2, raw[10:]+raw[:10], bytes(10), bytes(2)+bytes([255])*8,
                    bytes([6])+raw[1:10]):
            with self.assertRaises(ValueError):
                verify.decode_edges(bad, full.shape)

    def test_alternate_encodings(self):
        mask = np.tri(16, 24, dtype=bool)
        full, edges = depth.split(mask)
        ground = np.ones((2, 3, 64), dtype="u1")
        banks = np.zeros((7, 16, 3), dtype=int)
        # An opaque black pixel has the same RGB value as transparent index 0.
        banks[0, 2] = [31, 1, 2]
        ground[1, 1, 37] = 2
        expected = np.zeros((16, 24, 3), dtype="u1")
        expected[12, 13] = [255, 8, 16]
        for second in (True, False):
            art, groups, priority, extra = depth.stack(ground, np.zeros(full.shape, int), full, edges, second)
            with TemporaryDirectory() as tmp:
                folder = Path(tmp)
                stats = depth.export(folder, art, groups, banks, priority, extra)
                self.assertEqual(stats["planes"], 1+second)
                self.assertEqual(bool(extra), not second)
                rgb, high = verify.read_scene(folder, stats, full.shape)
                np.testing.assert_array_equal(rgb, expected)
                np.testing.assert_array_equal(high, mask)

    def test_combined_page_cap(self):
        art = np.ones((2, 1, 321, 64), dtype="u1")
        art[:, :, :, :10] += ((np.arange(642)[:, None] >> np.arange(10)) & 1).reshape(2, 1, 321, 10).astype("u1")
        art[:, :, :, 0] += 3  # force one orientation
        groups = np.zeros(art.shape[:3], int)
        with TemporaryDirectory() as tmp, self.assertRaisesRegex(ValueError, "page overflow"):
            depth.export(Path(tmp), art, groups, np.zeros((7, 16, 3), int), groups.astype(bool), b"")


class Corrections(unittest.TestCase):
    def test_mirrored_ground_budget(self):
        tile = np.arange(64, dtype="u1").reshape(8, 8) % 13+1
        samples = np.stack([tile, tile[:, ::-1], tile[::-1], tile[::-1, ::-1]]).reshape(-1, 64)
        banks = np.repeat(np.arange(16), 3).reshape(1, 16, 3)
        rows = np.zeros(4, int)
        art, _ = woodland.fit(samples, rows, banks, 1)
        np.testing.assert_array_equal(art, samples)
        with self.assertRaises(ValueError):
            woodland.fit(samples, rows, banks, 0)

    def test_tree_edges_reveal_ground_in_the_same_tile(self):
        mask = np.zeros((288, 480), bool)
        pins = np.zeros((36, 60), bool)
        # Crown at the fork and the two trunks along the north path.
        for x, y in [(242, 127), (287, 62), (183, 74)]:
            mask[y, x] = True
        kept = depth.pixels(woodland.coverage(mask, pins))
        self.assertTrue(kept[mask].all())
        for x, y in [(240, 120), (281, 62), (177, 77)]:
            self.assertFalse(kept[y, x])
        self.assertTrue(kept[74, 188])  # root behind the actor
        pins[15, 30] = True
        self.assertTrue(woodland.coverage(mask, pins)[15, 30].all())

    def test_woodland_texture_locks(self):
        samples = np.repeat([[1], [1], [2], [3]], 64, axis=1).astype("u1")
        rows = np.zeros(4, int)
        banks = np.repeat(np.arange(16), 3).reshape(1, 16, 3)
        art, _ = woodland.fit(samples, rows, banks, 1, [0, 1], scenery=True)
        self.assertTrue((art == 1).all())
        with self.assertRaisesRegex(ValueError, "Pinned"):
            woodland.fit(samples, rows, banks, 1, [0, 2], scenery=True)

    def test_grove_detail_spends_only_local_characters(self):
        # One pattern may be traded. Another is also used in a different
        # palette and orientation outside the grove and must stay available.
        art = np.ones((36, 60, 64), dtype="u1")
        rows = np.zeros((36, 60), int)
        banks = np.arange(7*16*3).reshape(7, 16, 3) % 32
        art[0, 0, 0] = art[18, 51, 7] = 2
        rows[0, 0] = 1
        art[21, 51] = 3
        art[20, 50, :20] = 0
        art[20, 51] = 4
        source = np.full_like(art, 5)
        source[18, 51] = 7  # A second detail would exceed the local budget.
        anchors = np.zeros_like(rows, bool)
        anchors[20, 51] = True
        area = woodland.touchups(art.all(axis=2), anchors)
        self.assertFalse(area[20, 50] or area[20, 51] or area[0, 0])
        area &= np.isin(np.indices(area.shape)[1], [50, 51])
        previous, palettes = art.copy(), rows.copy()
        woodland.refine_groves(source, np.zeros_like(rows), art, rows, banks, area)
        np.testing.assert_array_equal(art[21, 51], source[21, 51])
        np.testing.assert_array_equal(art[~area], previous[~area])
        np.testing.assert_array_equal(rows[~area], palettes[~area])
        self.assertFalse((art == 3).any())
        self.assertFalse((art == 7).any())
        self.assertTrue(art[area].all())

    def test_no_free_grove_pattern_keeps_existing_art(self):
        art = np.ones((36, 60, 64), dtype="u1")
        rows = np.zeros((36, 60), int)
        area = woodland.touchups(art.all(axis=2), rows.astype(bool))
        woodland.refine_groves(art+1, rows+1, art, rows, np.zeros((7, 16, 3), int), area)
        self.assertTrue((art == 1).all())
        self.assertFalse(rows.any())

    def test_shadows_cross_tile_boundaries(self):
        empty = np.zeros((36, 60, 64), bool)
        grass = np.full(empty.shape, 4, "u1")
        ground = woodland.shaded_ground(grass, empty)
        np.testing.assert_array_equal(ground, woodland.shaded_ground(grass, empty))
        self.assertTrue(ground.all())
        light = depth.pixels(ground)
        self.assertLess(light[62, 202], light[100, 202])
        self.assertTrue(np.any(np.ptp(ground[7, 24:31], axis=1) > 0))

    def test_stamps_and_trails(self):
        self.assertEqual(woodland.unpack_stamps(bytes([1, 1, 4, 0x46, 2, 0x44, 0x57, 0, 0]))[0].tolist(),
                         [[1025, 0], [0, 17410]])
        with self.assertRaises(ValueError):
            woodland.unpack_stamps(bytes([1, 1, 4, 0x46]))
        points = np.array([[0, 15], [40, 16], [45, 21], [55, 33], [12, 28]], float)
        np.testing.assert_array_equal(woodland.trail_distances(*points.T) < 0, [1, 1, 1, 1, 0])

    def test_editable_round_trip(self):
        art = np.ones((2, 3, 4, 64), "u1")
        art[1] = 0
        groups = np.zeros((2, 3, 4), int)
        priority = np.zeros_like(groups, bool)
        banks = np.zeros((7, 16, 3), int)
        entry = dict(rows=["03456789"]*8, bank=7, front=True)
        fixes = dict(tiles={"1/3/2": entry}, palettes={"7": [[0, 0, 0]]+[[5, 8, 31]]*15})
        memories.retouch(art, groups, banks, fixes, priority)
        self.assertEqual((groups[1, 2, 3], art[1, 2, 3, 2], priority[1, 2, 3]), (6, 4, True))
        with TemporaryDirectory() as tmp:
            out = Path(tmp)/"d40ev5"/"revised"
            out.mkdir(parents=True)
            memories.editable(out, art, groups, banks, priority)
            rebuilt = memories.load(out/"editable.json")["d40ev5"]
            original = (art, groups, banks, priority)
            a, g, b, p = [np.zeros_like(x) for x in original]
            memories.retouch(a, g, b, rebuilt, p)
            for x, y in zip(original, (a, g, b, p)):
                np.testing.assert_array_equal(x, y)
        for bad in (dict(palettes={"1": [[0, 0, 1]]*16}), dict(tiles={"1/4/2": entry}),
                    dict(tiles={"1/3/2": dict(entry, front=1)}), dict(tiles={"1/3/2": dict(entry, bank=0)}),
                    dict(tiles={"0/3/2": dict(bank=1, rows=["00000000"]*8)}), dict(grid=[])):
            with self.assertRaises(ValueError):
                memories.retouch(art, groups, banks, bad, priority)

    def test_repeated_pins(self):
        a = np.ones((12, 64), "u1")
        a[-1] = 2
        b = np.zeros((7, 16, 3), int)
        b[0, 1:3] = [[30, 7, 0], [18, 3, 8]]
        t, _ = memory_fit.reduce_tiles(None, a, np.zeros(12, int), b, (3, 4), list(range(11)), 1)
        self.assertTrue((t == 1).all())
