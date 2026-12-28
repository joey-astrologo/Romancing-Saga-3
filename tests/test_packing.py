import unittest

from tools.resources.archive import Unit, layout, produce
from tools.resources.packing import Reader, pack_lane, pack_lz, read_lane, read_lz
from tools.resources.runtime import differences, interleave


class Packing(unittest.TestCase):
    def test_lazy_overlap_and_unused(self):
        image = bytes.fromhex("04 00 e1 41 01 0f")
        raw, plan = read_lz(Reader(image))
        self.assertEqual(raw, b"A"*19)
        self.assertEqual(plan, dict(copies=[[1,1,18]], unused=56))
        self.assertEqual(pack_lz(raw,plan), image)
        self.assertEqual(pack_lz(raw), image[:2]+bytes([1])+image[3:])
        self.assertEqual(read_lz(Reader(b"\0\0"))[0], b"")
        for data in [bytes(range(128)), b"abcxabcabcabcx"*9, b"ABCDCBCDABCDD"*4]:
            self.assertEqual(read_lz(Reader(pack_lz(data)))[0], data)

    def test_conditional_and_bad_copies(self):
        carry = bytes.fromhex("0300000000")
        self.assertEqual(read_lz(Reader(carry), prior=b"abc")[0], b"abc")
        for text in ["0300000000","0300000100","010001","030001","02000001","0200"]:
            with self.assertRaises(ValueError):
                read_lz(Reader(bytes.fromhex(text)))
        with self.assertRaises(ValueError):
            pack_lz(b"abcd", dict(copies=[[1,1,3]], unused=0))
        with self.assertRaises(ValueError):
            read_lz(Reader(pack_lz(b"a"*12)), capacity=11)
        with self.assertRaises(ValueError):
            pack_lz(b"12345678", dict(copies=[], unused=1))

    def test_repeat_boundaries(self):
        self.assertEqual(pack_lane(b"AAB"), bytes.fromhex("0141804200"))
        data = b"b"*128+bytes(range(128))
        raw, plan = read_lane(Reader(pack_lane(data)))
        self.assertEqual((raw,plan), (data,[-128,128]))
        self.assertEqual(pack_lane(b"yy",[2]), b"\x81yy\0")
        self.assertEqual(interleave([b"abcdefgh", b"12345678"]*2), b"a1b2c3d4e5f6g7h8"*2)
        for bad in (b"", b"\xffAB", b"\x03", b"\x02A"):
            with self.assertRaises(ValueError):
                read_lane(Reader(bad))
        for invalid in ([-1], [0], [-2], [3], [1]):
            with self.assertRaises(ValueError):
                pack_lane(b"ab",invalid)

    def test_units(self):
        u = Unit("Family",0,65535,65537,dict(n=1),lambda x:bytes((x["n"],0)),("Select",),"5B")
        self.assertEqual(list(layout([u])),[65535,65536])
        image = bytes(65535)+b"\x01\0"
        self.assertEqual(produce(image,[u],{u.key:dict(n=1)})[0][1], b"\x01\0")
        self.assertEqual(differences(image,u,dict(n=2),[65535])[0],[(65535,1,2)])
        for bad in (lambda: layout([u,u]), lambda: u.pack({}), lambda: produce(image,[u],{}),
                    lambda: differences(image,u,dict(n=2),[65536]),
                    lambda: produce(image,[u],{u.key:dict(n=2)})):
            with self.assertRaises(ValueError):
                bad()
