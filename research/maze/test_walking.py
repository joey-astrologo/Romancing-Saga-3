"""8G1d controls, independent of all ROMs, created media and local assets."""
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch

import numpy as np

from . import field_art, ground, placement, playtest, traverse, walking, walktest
from .ground import FIRST, HUB, LARGE, IDS


class Walking(unittest.TestCase):
    def test_light_gradient(self):
        # Equal pixel error can describe a misplaced shadow or small stone details.
        ideal = np.full((1,8,8,3),4,dtype="u1")
        stone,step = ideal.copy(),ideal.copy()
        stone[:,:,::2] -= 1
        stone[:,:,1::2] += 1
        step[:,:,:4] -= 1
        step[:,:,4:] += 1
        def score(image):
            return ((field_art.falloff(ideal)-field_art.falloff(image))**2).sum()
        self.assertEqual(score(ideal),0)
        self.assertLess(score(stone),score(step))

    def test_short_return(self):
        hub = ground.Ground(HUB,{},None,np.ones((64,64),bool))
        _,checks,photos,ids = traverse.itinerary(hub,from_floor=True)
        self.assertEqual(ids,[897,896,592])
        shots = [checks[t] for t in photos]
        self.assertEqual(shots[:2],[(FIRST,(26,69)),(HUB,(32,24))])
        self.assertEqual(shots.count((HUB,(39,29))),2)
        for xy in ((32,41),(32,50)):
            self.assertIn((HUB,xy),shots)

    def test_platform_exit(self):
        data = np.array([[0,ground.PLATFORM,0,31]],"u1")
        ground.cells(data,[(1,0)])
        with self.assertRaises(ValueError):
            ground.cells(data,[(3,0)])

    def test_terrain_runs(self):
        for n in (1,2,254,255,256,801):
            for a in ground.PROPERTIES:
                data = np.array([[a]*n+[0,31,30,6,31,0,6]+[a]*n],dtype="u1")
                ground.cells(data,())
                ground.cells(np.full((1,n),a,"u1"),())

    def test_terrain_errors(self):
        for data in (np.array([[32]],"u1"),np.array([[255]],"u1"),np.zeros((1,0),"u1"),
                     np.zeros((256,256),"u1"),np.zeros(12,"u1")):
            with self.assertRaises(ValueError):
                ground.cells(data,())
        for xy in ((-1,0),(1,0),(0,1),(0,0)):
            with self.assertRaises(ValueError):
                ground.cells(np.array([[31]],"u1"),[xy])

    def test_coordinate_pairs(self):
        for k in ground.TRIAL:
            for xy in ((0,0),(25,2),(26,69),(7,79)):
                self.assertEqual(ground.point(k,ground.point(k,xy),True),xy)
        self.assertEqual(ground.point(HUB,(32,23)),(32,23))
        self.assertEqual(ground.point(FIRST,(25,2)),(29,10))

    def test_prevent_crop(self):
        data = np.zeros((6,6),"u1")
        data[1,3] = 7
        adjusted = ground.place(data,(5,5),(-3,-1),0)
        self.assertEqual(adjusted[0,0],7)
        for shift in ((-4,0),(0,-2),(2,0),(0,4)):
            with self.assertRaises(ValueError):
                ground.place(data,(5,5),shift,0)

    def test_ground(self):
        ok = np.array([[0,1],[1,1]],bool)
        g = ground.Ground(FIRST,{},np.zeros_like(ok),ok)
        for xy in ((0,0),(-1,1),(1,-1),(0,2),(2,1)):
            with self.assertRaises(ValueError):
                g.check(xy)
        self.assertEqual(g.check((1,1)),(5,9))
        self.assertEqual(traverse.path(ok,(0,1),(1,0)),[("right",(1,1)),("up",(1,0))])
        with self.assertRaises(ValueError):
            traverse.path(ok,(1,0),(0,0))

    def test_directory(self):
        self.assertEqual(len(set(IDS.values())),27)
        self.assertEqual(min(IDS.values()),896)
        self.assertLess(max(IDS.values()),1024)
        raw = walking.directory({IDS[FIRST]:b"alpha",IDS[LARGE]:b"beta"},1000)
        offsets = np.frombuffer(raw[:56],"<u2")
        self.assertEqual(offsets.tolist(),[1056]*2+[1061]*10+[1065]*16)
        self.assertEqual(raw[56:],b"alphabeta")
        for fields in ({},{895:b"bad"},{923:b"bad"},{896:b""}):
            with self.assertRaises(ValueError):
                walking.directory(fields,0)
        with self.assertRaises(ValueError):
            walking.directory({896:b"a"},32712)

    def test_guarded_slots(self):
        for a,b in ((0x401000,0x402001),(0x438000,0x439000),(0x430003,0x430103),
                    (0x440005,0x440105),(0x4d0000,0x4d0123),(0x700000,0x701000),
                    (0x5f7ff0,0x5f8001),(0x5fffff,0x600111),(0x552000,0x55200b)):
            with self.assertRaises(ValueError):
                walking.reserve([[a,b]],8)
        spans = [[0x520000,0x520100],[0x530000,0x53000c]]
        self.assertEqual(walking.reserve(spans,8),0x530002)
        self.assertEqual(walking.reserve(spans,8),0x520002)
        self.assertEqual(walking.reserve(spans,8),0x52000e)

    def test_guarded_sharing(self):
        e = walking.Extension()
        spans = [[0x520000,0x520100]]
        writes = []
        def place(*args):
            writes.append(args)
        a,b,c = [e.allocate(b"test",label,spans,place) for label in
                 ("897 page 0","907 page 0","907 plane 0")]
        self.assertEqual(a,b)
        self.assertNotEqual(a,c)
        self.assertEqual(len(writes),2)
        self.assertEqual(e.users[0x520002],{897,907})

    def test_control_changes(self):
        a = bytes(4096)
        b = bytearray(a)
        b[58+1973] = 128
        self.assertEqual(walktest.compare_saves(a,b)["pace"],[0,128])
        for i in (0,60,58+1973,58+1974,2788,4089):
            c = b.copy()
            c[i] ^= 1
            with self.assertRaises(ValueError):
                walktest.compare_saves(a,c)

    def test_fragmentation(self):
        spans = [[0x520000,0x520020],[0x520080,0x5200a0]]
        self.assertTrue(placement.split_model(spans,[("page",40)])["fits"])
        self.assertFalse(placement.split_model(spans,[("page",47)])["fits"])
        self.assertEqual(placement.plan(spans,[("page",40)])["unplaced"],{"page":40})

    def test_refuse_external_destination(self):
        with TemporaryDirectory() as tmp, patch.object(playtest,"ROOT",Path(tmp)/"session"), \
                patch.object(traverse,"snapshot",return_value=b""):
            # A symlink to a different directory underneath the named session root.
            parent = Path(tmp)/"real"
            parent.mkdir()
            playtest.ROOT.symlink_to(parent,target_is_directory=True)
            with self.assertRaises(ValueError):
                playtest.export("hub",b"",b"",(0,0))
            self.assertEqual(list(parent.iterdir()),[])
        with self.assertRaises(KeyError):
            playtest.export("../hub",b"",b"",(0,0))
