import unittest

from tools.resources import background as bg, colors, timed
from tools.resources.packing import Reader, pack_lane
from tools.resources.probe import harness


class Graphics(unittest.TestCase):
    def test_field_plane_spill(self):
        data = pack_lane(bytes(1024))*3+pack_lane(bytes(1027))
        page = bg.read_page(Reader(data))
        self.assertEqual(page['spill'],[[],[],[],[0,0,0]])
        self.assertEqual(bg.pack_page(page,page['spill']),data)
        for case in [pack_lane(bytes(1023))*4,pack_lane(bytes(1028))*4,data[:-1]]:
            with self.assertRaises(ValueError):
                bg.read_page(Reader(case))
        with self.assertRaises(ValueError):
            bg.pack_page(page,[[]]*4)

    def test_third_layer(self):
        data = (bytes((127,255,0))*8)+b"\0"
        page = bg.third_plane(Reader(data))
        self.assertEqual(page['tiles'][0][0],"11111111")
        self.assertEqual(bg.pack_third(page),data)
        for case in [data[:6]+b"\0",data[:-2],data[:-1]+data]:
            with self.assertRaises(ValueError):
                bg.third_plane(Reader(case))

    def test_backdrop_dictionary(self):
        data = (bg.pack_runs([3]*1024,6)+bg.pack_runs([1]*1024,6)+bg.pack_runs([1]*1024,7)+
                bytes(256)+bytes(range(4)))
        fields = bg.backdrop(Reader(data))
        cell = fields['rows'][7][11]
        self.assertEqual(cell,dict(tile=259,h=True,v=True,palette=3))
        self.assertEqual(bg.pack_map(fields),data)
        for k,v in [('tile',512),('palette',6),('h',2)]:
            old,cell[k] = cell[k],v
            with self.assertRaises(ValueError):
                bg.pack_map(fields)
            cell[k] = old
        for bad in (data[:-1],b"\x3f"*17):
            with self.assertRaises(ValueError):
                bg.backdrop(Reader(bad))

    def test_directories(self):
        self.assertEqual(bg.pack_directory(dict(targets=[0xE20020]),[0xE20020],0xE20020,2),bytes(2))
        with self.assertRaises(ValueError):
            bg.pack_directory(dict(targets=[5]),[4],0,2)
        with self.assertRaises(ValueError):
            bg.pack_sets(dict(pages=[224]*5))

    def test_colors(self):
        data = b"\x1F\x7C\xE0\x03"
        fields = colors.colors(data)
        self.assertEqual(fields["rgb5"],[[31,0,31],[0,31,0]])
        self.assertEqual(colors.pack_colors(fields,2),data)
        self.assertEqual(colors.field_rows(2,dict(indices=[223]*7)),[735]*7)
        for layout in (2,3):
            with self.assertRaises(ValueError):
                colors.field_rows(layout,dict(indices=[224]*7))
        for bad in [b"\xff\xff",b"\xff",bytes(4)]:
            with self.assertRaises(ValueError):
                colors.pack_colors(colors.colors(bad),1)

    def test_timed_jobs(self):
        for data in ["f9","01 00 08 00 ff","40 01 04 ff","81 0c 06 ff",
                     "c1 09 06 80 01 00 05 fe 03 ff"]:
            raw = bytes.fromhex(data)
            self.assertEqual(timed.pack(timed.parse(Reader(raw))),raw)
        for data in ["00 08 01 ff","81 10 02 ff","01 00 08 01 ff","c1 00 08 80 01 ff"]:
            with self.assertRaises(ValueError):
                timed.pack(timed.parse(Reader(bytes.fromhex(data))))

    def test_memory_spaces(self):
        for offset in [0x1FFFF,0x2FFFF,0x301FF]:
            harness(0xC1,[("nop",offset,1)])
            with self.assertRaises(ValueError):
                harness(0xC1,[("nop",offset,2)])
