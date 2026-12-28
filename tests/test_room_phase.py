"""Synthetic animation windows and independent region rendering."""
import unittest

from tools import menu_phase as room
from tools.review import core_checks, cores


class Light(unittest.TestCase):
    def setUp(self):
        self.shapes = [list(range(15)), [1,*range(6,20)]]

    def panel(self,index,level):
        cells = [bytes(3)]*42
        a,b,c = room.convert(level)
        for p,color in zip(self.shapes[index],[a]*12+[b,c,c]):
            cells[p] = color
        return b"".join(cells)

    def series(self):
        rows = []
        for t in range(37):
            level = 12+abs(t%16-8)
            colors = [r+g*32+b*1024 for r,g,b in room.colors(level)]
            patch = self.panel((t//7)%2,level)
            rows.append((t,"light",*colors,int.from_bytes(patch,"big")))
        frame = bytearray(256*239*3)
        for i,p in enumerate(room.AREA):
            frame[p:p+3] = patch[3*i:3*i+3]
        def ref(index,k):
            return room.render(frame,self.panel(index,k))
        pins = dict(navigation=dict(field=[ref(0,18),ref(0,17)]),
                    sale=dict(field=[ref(1,16)]), inventory=dict(field=[ref(1,14)]))
        return rows,frame,pins

    def test_cycle(self):
        rows,frame,pins = self.series()
        self.assertEqual(room.verify(rows,frame,37,pins)["displayed"],16)
        for p in (0,room.AREA[4],room.AREA[10]):
            bad = frame.copy()
            bad[p] ^= 1
            with self.assertRaises(ValueError):
                room.verify(rows,bad,37,pins)

    def test_unexpected_state(self):
        rows,frame,pins = self.series()
        with self.assertRaises(ValueError):
            room.verify(rows[1:],frame,37,pins)
        for index in range(2,6):
            bad = list(rows[8])
            bad[index] ^= 1
            with self.assertRaises(ValueError):
                room.verify(rows[:8]+[tuple(bad)]+rows[9:],frame,37,pins)
        pins["inventory"]["field"][0] = "stale"
        with self.assertRaises(ValueError):
            room.verify(rows,frame,37,pins)


class Video(unittest.TestCase):
    def test_planar(self):
        m,p = core_checks.pal_video(b"\x80\x40"+bytes(1534),bytes([0,0,31,0,224,3,0,0]))
        self.assertEqual(len(m),2048)
        self.assertEqual(m[0x252:0x256],bytes([0,0,1,0]))
        start = 3*(256*71+72)
        self.assertEqual(p[start:start+6],bytes([31,0,0,0,31,0]))
        with self.assertRaises(ValueError):
            core_checks.pal_video(bytes(1535),bytes(8))

    def test_stride(self):
        row = b"\x00\xf8"*256+b"\xff\xff"
        data = dict(frames={"1":[256,224,514,2]},video={1:row*224})
        self.assertEqual(cores.pixels(data,1),bytes([31,0,0])*(256*224))
        data["video"][1] = row*223
        with self.assertRaises(ValueError):
            cores.pixels(data,1)
