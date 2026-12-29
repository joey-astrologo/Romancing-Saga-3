"""ROM-free regression gates for the disposable transaction proof."""
from dataclasses import replace
from struct import unpack
import unittest
from zlib import crc32

from . import fixtures as f, model as m, proof, trace
from .native import table


class Format(unittest.TestCase):
    def test_extents(self):
        self.assertEqual((m.HEADER,m.BODY,m.CHECK,len(m.TAG)),(58,4032,4090,2))
        self.assertEqual([m.offset(i,j) for i in m.SLOTS for j in (0,1)],
                         list(range(m.BANK,m.MEDIA,m.PAGE)))
        for i in (-1,3,True,1.0):
            with self.assertRaises(ValueError):
                m.offset(i,0)
        for n in (0,8192,16384,32767,32769,65536):
            with self.assertRaises(ValueError):
                m.scan(bytes(n))
        for n in (4095,4097):
            with self.assertRaises(ValueError):
                m.parse(0,bytes(n))

    def test_capacity(self):
        for size in range(1,7):
            b = f.body(0,count=size)
            self.assertTrue(m.valid_body(b,0))
            self.assertFalse(m.valid_body(b,1))
            self.assertEqual(b[0x122:0x161:2],bytes([99])*32)
            self.assertEqual(b[0x161:0x169]+b[0x1d5:0x1e5],bytes([99])*24)
            self.assertEqual(b[0x169:0x1d5]+b[0x1e5:0x1ed],bytes([255])*116)
            self.assertEqual(b[m.BASE:m.BASE+m.PROFILES:32],bytes(range(33)))
        for kw in (dict(stacks=33),dict(count=7),dict(roster=28),dict(leader=8)):
            with self.assertRaises(ValueError):
                f.body(0,**kw)
        for k,count in ((0,100),(7,100),(8,16),(223,16),(224,100),(239,100),(240,16),(255,16)):
            with self.assertRaises(ValueError):
                f.storage(bytearray(3584),k,count)
        for body in (b[:-1],b+b"x"):
            with self.assertRaises(ValueError):
                m.encode(0,0,body)
        full = f.saturated(0)
        self.assertEqual(full[m.BASE+1:m.BASE+m.PROFILES:32],bytes([3])*33)
        self.assertEqual(full[-246:],bytes([255])*246)
        self.assertTrue(m.valid_body(full,0))

    def test_native_crc_table(self):
        words = unpack("<512H",table())
        for raw in (b"123456789",f.page(2)[:m.CHECK]):
            c = 0xffffffff
            for b in raw:
                i = (c^b)&255
                c = (c>>8)^words[i]^(words[256+i]<<16)
            self.assertEqual(c^0xffffffff,crc32(raw))
        self.assertIn(proof.collision(),(2724,2726))

    def test_malformed(self):
        for i in m.SLOTS:
            for name,raw in f.malformed(i):
                with self.subTest(name=name,slot=i):
                    expected = m.LOST if name in ("tag","inverse-tag","crc","payload") else m.UNSUPPORTED
                    self.assertEqual(m.parse(i,raw),(expected,None))

    def test_pairs(self):
        for a,b in ((65535,0),(0,1),(43,44)):
            old,new = [m.parse(0,f.page(0,g)) for g in (a,b)]
            for side in (0,1):
                s = m.choose(*((old,new) if side else (new,old)))
                self.assertEqual((s.state,s.side,s.page,s.prior),(m.GOOD,side,new[1],old[1]))
            for gap in (0,2,32767,32768,32769,65534):
                other = m.parse(0,f.page(0,(a+gap)&65535))
                self.assertEqual(m.choose(old,other),m.Slot(m.CONFLICT))
            self.assertEqual(m.choose(old,(m.LOST,None)).state,m.DEGRADED)
            self.assertEqual(m.choose(old,(m.UNSUPPORTED,None)),m.Slot(m.UNSUPPORTED))

    def test_cycles(self):
        k = [m.Link(i,0,7) for i in m.SLOTS]
        def link(i,j):
            return m.Slot(m.GOOD,0,m.Page(k[i],k[j],b""))
        for last in (0,1,2):
            with self.assertRaises(ValueError):
                m.locks([link(0,1),link(1,2),link(2,last)])
        self.assertEqual(m.locks(m.scan(proof.chains())),{0,1})


