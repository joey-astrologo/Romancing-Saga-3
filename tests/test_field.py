"""Negative controls for the map loader and actor movement."""
import unittest

from tools import field, field_maps as maps


class Decoder(unittest.TestCase):
    def test_limits_and_underflow(self):
        self.assertEqual(maps.bounds([0, 0, 34, 31]), (128, 136, 120, 136, 0x04021E20, 1))
        self.assertEqual(maps.bounds([1, 3, 16, 32]), (152, 144, 152, 65528, 0x07031F0E, 0))
        self.assertEqual(field.camera(655, 8), (152, 65408))

    def test_flag_pair(self):
        self.assertTrue(maps.flags_match((2, 0x13), 0x30))
        self.assertTrue(maps.flags_match((3, 0x13), 0x01))
        self.assertFalse(maps.flags_match((2, 0x13), 0x41))
        self.assertFalse(maps.flags_match((3, 0x31), 0x22))

    def test_actor_template(self):
        records = list(maps.Reader(bytes([17, 1, 2, 3, 8, 7, 64, 128])).actors())
        self.assertEqual([r["offset"] for r in records], [0, 4, 6])
        self.assertEqual(records[0]["fields"], [None, None, 1, 2, 3]+[None]*5)
        self.assertEqual(records[1]["fields"][5], 7)
        self.assertIsNone(records[2]["fields"][5])
        self.assertEqual(records[2]["fields"], records[0]["fields"])

    def test_truncations(self):
        for data in (b"", b"\x3f", b"\x08\x01", b"\x10\x01\x02"):
            with self.assertRaises(ValueError):
                list(maps.Reader(data).actors())
        record = b"\x80"+bytes(17)+b"\xff"
        self.assertEqual(maps.Reader(record).record()["continuation"], len(record))
        for n in range(len(record)):
            with self.assertRaises(ValueError):
                maps.Reader(record[:n]).record()
        with self.assertRaises(ValueError):
            maps.Reader(bytes(19)).record()

    def test_spawn_rejection(self):
        attempt = (1, "spawn", 0xC04A79, 64, 0x81330000000000000000, 0, 2)
        actors = [dict(fields=[129, 51]+[None]*8, mask=64)]
        self.assertEqual(maps.verify_actors(actors, [attempt]), 0)
        with self.assertRaises(ValueError):
            maps.verify_actors(actors, [attempt[:-1]+(3,)])
        with self.assertRaises(ValueError):
            maps.verify_actors(actors, [attempt[:3]+(128,)+attempt[4:]])


class Movement(unittest.TestCase):
    def test_rotate_and_wrap(self):
        self.assertEqual(field.axis(0, 65535, 1, 512), (511, 128))
        self.assertEqual(field.axis(511, 2, 255, 512), (1, 255))
        self.assertEqual(field.axis(50, 2, 170, 512), (50, 85))
        self.assertEqual(field.axis(0, 65535-512, 1, 512), (65023, 128))
        with self.assertRaises(ValueError):
            field.axis(0, 1, 256, 32)

    def test_step_divergence(self):
        row = (1, "step", 0xC07132, 0, 8, 7, 1, 0, 1, 1, 512, 512, 7)
        with self.assertRaisesRegex(ValueError, "deltas"):
            field.motion([row, (1, "step", 0xC0719B)+row[3:]], b"")
        with self.assertRaisesRegex(ValueError, "task dispatch"):
            field.motion([(1, "task", 0x7022, 136, 0, 68, 0)], b"")

    def test_contact_divergence(self):
        with self.assertRaisesRegex(ValueError, "intersection"):
            field.collision("wall", [(1, "mask", 0, 0x7F0000, 3, 0, 0),
                                     (1, "hit", 1)], bytes(0x210006))


