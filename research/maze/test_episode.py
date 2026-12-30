"""In-memory checks for the campaign. No emulator, ROM or reference database."""
import unittest
from struct import pack
from unittest.mock import patch

from . import dialogue,episode,starts,strips


def plane(*cells):
    body = bytearray()
    for x,y,a,b in cells:
        body.extend((x,y))
        if a&3==3:
            body.extend((43,0))
        body.extend((a,b))
    return pack("<BHH",0x44,256,5+len(body))+body


class Packing(unittest.TestCase):
    def test_ends(self):
        for cells in ([],[(127,127,1,1)],[(x,127,1+x%3,x) for x in range(128)]):
            data = plane(*cells)
            self.assertEqual(strips.decode(strips.encode(data)),data)

    def test_mixed_and_gap(self):
        data = plane((0,7,2,42),(1,7,3,98),(3,7,1,23),(4,8,3,33))
        out = strips.encode(data)
        self.assertEqual(out[5:8],bytes([128,7,2]))
        self.assertLess(len(out),len(data))
        self.assertEqual(strips.decode(out),data)

    def test_bounds(self):
        data = strips.encode(plane((126,0,1,1),(127,0,3,0)))
        for bad in (data[:4],data[:-1],data[:5]+bytes([255])+data[6:],
                    data[:7]+bytes([1])+data[8:],data[:8]+bytes([0])+data[9:],
                    data[:3]+bytes([22,0])+data[5:]):
            with self.assertRaises(ValueError):
                strips.decode(bad)
        for extent in ((0,256),(15,15),(65535,65536)):
            with self.assertRaises(ValueError):
                strips.tail(*extent,42)


class Branches(unittest.TestCase):
    def test_unique_readings(self):
        vm = episode.Script()
        vm.versions("name",lambda i:bytes((i%2,46)))
        self.assertEqual(vm.blocks["name"][2:],bytes([2,3])*4)
        with self.assertRaises(ValueError):
            vm.add("end",b"e")
        with self.assertRaises(ValueError):
            vm.write(None)

    def test_names(self):
        with patch.object(dialogue,"catalog",return_value={0:"[*male]M[*endmale][*female]F[*endfemale]",
                                                        1:"[*unexpected]"}):
            self.assertEqual("".join(dialogue.variant(0,i) for i in range(8)),"MFFMMMFF")
            with self.assertRaises(ValueError):
                dialogue.variant(1)

    def test_starts(self):
        vm = episode.Script()
        vm.ref("wish")
        vm.ref("sphinx")
        cases = starts.cases(vm)
        self.assertEqual(len(cases),15)
        self.assertEqual({s.role for s in cases.values()},{"member","lead","away"})
        for s in cases.values():
            self.assertIn(s.number,(144,896,901))
            self.assertLess(s.flags,128)
            self.assertLessEqual(s.voices,12)
            if s.flags & episode.RELAY:
                self.assertTrue(s.flags & episode.VICTORY)
        self.assertEqual(starts.VOICES-starts.PROGRESS,episode.FRAG-episode.FLAGS)
