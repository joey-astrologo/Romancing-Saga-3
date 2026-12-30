"""Synthetic tests for the fragmented map pack. No ROM or private graphics."""
import unittest
from pathlib import Path
from struct import unpack_from
from tempfile import TemporaryDirectory
from types import SimpleNamespace
from unittest.mock import patch

import numpy as np

from . import allrooms,board,gates,ground,guide,motifs,scatter
from .scatter import Piece,program,audit
from .ground import IDS


class Moves(unittest.TestCase):
    def test_last_byte(self):
        raw = bytearray(0x420000)
        raw[0x407ffd:0x408000] = b"abc"
        raw[0x410000] = ord("d")
        plan = [Piece(0x407ffd,3),Piece(0x410000,1)]
        code = program(65532,4,plan)
        allowed = {(p.address,p.address+p.size) for p in plan}
        audit(code,65532,b"abcd",raw,allowed)
        self.assertEqual(code[-4:],b"\x54\x7f\x41\x60")
        for bad in (code[:-1],code+b"\x60",code[:3]+code[3:12]*2+code[-1:],
                    code[:9]+b"\x4c"+code[10:],code[:10]+b"\x7e"+code[11:],
                    code[:7]+b"\x03"+code[8:],code[:11]+b"\x43"+code[12:]):
            with self.assertRaises(ValueError):
                audit(bad,65532,b"abcd",raw,allowed)
        with self.assertRaises(ValueError):
            audit(code,65532,b"abce",raw,allowed)

    def test_source_domain(self):
        for start,n in ((0,1),(0x401fff,1),(0x407fff,2),(0x418000,1),(0x430001,1),
                        (0x440000,1),(0x4d0000,1),(0x700000,1),(0x410000,0),(0x410000,-1)):
            with self.subTest(start=start),self.assertRaises(ValueError):
                program(500,2,[Piece(start,n),Piece(0x420000,2-n)])
        for bad in ([],[Piece(0x410000,2)]*2,[Piece(0x410002,2),Piece(0x410001,2)]):
            with self.assertRaises(ValueError):
                program(500,4,bad)

    def test_destination_and_count(self):
        for target,n in ((-1,2),(65535,2),(0,2),(65536,2),(1,1),(1,3)):
            with self.assertRaises(ValueError):
                program(target,n,[Piece(0x410000,2)])

    def test_guards(self):
        cart = scatter.Cart.__new__(scatter.Cart)
        cart.valid = [(0x402000,0x402008),(0x410000,0x410008)]
        cart.free = [list(r) for r in cart.valid]
        cart.image = bytearray(0x420000)
        cart.users,cart.writes,cart.parts = {},[],{}
        parts = cart.place(b"abcdefgh",{896,897},'test')
        self.assertEqual(parts,[Piece(0x402002,4),Piece(0x410002,4)])
        self.assertEqual(cart.image[0x410000:0x410008],b"\0\0efgh\0\0")
        with self.assertRaises(ValueError):
            cart.place(b"a",{896},"overflow")
        for p in (0x402000,0x410002,0x410005):
            with self.assertRaises(ValueError):
                cart.store(p,b"x","double book")

    def test_literal(self):
        page = dict(tiles=[["11111111"]*8 for _ in range(128)],spill=[[]]*4)
        raw = motifs.literal(page)
        for i in range(4):
            start = i*motifs.STRIDE
            self.assertEqual(raw[start+1032],0)
            self.assertEqual(raw[start:start+1032:129],bytes([255]*8))
            for j in range(128):
                p = 1+j*8+j//16
                self.assertEqual(raw[start+p:start+p+8],bytes([255 if not i else 0]*8))


class Actions(unittest.TestCase):
    def test_field_guide(self):
        # Exercise the local links and the map overlay without emulator output.
        with TemporaryDirectory() as tmp:
            root = Path(tmp)
            bundle = root/"test & review"
            bundle.mkdir()
            grounds,rooms = {},{}
            for i,(key,name) in enumerate(allrooms.START.items()):
                (bundle/f"{i:02}-{key}.command").touch()
                shot = root/("atlas-start-"+key)
                shot.mkdir()
                (shot/"900.png").touch()
                grounds[name] = SimpleNamespace(name=name,reached=np.ones((32,36),bool))
                rooms[name] = SimpleNamespace(reference=(np.zeros((8,8,3),'u1'),),exits=[])
            (root/"atlas-travel-0").mkdir()
            for t in (1090,1520):
                (root/f"atlas-travel-0/{t}.png").touch()
            action = dict(room=ground.HUB,cell=(32,23),target=ground.FIRST,kind="warp",
                          arrival=ground.STARTS[ground.FIRST],prompt="Enter Floor 1")
            with patch.object(guide.field.probe,"TEST",root):
                guide.create(root,bundle,grounds,rooms,[action])
            page = (root/"index.html").read_text()
            self.assertNotIn("{{",page)
            self.assertEqual(page.count("<article "),27)
            self.assertIn('href="test &amp; review/00-hub.command"',page)
            self.assertIn("up 3",page)
            self.assertIn('href="atlas-travel-0/1520.png"',page)

    def test_script_table(self):
        entries = [(896,10,b"\x01\x81\x03\x1e\x4d",(b"\x28\x29",[1]))]
        data,marks = gates.table(entries,0x464000,{896:bytes(15)},0x420400)
        self.assertEqual(unpack_from("<HH",data),(896,0x4042))
        self.assertEqual(unpack_from("<HH",data,10),(0x411,0x413))
        self.assertEqual(marks,[0x420412])
        self.assertEqual(data[16:],b"\x2e\x28\x29")

    def test_destinations(self):
        room = board.Room(896,b"",b"",[np.zeros((32,32),dtype="<u2")],((2,8,923,0,0),))
        with self.assertRaises(ValueError):
            board.descriptor(room,0,[bytes(3)]*2,None,limit=923)
        with self.assertRaises(ValueError):
            gates.choice(None,'',32)

    def test_offset(self):
        a = np.arange(9).reshape(3,3)
        view = allrooms.project(a,(3,3),(-1,1),-1)
        np.testing.assert_array_equal(view,[[-1,3,4],[-1,6,7],[-1,-1,-1]])

    def test_start_coverage(self):
        self.assertEqual(set(allrooms.START.values()),set(IDS))
        self.assertEqual(len(allrooms.START),27)
        self.assertEqual(set(ground.STARTS),set(IDS))
        for n,xy in ground.STARTS.items():
            self.assertEqual(ground.point(n,ground.point(n,xy),back=True),xy)