class FieldTables(unittest.TestCase):
    def test_shared_programs_and_bounds(self):
        from tools.field_tables import sequences
        stream = bytes((3, 2, 128, 5, 128))
        self.assertEqual(sequences([0, 3, 0], stream), [[3, 2], [5], [3, 2]])
        for starts in ([], [1], [0, 2], [0, 4], [0, 5], [0], [-1, 0, 3]):
            with self.assertRaises(ValueError):
                sequences(starts, stream)
        for data in (stream[:-1], stream[:-1]+b"\x81", bytes((12, 128)), b"\x80"):
            with self.assertRaises(ValueError):
                sequences([0], data)

    def test_discrete_arc(self):
        from tools.field_tables import arcs
        steps = [3, 2, -2, -3]
        arcs([0, 3, 5, 3, 0], steps)
        for height in ([0, 3, 4, 3, 0], [0, 3, 5, 3], [1, 4, 6, 4, 1]):
            with self.assertRaises(ValueError):
                arcs(height, steps)

    def test_heading_scale(self):
        from tools.field_tables import inspect
        import struct
        image = bytearray(0x632E)
        image[0x632A:] = bytes.fromhex("BF F2 65 FF")
        unit = [0, -1, 0, 1, -1, 0, 1, 0]+[-1, -1, -1, 1, 1, 1, 1, -1]*3
        raw = struct.pack("<128h", *(v*k for k in (1, 1, 2, 4) for v in unit))
        def check(data):
            return inspect("PaceDeltas", image, {0x632A: 4}, data)
        self.assertEqual(check(raw)[-1], (4, -4))
        with self.assertRaises(ValueError):
            check(raw[:-2]+bytes(2))
        image[0x632B] -= 2
        with self.assertRaises(ValueError):
            check(raw)


class TitleRows(unittest.TestCase):
    def test_row_contract(self):
        from tools.legend_tables import rows
        tiles = list(range(0x960, 0x976))
        self.assertEqual(rows(0x650B, 0x6521, 22, tiles), [tiles[:11], tiles[11:]])
        for offset, size, data in [(1, 22, tiles), (0, 11, tiles), (0, 22, tiles[:-1]),
                                   (0, 22, [0x961]+tiles[1:])]:
            with self.assertRaises(ValueError):
                rows(0x650B, 0x6521+offset, size, data)

    def test_first_tile_ownership(self):
        from pathlib import Path
        from tools.cartridge import ledger
        owner, = [s for s in ledger(Path("analysis/ownership.json")) if s.start <= 0x3F650B < s.end]
        self.assertEqual((owner.name, owner.kind, owner.start, owner.end),
                         ("TitleExtraRows", "table", 0x3F650B, 0x3F6537))


class TimedJobs(unittest.TestCase):
    def test_sparse_and_shared(self):
        from tools.tables import timed_jobs
        data = bytes((0xF8, 0x82, 3, 4, 7, 255, 0x40, 5, 2, 255))
        jobs = timed_jobs([0, 31, 31, 35], [10, 11, 11, 16], data, 10)
        self.assertEqual(jobs[0], dict(setup=0xF8))
        self.assertEqual(jobs[1], jobs[2])
        self.assertEqual([j["sequence"] for j in jobs[1:]], [14, 14, 17])
        for h, p, d in [([31, 31, 35], [10, 11, 16], data), ([0, 0, 35], [10, 11, 16], data),
                        ([0, 31, 35], [10, 11, 16], data[:-1]), ([0, 31, 35], [10, 11, 15], data),
                        ([0, 31, 35], [10, 11, 20], data), ([0, 31], [10, 11, 16], data)]:
            with self.assertRaises(ValueError):
                timed_jobs(h, p, d, 10)

    def test_suppressed_vector(self):
        from unittest.mock import patch
        from tools import bindings, tables
        with patch.dict(tables.LAYOUTS, {"TimedJobHandlers": (0, 2, 4, 124, 0, "bank-local jumps")},
                        clear=True):
            words = list(bindings.vectors(bytes([0, 0, 6, 0])))
            self.assertEqual(words, [(2, 0xC00006, "TimedJobHandlers")])
