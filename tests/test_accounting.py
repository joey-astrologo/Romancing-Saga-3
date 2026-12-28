"""False progress, duplicate claims and missing private provenance must fail."""
import unittest

from tools.cartridge import SHA256, Span, bus
from tools.resources.accounting import exceptions, summarize


class Accounting(unittest.TestCase):
    def review(self, data, status, key="example", extra=(), blocks=None, decoded=None, size=None):
        rule = dict(status=status, evidence="bounded by table", next="observe access")
        row = [bus(0), size or len(data), key, *extra]
        review = dict(rom=SHA256, intervals=[row], rules={key:rule})
        return exceptions(data, [Span(0,len(data),"opaque","gap","opaque.asm")], review,
                          blocks or {}, decoded or {})

    def test_repeat_is_not_padding(self):
        self.assertEqual(self.review(b"\xff","uniform")["uniform"]["bytes"], 1)
        for data, status in ((b"\xff","open"), (b"\xff","padding"), (b"\xfe","uniform")):
            with self.assertRaises(ValueError):
                self.review(data,status)

    def test_stale_boundary(self):
        with self.assertRaises(ValueError):
            self.review(b"ab","open",size=3)

    def test_candidates_need_boundaries(self):
        with self.assertRaises(ValueError):
            self.review(b"ab","decoded",decoded={bus(0):(3,1)})
        with self.assertRaises(ValueError):
            self.review(b"ab","open",decoded={bus(0):(2,1)})

    def test_private_provenance(self):
        for blocks in ({}, {"A":(1,2)}, {"A":(0,3)}):
            with self.assertRaises(ValueError):
                self.review(b"ab","private","audio",["A"],blocks)
        self.assertEqual(self.review(b"ab","private","audio",["A"],{"A":(0,2)})["private"]["bytes"],2)

    def test_distinct_consumers_and_views(self):
        f = dict(records=2, stored=10, fields=["x"], documented=[], readers=["shared","unique"],
                 observed=["shared"], edits=[])
        result = summarize([f, dict(f,stored=0,edits=["view/1"])])
        self.assertEqual(list(result.values()),[2,10,2,2,0,2,1,1])
