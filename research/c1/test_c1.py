"""ROM-free controls for the Phase 8C1 experiments."""
from copy import deepcopy
import unittest

from . import read, seal, layout
from .campaign import visible
from .matrix import compare, crosses, inspect, pictures
from .pages import PAGE, SAMPLES, after, board, inspect as decode, pattern, verify_map
from .references import marker_bounds, scan, touches
from .reserve import POLICY, check, TRIAL


class Allocation(unittest.TestCase):
    def setUp(self):
        self.data = read(POLICY)
        self.plan = self.data["demonstration"]

    def test_capacity(self):
        result = check(self.data,self.plan)
        self.assertEqual(sum(b-a for a,b,_ in result.values()),16384)
        self.assertEqual(result["cold"][2],"00144d")
        self.assertEqual(result["local"][2],"0034")
        self.assertEqual(result["lookup"][1],TRIAL[1])

    def test_rejections(self):
        for values in (dict(size=0),dict(size=0x4001),dict(at="4D1401"),dict(alignment=3),
                       dict(at="4D1300"),dict(bank="CD"),dict(access="jsr"),
                       dict(at="4DF000"),dict(at="430000"),dict(at="40FF00"),
                       dict(at="440000"),dict(at="700000"),dict(at="7E0000")):
            with self.subTest(values=values),self.assertRaises(ValueError):
                check(self.data,[{**self.plan[0],**values}])
        for r in (dict(at="4D3300"),dict(name="cold"),dict(bank="4C")):
            with self.assertRaises(ValueError):
                check(self.data,[self.plan[0],{**self.plan[1],**r}])
        self.data["reserved"].append(["4D2000","4D2020","future"])
        with self.assertRaises(ValueError):
            check(self.data,self.plan)

    def test_policy(self):
        for edit in ({"mapper":"HiROM"},{"regions":[]},{"profile":"release"}):
            with self.assertRaises(ValueError):
                check({**self.data,**edit},self.plan)
        for p in (0x401fff,0x4d1400,0x4d53ff,0x440000):
            self.assertEqual(layout.physical(p),p)
            self.assertNotEqual(layout.physical(p+0x800000),p)
        self.assertEqual(layout.physical(0x0d9000),0x4d9000)
        with self.assertRaises(ValueError):
            layout.physical(0x0d1400)

    def test_checksum(self):
        data = bytearray(0x410000)
        for h in layout.HEADERS:
            data[h+44:h+46] = b"\xff\xff"
        sealed = seal(data)
        data[82] ^= 63
        self.assertNotEqual(seal(data),sealed)
        data[82] ^= 63
        self.assertEqual(seal(data),sealed)
        data[0xffdc] ^= 1
        with self.assertRaises(ValueError):
            seal(data)


class Access(unittest.TestCase):
    def test_transfer(self):
        for addr,mode,n,hit in ((0x1fff,0,1,False),(0x1fff,0,2,True),(0x1fff,8,0,False),
                                (0x2000,8,1,True),(0x8000,16,2,True),(0x8000,16,1,False),
                                (0xffff,0,8194,True),(0x8080,0,0,True),(0x2400,128,3,False)):
            self.assertEqual(crosses(0x40,addr,mode,n),hit)
        self.assertFalse(crosses(0xc0,0x2000,0,2))

    def test_detector(self):
        for line in ("auditHit 0 2 4D1400","auditHit 0 1 440000",
                     "auditChannel 0 0 3 0 40 1FFF 2","auditChannel 0 1 3 40 7E 8000 4D"):
            with self.assertRaisesRegex(ValueError,"access|transfer"):
                inspect(line,b"")

    def test_native(self):
        data = bytes.fromhex("af ff ff 4c bf 80 00 4c 54 7e 44 4b ab b7 78")
        result = scan(data,{0:4,4:4,8:3,11:1,12:1,13:2})
        self.assertEqual(len(result["long"]),2)
        self.assertEqual(result["db"],[[12,"program"]])
        self.assertEqual(result["moves"],[[8,0x44,0x7e]])
        self.assertEqual(result["indirect"],[[13,"ptry"]])
        self.assertFalse(touches(0x4bffff,"longx",0x4d0000,0x4d5800))
        with self.assertRaises(ValueError):
            marker_bounds(data,[],result["long"])

    def test_pixels(self):
        raw = b"abcd12efgh34"
        self.assertEqual(visible(raw,(2,2,6,2)),b"abcdefgh")
        self.assertNotEqual(visible(raw,(2,2,6,2)),visible(b"z"+raw[1:],(2,2,6,2)))
        with self.assertRaises(ValueError):
            visible(raw,(4,2,6,2))
        a = dict(route="same",pictures={"f600":"a","f600.1":"b","f600.2":"c"})
        b = deepcopy(a)
        b["pictures"]["f600"] = "d"
        self.assertEqual(compare(a,b,False),["pictures"])
        self.assertEqual(pictures(a,b)["different"],1)
        b["route"] = "different"
        self.assertEqual(compare(a,b,True),["route"])


class Storage(unittest.TestCase):
    def test_declarations(self):
        for n in (1,2,4):
            self.assertIn(f"save.ram size={n*PAGE:#x}".encode(),board(n*PAGE))
            old = after(pattern("seed")[:n*PAGE],"fill")
            new = after(old,"rewrite")
            self.assertEqual([i for i in range(n) if old[i*PAGE:(i+1)*PAGE]!=new[i*PAGE:(i+1)*PAGE]],[2%n])
            self.assertEqual(after(new,"read"),new)
        with self.assertRaises(ValueError):
            board(3*PAGE)

    def test_wrong_page(self):
        seed = pattern("seed")
        store = pattern("fill")
        ram = bytearray(131072)
        ram[0x1ff0:0x1ff2] = b"\xc1\x5a"
        ram[PAGE:5*PAGE] = seed
        ram[65536:] = store*2
        ram[0xc000:0xc100] = b"".join(store[i:i+2]+store[i+PAGE-2:i+PAGE]
                                      for i in range(0,len(store),PAGE))*16
        image = bytes(8388608)
        self.assertFalse(decode(ram,image,seed,store))
        for p in (0x1ff0,PAGE,4*PAGE,0xc0ff,65536+PAGE-1,65536+PAGE,131071):
            ram[p] ^= 1
            with self.assertRaises(ValueError):
                decode(ram,image,seed,store)
            ram[p] ^= 1
        ram[65536:] = store[:PAGE]*8
        with self.assertRaises(ValueError):
            decode(ram,image,seed,store)

    def test_automatic_map(self):
        bad = [p for p in SAMPLES if p>=0x700000 and p%65536<32768]
        self.assertEqual(len(bad),448)
        verify_map("accuracy-auto",{"boot":bad})
        verify_map("accuracy-metadata",{"boot":[]})
        with self.assertRaises(ValueError):
            verify_map("accuracy-metadata",{"boot":bad})
        with self.assertRaises(ValueError):
            verify_map("accuracy-auto",{"boot":bad[1:]})
