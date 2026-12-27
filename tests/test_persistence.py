import unittest

from tools import persistence as p


class Slots(unittest.TestCase):
    def test_group_carry(self):
        slot = bytearray(p.SIZE)
        slot[2:4] = b"\xff\xff"
        self.assertEqual(p.checksum(slot, 0), 1)
        slot[2:4] = b"\0\0"
        slot[8:10] = b"\xff\xff"
        self.assertEqual(p.checksum(slot, 0), 0)

    def test_number_and_tail(self):
        slot = bytearray(p.SIZE)
        slot[0] = 2
        self.assertTrue(p.valid(slot, 1))
        self.assertFalse(p.valid(slot, 0))
        slot[-1] = 1
        self.assertFalse(p.valid(slot, 1))
        for index in range(3):
            self.assertFalse(p.valid(p.get_slot(p.BLANK, index), index))
        with self.assertRaises(ValueError):
            p.get_slot(p.BLANK, 3)
        with self.assertRaises(ValueError):
            p.checksum(slot[:-1], 0)

    def test_inactive_reserve(self):
        work = bytearray(3584)
        work[0x951] = 7
        work[0x981] = 9
        for n in range(1, 6):
            work[0x319] = n
            raw = p.packed(work, b"abcde")
            self.assertEqual(raw[41*n], 7)
            if n < 5:
                self.assertEqual(raw[41*n+41], 9)
            self.assertEqual(raw[-5:], b"abcde")

    def test_field_compression(self):
        work = bytearray(3584)
        work[0x372:0x374] = b"\x95\x86"
        work[0xA49] = 19
        work[0x319] = 1
        raw = p.packed(work, bytes(5))
        self.assertEqual(raw[246+113], 0x65)
        self.assertEqual(raw.count(19), 2)
        work[0x30D] = 17
        self.assertEqual(p.packed(work, bytes(5)), raw)

    def test_bad_media(self):
        data = bytes(8192)
        cases = dict(p.readers(data))
        self.assertEqual(cases["first"], data)
        self.assertEqual(cases["tail"][:2731], data[:2731])
        self.assertEqual(cases["tail"][2731], 1)
        self.assertEqual(p.get_slot(cases["empty"], 1), bytes([255])*2730)
