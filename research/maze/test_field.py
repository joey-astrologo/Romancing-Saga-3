"""Synthetic field controls. No private artwork, ROM or emulator needed."""
import unittest

import numpy as np

from tools.field_maps import Reader
from . import board, evidence, pixels


def room(*sizes, exits=()):
    return board.Room(530, b"", b"", [np.zeros(s, dtype="<u2") for s in sizes], exits)


class FieldLab(unittest.TestCase):
    def test_short_plane(self):
        big = (96,128)
        self.assertEqual(evidence.addresses(room(big)), (0x7800,0xd800,0xd800))
        self.assertEqual(evidence.addresses(room(big,(32,32))), (0x7800,0xd800,0xe000))
        with self.assertRaises(ValueError):
            evidence.addresses(room(big,big))

    def test_exit(self):
        r = room((96,128),(32,32),exits=((7,38,885,32,31),))
        pointers = [bytes([0,0,64+i]) for i in range(3)]
        raw = board.descriptor(r, 230, pointers, 29)
        reader = Reader(raw)
        record = reader.record()
        self.assertEqual(record["sources"], [0x400000,0x410000,0x420000])
        self.assertEqual(record["actions"], [16])
        self.assertEqual(raw[reader.pos:],bytes([1,117,3,32,31]))
        with self.assertRaises(ValueError):
            board.descriptor(r,230,pointers,30)

    def test_reject_duplicate_or_unsorted(self):
        a,b = (7,38,885,32,31),(7,39,885,32,31)
        for pair in ((b,a),(a,a)):
            with self.assertRaises(ValueError):
                board.descriptor(room((96,128),exits=pair),230,[bytes(3)]*2,35)

    def test_priority_and_wrap(self):
        background = np.zeros((256,256,3), "u1")
        high = np.zeros((256,256), bool)
        high[18,0] = True
        figure = np.full((224,256,3), 9, "u1")
        mask = np.zeros((224,256),bool)
        mask[5,244:246] = True
        above = np.zeros_like(mask)
        pose = figure, mask, above
        visible, flat, hidden, total = pixels.composite((background, high), (12,13), pose)
        self.assertEqual((hidden,total), (1,2))
        self.assertEqual((visible[5,244,0], visible[5,245,0], flat[5,244,0]), (0,9,9))
        # The platform lifts the body only. A low foot still goes behind the rail.
        above[5,244] = high[18,1] = True
        visible, _, hidden, total = pixels.composite((background, high), (12,13), pose)
        self.assertEqual((visible[5,244,0],visible[5,245,0],hidden,total),(9,0,1,2))
        with self.assertRaises(ValueError):
            pixels.composite((background, high), (12,33), pose)

    def test_unexpected_alias(self):
        for tag in ("alias","aliasDma","exec","visiblePage"):
            with self.assertRaises(ValueError):
                evidence.parse([[tag,"901","402000"]])

    def test_dma_stall(self):
        states = {n:evidence.State(n*357368,evidence.FIELD,530,0,0,0,0,0,0,0,0,15,0,0,0)
                  for n in [900,901]}
        events = dict(hdma=[], dma=[(900,225,100,1000,0xff032d,6,4,544,0x7ead00,0,128)],
                      rti=[(900,231,100,9100,500,15)],resume=[(900,229,0,5500,0xff032d)])
        self.assertEqual(evidence.timing(states,events)["peak"],544)
        events["resume"] = [(900,225,100,1000,0xff032d)]
        with self.assertRaises(ValueError):
            evidence.timing(states,events)
