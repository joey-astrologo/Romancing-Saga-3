"""Private F8 record and task checks."""
import unittest

from tools import field_maps as maps
from tools.cartridge import fixture


class MapDirectory(unittest.TestCase):
    def test_all_maps(self):
        survey = maps.survey(fixture())
        words, records = survey["words"], survey["records"]
        self.assertEqual((len(words), len(records)), (896, 662))
        self.assertEqual(sum(a > b for a, b in zip(words, words[1:])), 50)
        self.assertEqual([survey["totals"][k] for k in ("actors", "gated", "prefixes")],
                         [2701, 1071, 47316])
        self.assertEqual({offset for offset, r in records.items() if r["available"] % 5},
                         {0xB622, 0xB687, 0xE0BF})
        self.assertEqual(words[0x25F]+records[words[0x25F]]["continuation"], 0xC0A4)
        self.assertEqual(words[0x256]+records[words[0x256]]["continuation"], 0xBE80)

    def test_damaged_layout(self):
        rom = bytearray(fixture())
        rom[0x380C00] &= 127
        with self.assertRaisesRegex(ValueError, "Unparsed"):
            maps.survey(rom)
        rom[maps.DIRECTORY:maps.DIRECTORY+2] = bytes(2)
        with self.assertRaisesRegex(ValueError, "boundary"):
            maps.scan(rom)
