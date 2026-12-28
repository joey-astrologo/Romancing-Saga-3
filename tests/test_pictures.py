import unittest

from tools.resources import actors, pictures, tiles
from tools.resources.packing import Reader
from tools.resources.picture_checks import tile_offset


class SpriteData(unittest.TestCase):
    def test_palette_bits(self):
        data = b"\x80"+bytes(7)+b"\x81"+bytes(15)
        rows = tiles.tile(data)
        self.assertEqual(rows[0],"30000002")
        self.assertEqual(tiles.planar(rows,3),data)
        self.assertEqual(tiles.pixels(tiles.vram(data,4)),rows)
        for bad in [["80000000"]*8,["0000"]*8,rows[:-1]]:
            with self.assertRaises(ValueError):
                tiles.planar(bad,3)

    def test_zero_runs(self):
        raw = bytes(8)+b"\xff"*8
        self.assertEqual(tiles.read_zero(Reader(tiles.zero_pack(raw)),2),raw)
        for data in (b"",b"\0\0",b"\0\x11",b"\0",b"\1"*15):
            with self.assertRaises(ValueError):
                tiles.read_zero(Reader(data),2)

    def test_layers(self):
        data = bytes([1,2,0,32,1,0,31])
        row = pictures.layer(Reader(data))
        self.assertIsNone(row["tiles"][0])
        self.assertEqual(pictures.pack_layer(row,1,2),data)
        self.assertEqual(tile_offset(4,4,0),0x76+128)
        self.assertEqual(tile_offset(4,0,4),0x76+2048)
        row["tiles"][0] = ["00000000"]*8
        with self.assertRaises(ValueError):
            pictures.pack_layer(row,1,2)

    def test_pointer_domain(self):
        for a in ([1,4],[4,4],[4,3],[4,8]):
            with self.assertRaises(ValueError):
                pictures.directory(bytes([a[0],0,a[1],0]),"bad",0,2,"word",4,12,"select")
        row = dict(addresses=["E00100"])
        self.assertEqual(pictures.pack_pointers(row,row["addresses"],"bankFirst",0),bytes([224,0,1]))
        with self.assertRaises(ValueError):
            pictures.pack_pointers(row,["E00010"],"long",0)

    def test_overlays(self):
        data = bytes([2,1,2,195,1,1,5,4,5,0,1,6,7])
        fields = pictures.definition(Reader(data))
        self.assertTrue(fields["mirror"])
        self.assertEqual(pictures.pack_definition(fields),data)
        fields["overlays"][0]["layer"]=120
        with self.assertRaises(ValueError):
            pictures.pack_definition(fields)
        with self.assertRaises(ValueError):
            pictures.definition(Reader(data[:-1]))
        with self.assertRaises(ValueError):
            pictures.pack_colors(dict(width=1,height=1,quadrants=[[0,1,2,4]]))

    def test_actor_forms(self):
        data = bytes([0x22,0,1,254,255])
        self.assertEqual(actors.pack_pattern(actors.pattern_fields(data)),data)
        piece = actors.piece(bytes([255,255,0,0,17,0xC3]),0)
        self.assertTrue(piece["alternate"] and piece["large"] and piece["x"]==-1)
        self.assertEqual(actors.pack_pieces(dict(count=3,objects=[piece],following_bytes=12),12)[-1],0xC3)
        self.assertEqual(actors.pack_poses(dict(directory=20,sequences=[[0,1]]),{20:2}),bytes([20,0,2,0,1]))
        for bad in (lambda:actors.pack_poses(dict(directory=20,sequences=[[2]]),{20:2}),
                    lambda:actors.pack_pattern(dict(rows=[[254]])),
                    lambda:actors.sprite_source(dict(source="DA0001",layout=0)),
                    lambda:actors.pack_pieces(dict(count=3,objects=[piece],following_bytes=12),0),
                    lambda:actors.pack_frames(dict(frames=[dict(pattern=12,pieces=4,tile_page=2)]),{12},{4}),
                    lambda:actors.pack_mask(dict(x=0,y=0,bits=["101"])),
                    lambda:actors.pack_facings(dict(facing=[2]*4),{1}),
                    lambda:actors.pack_party(dict(tiles=[None]*15))):
            with self.assertRaises(ValueError):
                bad()
