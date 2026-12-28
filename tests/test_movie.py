import unittest

from tools.resources import captions, cinema, staff, tracks
from tools.resources.packing import Reader
from tools.resources.records import decode, encode


class Movie(unittest.TestCase):
    def verify(self,schema,raw):
        data = decode(schema,Reader(raw))
        self.assertEqual(encode(schema,data),raw)
        with self.assertRaises(ValueError):
            decode(schema,Reader(raw[:-1]))
        return data

    def test_delta(self):
        raw = bytes.fromhex("01ff03aa81ffff")
        frame = self.verify(cinema.frame,raw)
        self.assertEqual(cinema.pack_frame(frame),raw)
        scratch = bytearray(2048)
        cinema.apply(scratch,frame)
        self.assertEqual(scratch[-2:],raw[3:5])
        for bad in ("000000ffff","0100040000ffff","0100000000ff"):
            with self.assertRaises(ValueError):
                decode(cinema.frame,Reader(bytes.fromhex(bad)))
        frame["runs"][0]["tiles"][0]["tile"] = 1023
        frame["runs"][0]["tiles"][0]["palette"] = 7
        frame["runs"][0]["tiles"][0]["priority"] = 1
        frame["runs"][0]["tiles"][0]["flip_x"] = 1
        with self.assertRaises(ValueError):
            cinema.pack_frame(frame)

    def test_overlay(self):
        from tools.resources.packing import read_lane
        source = bytes(i//1024 for i in range(4096))
        rows = cinema.overlay_rows(source)
        self.assertEqual(rows["rows"][33][0],2)
        self.assertEqual(read_lane(Reader(cinema.overlay(rows)))[0],source)
        with self.assertRaises(ValueError):
            cinema.overlay_rows(source[1:])
        self.verify(cinema.points,bytes(36)+bytes([255]))
        self.verify(cinema.particle,bytes(3))
        self.verify(cinema.streaks,bytes(range(40)))
        with self.assertRaises(ValueError):
            decode(cinema.streaks,Reader(bytes(40)))

    def test_captions(self):
        self.verify(captions.shot,bytes(8))
        self.verify(captions.group,bytes([1])+bytes(11))
        self.verify(captions.patch,bytes([1,1])+bytes(4))
        self.verify(captions.stamp,bytes(4)+bytes([2,2,1,1,0,0]))
        for fn,raw in ((captions.shot,bytes([2])+bytes(7)),(captions.group,bytes(12)),
                       (captions.patch,bytes([1,1,0,0,1,0])),(captions.stamp,bytes(8))):
            with self.assertRaises(ValueError):
                decode(fn,Reader(raw))
        schema = lambda r:captions.instruction(r,1,[None,("Start","Start",3,3)])
        data = self.verify(schema,bytes([1,16,0]))
        self.assertTrue(data["yields"])
        with self.assertRaises(ValueError):
            encode(schema,dict(data,advance=False))

    def test_credits(self):
        self.verify(staff.demo,bytes(20))
        self.verify(staff.action,bytes([2,3,255,255,255,255,1])+bytes(7))
        self.verify(staff.transfer,bytes([2])+bytes(5))
        self.verify(staff.position,bytes([27,31]))
        self.assertEqual(staff.pack_card(dict(strings=[2,1]),2),bytes([2,1,255]))
        for fn,raw in ((staff.demo,bytes(10)+bytes([255])*10),(staff.action,bytes(14)),
                       (staff.transfer,bytes(6)),(staff.position,bytes([28,0]))):
            with self.assertRaises(ValueError):
                decode(fn,Reader(raw))

    def test_battle_tracks(self):
        for stride in (4,5):
            self.verify(lambda r:tracks.header(r,0,stride),bytes([1])+bytes(stride))
        self.verify(lambda r:tracks.header(r,0x2AC226,4),bytes([2])+bytes(4))
        with self.assertRaises(ValueError):
            decode(lambda r:tracks.header(r,0,5),Reader(bytes([1,0,0,0,0,5])))
        with self.assertRaises(ValueError):
            tracks.discover(bytes(0x26D000),[])
