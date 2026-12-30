"""Synthetic C1 image records and independent tile words. No cartridge needed."""
import unittest

from . import formations


def sample(positions):
    bounds,sprites,mapped,tiles = map(bytearray,(45,180,180,1024))
    for i,(left,top,block) in enumerate(positions):
        bounds[i*9:i*9+9] = bytes((1,i,0,top*2,left*2,top*2+3,left*2+3,4,4))
        p = i*36
        sprites[p] = 0x90
        sprites[p+3:p+7] = bytes((1,1,left,top))
        sprites[p+13] = 5
        sprites[p+15] = block
        mapped[p:p+36] = sprites[p:p+36]
        mapped[p] = 0xa0
        for dy in range(2):
            for dx in range(2):
                a = 64*(top+dy)+2*(left+dx)
                value = 0x3440+64*(block//4)+4*(block%4)+32*dy+2*dx
                tiles[a:a+2] = value.to_bytes(2,"little")
    return list(range(len(positions))),bounds,sprites,mapped,tiles


class FormationReview(unittest.TestCase):
    def test_adjacent(self):
        row = formations.inspect(*sample([(0,0,0),(2,0,19)]))
        self.assertEqual(row["issues"],[])
        self.assertEqual(row["verified_cells"],8)

    def test_overlap(self):
        row = formations.inspect(*sample([(1,1,1),(2,2,2)]))
        self.assertEqual(row["conflicts"],[[0,1,2,2]])
        self.assertEqual(row["issues"],["overlap"])

    def test_first_invalid_block(self):
        row = formations.inspect(*sample([(1,1,20)]))
        self.assertEqual(row["issues"],["pool"])
        self.assertEqual(row["invalid"],[20])

    def test_wrapped_position(self):
        row = formations.inspect(*sample([(126,4,0)]))
        self.assertEqual(row["issues"],["outside"])

    def test_wrong_phase_or_map(self):
        for idx in (2,3,4):
            data = sample([(0,0,0)])
            data[idx][0] ^= 0x10
            with self.assertRaises(ValueError):
                formations.inspect(*data)

    def test_duplicate_art_cost(self):
        rom = bytes(0x26e400)+bytes([0x32,0x32,0x32])
        self.assertEqual(formations.footprint(rom,[0,1,2,2]),dict(blocks=24,distinct_blocks=18))
