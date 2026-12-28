import json
import unittest

from tools.cartridge import fixture
from tools.resources import archive, font, text


class JapaneseRev1(unittest.TestCase):
    def test_all_messages(self):
        image = fixture()
        units = [*font.extract(image),*text.extract(image)]
        rows = json.loads(archive.serialize(units))
        blocks = archive.produce(image,units,rows)
        self.assertEqual((len(blocks),sum(len(b) for u,b in blocks)), (3400,82273))
        for first,p,n in ((31,0x585C9,70),(34,0x5862C,81)):
            keys = image[p:p+99]
            chars = "".join(rows[f"MenuStrings/{j:04X}"]["tokens"][0] for j in range(first,first+3))
            self.assertEqual(len(text.encode_text(chars)),81)
            self.assertEqual(set(keys),set(range(n))|{255})
            self.assertEqual(len(set(chars[:n])),n)
        bad = bytearray(image)
        bad[0x3DB002:0x3DB004] = b"\xff\xff"
        with self.assertRaises(ValueError):
            list(text.pools(bad))
