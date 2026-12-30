"""Small offline negative controls for the private expedition and paged reader."""
from copy import deepcopy
from struct import pack
from types import SimpleNamespace
import unittest

from . import bosses,episode,expedition,library,scatter


def cart():
    c = scatter.Cart.__new__(scatter.Cart)
    c.image = bytearray(0x430000)
    c.writes = []
    c.valid = [(0x407c00,0x408000),(0x417c00,0x418000),(0x420000,0x422000)]
    c.free = [list(span) for span in c.valid]
    return c


class Events(unittest.TestCase):
    def test_link(self):
        for i in (0,63,64,255,256,65534):
            self.assertEqual(library.tail(i),bytes([78,251,i%256,i//256]))
        for i in (-1,65535,65536):
            with self.assertRaises(ValueError):
                library.tail(i)

    def test_owner(self):
        for rows in ([],[episode.END],[b"a",b"b"],[episode.END]*241):
            with self.assertRaises(ValueError):
                library.Library(rows)
        lib = library.Library([None,episode.END])
        with self.assertRaises(ValueError):
            lib.write(cart())
        for parts in ([],[b""]):
            with self.assertRaises(ValueError):
                lib.chain(parts)
        with self.assertRaises(ValueError):
            lib.intern(b"")

    def test_suffix(self):
        lib = library.Library([b"A",episode.END,b"A"])
        left = lib.chain([b"x",b"y",b"z."])
        right = lib.chain([b"d",b"y",b"z."])
        self.assertNotEqual(left,right)
        self.assertEqual(len(lib.entries),7)
        self.assertEqual(lib.entries[5][1:],lib.entries[6][1:])
        self.assertEqual(lib.chain([b"x",b"y",b"z."]),left)
        c = cart()
        lib.write(c)
        self.assertEqual(lib.addresses[0],lib.addresses[2])
        self.assertEqual(lib.stats["unique"],6)
        lib.audit(c.image)

    def test_banks_and_last_page(self):
        c = cart()
        lib = library.Library([b"start",episode.END])
        for i in range(2,257):
            self.assertEqual(lib.intern(pack("<H",i)+episode.END),i)
        args = lib.write(c)
        self.assertEqual(args,dict(Directory=lib.root,ScriptCount=2,RecordCount=257,PageCount=5))
        self.assertEqual(lib.stats["index"],5*257+20)
        self.assertGreater(len(lib.stats["banks"]),1)
        lib.audit(c.image)
        for i in (0,63,64,255,256):
            addr,code = library.read(c.image,lib.root,257,i)
            self.assertEqual((addr,code),(lib.addresses[i],lib.entries[i]))
        for i in (-1,257,65535):
            with self.assertRaises(ValueError):
                library.read(c.image,lib.root,257,i)

    def test_corruption(self):
        c = cart()
        lib = library.Library([b"hello",episode.END])
        lib.write(c)
        page = int.from_bytes(c.image[lib.root:lib.root+4],"little")
        for p,bad in [(lib.root,pack("<I",0x407fff)),(page,b"\0"*3),
                      (page+3,b"\0\0"),(page+3,b"\1\x80"),(lib.addresses[0],b"!")]:
            image = c.image.copy()
            image[p:p+len(bad)] = bad
            with self.subTest(p=p),self.assertRaises(ValueError):
                lib.audit(image)
        with self.assertRaises(ValueError):
            library.read(c.image,0x407ffc,65,0)


class Route(unittest.TestCase):
    def setUp(self):
        self.vm = SimpleNamespace(labels={})
        self.groups = {i:dict(ids=[e]) for i,e in [(176,252),(177,91),(145,20)]}
        self.rows = []
        def add(name,room,flags,voice,group=0):
            n = self.vm.labels.setdefault(name,len(self.vm.labels))
            enemy = self.groups[group]["ids"][0] if group else 0
            hp = {176:7200,177:4500}.get(group,100)
            data = [room,256,208,flags,voice,0xfea032 if group else 0xff00b1,
                    int(name!="idle"),0xd00+n,32768+enemy,hp,group]
            self.rows.append(["step",str(len(self.rows)),*(f"{x:X}" for x in data)])
        add("sphinx",896,1,0)
        add("accept",896,1,0,176)
        add("guardian",896,3,0)
        add("arrival_0",897,7,0)
        for i in range(1,13):
            add(f"voice{i}a",897,7,i)
        for room in range(897,902):
            add("roam",room,7,12,145)
        add("member",901,7,12)
        add("scene",918,7,12)
        add("protect",918,7,12,177)
        add("princess",918,7,12)
        for k in ("prize","oath2","item","relay","return"):
            add(k,901,79 if k in ("prize","oath2") else 31 if k=="item" else 63,12)
        add("lobby",896,63,12)
        add("idle",896,63,12)
        self.rows.extend([["save","99","00"],["result","99","hub"],["DONE","99","walk"]])

    def check(self,rows):
        return expedition.milestones(rows,self.vm,self.groups)

    def test_route(self):
        self.assertEqual(len(self.check(self.rows)["fights"]),7)

    def test_incomplete(self):
        for index,column,value in [(1,11,"0"),(1,10,"80FB"),(1,12,"AA"),(6,6,"0"),
                                   (20,2,"384"),(27,9,"0"),(-4,8,"1"),(-2,2,"timeout")]:
            rows = deepcopy(self.rows)
            rows[index][column] = value
            with self.subTest(index=index,column=column),self.assertRaises(ValueError):
                self.check(rows)
        for rows in ([],self.rows[:-1],self.rows[:16]+self.rows[21:]):
            with self.assertRaises(ValueError):
                self.check(rows)

    def test_single_enemy(self):
        self.assertEqual(bosses.sweep(bytes(1024),[16,32,64]),[0,1024,0,0])
        self.assertEqual(bosses.sweep(bytes([0])+bytes([1])*1023,[16,32,64]),[1021,1,1,1])
        with self.assertRaises(ValueError):
            bosses.sweep(bytes(1023),[16,32,64])
