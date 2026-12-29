"""Independent ROM-free journal, inheritance and refusal controls."""
import unittest

from enhanced import rules
from enhanced.tests import journal
from enhanced.tests.media import (ERASED, packet, page, replace, seal)


def record(i=0,g=0,plus=False):
    r = bytearray(4096)
    b = bytearray(2730)
    b[2] = 7
    b[0x110] = 1
    b[0x121:0x161] = b"\xff\0"*32
    for p in (*range(43,248,41),*range(0x2e3,0x6d3,48)):
        b[p] = 255
    for n in range(33):
        r[2788+32*n] = n
    return packet(r,i,g,plus,b)


class Cycle(unittest.TestCase):
    def test_boundaries(self):
        a = record(0,65535)
        b = record()
        s = replace(replace(ERASED,0,a),0,b,1)
        self.assertEqual(journal.select(s),{0:b})
        self.assertEqual(journal.select(replace(s,0,record(g=1)))[0],record(g=1))
        for g in (0,2,32768):
            with self.assertRaises(ValueError):
                journal.select(replace(s,0,record(g=g)))
        for length in (8192,16384,32767,32769):
            with self.assertRaises(ValueError):
                journal.select(bytes(length))
        self.assertEqual(journal.select(ERASED),{})

    def test_any_slot(self):
        for src in range(3):
            for dst in range(3):
                for side in (0,1):
                    board = ERASED
                    for i in range(3):
                        board = replace(board,i,record(i,65535),side)
                        board = replace(board,i,record(i,65534),1-side)
                    data = packet(journal.select(board)[src],dst,0,True)
                    changed = replace(board,dst,data,1-side)
                    self.assertEqual(journal.select(changed)[dst],data)
                    self.assertEqual(page(changed,dst,side),page(board,dst,side))
                    self.assertEqual(journal.select(replace(ERASED,dst,data,1-side)),{dst:data})
                    for i in set(range(3))-{dst}:
                        self.assertEqual(journal.select(board)[i],journal.select(changed)[i])

    def test_sealed_rejections(self):
        for p,v in ((0,0),(4,0),(5,255),(6,2),(7,3),(21,32),(28,1),(4090,1),
                    (58,5),(2788,99),(2789,2),(2790,51),(0xf04,2),(0xf24,1)):
            raw = bytearray(record())
            raw[p] = v
            with self.subTest(p=p), self.assertRaises(ValueError):
                journal.select(replace(ERASED,0,seal(raw) if p<4090 else raw))

    def test_packing(self):
        ids = [i for i in range(256) if rules.cap(i)]
        self.assertEqual(len(ids),227)
        for i in ids:
            self.assertEqual(rules.cap(i),9 if 8<=i<=223 or 246<=i<=249 else 99)
        self.assertEqual(rules.equipment(0),1)
        self.assertEqual(rules.equipment(0x42),0x43)
        self.assertEqual(rules.equipment(0xbf),0)
        self.assertEqual(rules.equipment(0xff),0)
        self.assertEqual([rules.canonical(i) for i in (16,22,26,32,33,40,41,255)],
                         [16,22,26,9,18,18,255,255])

    def test_prefixes(self):
        # An interrupted byte stream always has an invalid marker. The
        # complete unaffected copies and previous board stay byte-identical.
        total = 0
        for i in range(3):
            other = (i+1)%3
            base = record(other)
            child = record(i,65535,True)
            current = record(i,0,True)
            board = replace(ERASED,other,base)
            newer = replace(board,i,child)
            backup = replace(newer,i,current,1)
            for before,side,row in ((board,0,child),(newer,1,current),(backup,0,record(i,1,True))):
                old = page(before,i,side)
                for n in range(4098):
                    if n in (0,4097):
                        view = old if not n else row
                    else:
                        view = row[:n-1]+old[n-1:4095]+b"\0"
                    updated = replace(before,i,view,side)
                    self.assertEqual(page(updated,other),base)
                    self.assertEqual(page(updated,i,1-side),page(before,i,1-side))
                    if 0<n<4097:
                        with self.assertRaises(ValueError):
                            journal.select(updated)
                    else:
                        self.assertEqual(journal.select(updated).get(i),row if n else journal.select(before).get(i))
                    total += 1
        self.assertEqual(total,36882)
