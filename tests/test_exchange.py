"""Synthetic cartridge and video-memory records. No ROM, cores or global configuration."""
from random import Random
import struct
import unittest

from tools import persistence as saves
from tools.review import exchange as ex, platforms as systems


class Exchange(unittest.TestCase):
    def test_slot_layout(self):
        image = bytearray(0x5F327)
        with self.assertRaises(ValueError):
            ex.layout(image)
        struct.pack_into("<HHH",image,0x5F321,0,2730,5460)
        by_offset = ex.layout(image)
        self.assertEqual([by_offset[i] for i in (0x6DB,0x6EE,0xAA4)],[(0xFA49,1)]*2+[(0xFDFF,1)])
        self.assertEqual(len(by_offset),0xAA5-248)
        self.assertEqual(by_offset[0x1E5],(0xF45A,2))
        self.assertNotIn((0xF30D,1),by_offset.values())

    def test_group_carries_and_last_bytes(self):
        rng = Random(216)
        for i in range(3):
            for slot in (bytes([255])*2730,bytes(2730),rng.randbytes(2730)):
                self.assertEqual(ex.independent(slot,i),saves.checksum(slot,i))
        for size,i in ((2730,3),(2729,0),(2731,1),(2730,-1)):
            with self.assertRaises(ValueError):
                ex.independent(bytes(size),i)
        raw = bytes(5462)+b"\x03"+bytes(2729)
        changed = ex.variant(raw)
        slot = ex.stored(changed,2)
        self.assertEqual((slot[0x122],slot[0x6DB],slot[0x6EE]),(1,0,4))
        for k in range(1,6):
            altered = bytearray(changed)
            altered[-k] ^= 16
            with self.assertRaises(ValueError):
                ex.stored(altered,2)

    def test_actor_delta_is_bounded(self):
        original = bytes(2730)
        for k in (42,0x110,0x7A5,0x7BD,0x7BD+19,0xAA5):
            changed = bytearray(2730)
            changed[k]=1
            with self.assertRaises(ValueError):
                ex.delta(original,changed)
        changed = bytearray(2730)
        changed[0x7BD+3]=1
        self.assertEqual(ex.delta(original,changed),[[1,3,0,1]])

    def test_video_residue_and_visible_rows(self):
        src = bytes(768*7)+bytes([255])*768*224+bytes(768*8)
        self.assertEqual(systems.visible(src),bytes([31])*768*224)
        with self.assertRaises(ValueError):
            systems.visible(src,1)
        initial = bytes(65536)
        with self.assertRaises(ValueError):
            systems.visible(initial)
        for f,n in [(480,16384),(1280,11264)]:
            self.assertEqual(systems.video_pages(f,initial,initial,initial,initial),n)
            for i in (0,0x4800,0x7C00,65535):
                altered = bytearray(initial)
                altered[i] = 1
                with self.assertRaises(ValueError):
                    systems.video_pages(f,initial,altered,initial,initial)

    def test_input_schedule(self):
        keys = systems.buttons(7,7800,9880)
        self.assertEqual([keys[k] for k in (300,330,435,600,7860,8160,8490,9140,9510)],
                         ["down","a","down","start","select","a","right","down","down"])
        self.assertNotIn(304,keys)
        self.assertTrue(max(keys)<9880)