class Transaction(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.matrix = {c.name:c for c in f.cases()}

    def test_slot_pairs(self):
        for i in m.SLOTS:
            for j in m.SLOTS:
                self.assertEqual(self.matrix[f"fork{i}{j}"].accept,i!=j)
        self.assertEqual(proof.cross_product(),384)

    def test_cases(self):
        self.assertEqual(len(self.matrix),150)
        for c in self.matrix.values():
            with self.subTest(case=c.name):
                if not c.accept:
                    proof.reject(bytearray(c.media),c.request)
                    continue
                tx = m.prepare(c.media,c.request)
                new = tx.apply(c.media)
                proof.reject(new,c.request)
                self.assertEqual(new[:tx.start],c.media[:tx.start])
                self.assertEqual(new[tx.start+m.PAGE:],c.media[tx.start+m.PAGE:])
                self.assertEqual(m.scan(new)[c.request.dest].state,m.GOOD)

    def test_checkpoint_order(self):
        self.assertEqual(list(m.STAGES.values()),[0,1,59,2789,3845,4091,4095,4096,4096,4097,4097])
        for name in ("create2","fork12","second1","wrap0","chain-undo"):
            c = self.matrix[name]
            i = c.request.dest
            tx = m.prepare(c.media,c.request)
            before,after = m.scan(c.media)[i].page,m.scan(tx.apply(c.media))[i].page
            for n in m.STAGES.values():
                self.assertEqual(m.scan(tx.apply(c.media,n))[i].page,after if n==4097 else before)
            for n in (-1,4098):
                with self.assertRaises(ValueError):
                    tx.apply(c.media,n)

    def test_rollback(self):
        for name in ("undo-wrap1","chain-undo","six-undo"):
            c = self.matrix[name]
            i = c.request.dest
            old = m.scan(c.media)[i]
            new = m.scan(m.prepare(c.media,c.request).apply(c.media))[i]
            self.assertEqual(new.page.body,old.prior.body)
            self.assertEqual(new.page.link,old.page.link)
            self.assertEqual(new.prior,old.page)
            self.assertEqual(new.page.key.generation,(old.page.key.generation+1)&65535)

    def test_read_only(self):
        c = self.matrix["chain"]
        tx = m.prepare(c.media,c.request)
        damaged = tx.apply(c.media,1)
        self.assertEqual(m.scan(damaged)[2].state,m.DEGRADED)
        for op in range(7):
            proof.reject(damaged,replace(c.request,op=op))

    def test_trace_requires_physical_stores(self):
        start = "begin 20 10 21477270 4660 22136 39612 8191 133 0 512 77"
        for lines in (["store 3170304 0"],["stage 1 23","stage 2 28"],
                      ["stage 2 30"],[start.replace("begin","end").replace("133","130")]):
            with self.assertRaises(ValueError):
                trace.decode([start]+lines)


class Import(unittest.TestCase):
    def setUp(self):
        self.stock = bytes((0,2))+b"".join(f.body(i)[:m.BASE] for i in m.SLOTS)

    def test_diagnostic_only(self):
        for name in ("jp11","english"):
            for i in m.SLOTS:
                self.assertEqual(m.inspect_import(self.stock,i,name),f.body(i)[:m.BASE])
                for j in m.SLOTS:
                    proof.reject(self.stock+m.BLANK*6,m.Request(m.IMPORT,j,i))
        with self.assertRaises(ValueError):
            m.scan(self.stock)

    def test_refuse_source(self):
        for name in ("","jp10","remaster","auto","unknown"):
            with self.assertRaises(ValueError):
                m.inspect_import(self.stock,0,name)
        for i in (-1,3,255,True,0.0):
            with self.assertRaises(ValueError):
                m.inspect_import(self.stock,i,"jp11")
        for data in (b"",self.stock[:-1],self.stock+b"x",self.stock*2,self.stock*4,
                     m.BLANK*2,bytes(m.BANK),b"\0\3"+self.stock[2:]):
            with self.assertRaises(ValueError):
                m.inspect_import(data,0,"english")

    def test_refuse_record(self):
        for i in m.SLOTS:
            p = 2+m.BASE*i
            for name,page in f.malformed(i):
                raw = page[m.HEADER:m.HEADER+m.BASE]
                if raw==self.stock[p:p+m.BASE]:
                    continue
                data = bytearray(self.stock)
                data[p:p+m.BASE] = raw
                before = bytes(data)
                with self.subTest(slot=i,field=name),self.assertRaises(ValueError):
                    m.inspect_import(data,i,"jp11")
                self.assertEqual(data,before)
            # A record from another index has the wrong seed, even in bounds.
            other = f.body((i+1)%3)[:m.BASE]
            with self.assertRaises(ValueError):
                m.inspect_import(self.stock[:p]+other+self.stock[p+m.BASE:],i,"english")
