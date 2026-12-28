import unittest
from tools.cartridge import fixture
from tools import spc
from tools.resources import audio


class Driver(unittest.TestCase):
    def test_flow(self):
        data = bytearray(spc.program(fixture()))
        commands = spc.walk(data)
        self.assertEqual(len(commands),3351)
        for p in spc.INTERIOR:
            self.assertEqual(commands[p].end,commands[p-1].end)
        data[0xAA0:0xAA2] = bytes(2)
        with self.assertRaises(ValueError):
            spc.walk(data)

    def test_blocks(self):
        image = fixture()
        rows = audio.inventory(image)
        self.assertEqual(len(rows),183)
        self.assertEqual(sum(r.get("extra_reads",0) for r in rows),190)
        for u in audio.extract(image):
            self.assertEqual(u.pack(u.fields),image[u.start:u.end])
        for p in (0x60010,0x60CE4,0x62A2A,0x64AED,0x6AA6B):
            bad = bytearray(image)
            bad[p] ^= 1
            with self.assertRaises(ValueError):
                list(audio.extract(bad))
