"""ROM-free guards for the independent audit."""
import unittest

from tools.review.census import check_span, offset, split, flow
from tools.review.repro import normalized


class Census(unittest.TestCase):
    def test_bank_cut(self):
        row = dict(start="000000", end="010001")
        self.assertEqual(list(split([row],65537)),[(0,65536,row),(65536,65537,row)])
        for size in (65536,65538):
            with self.assertRaises(ValueError):
                list(split([row],size))
        with self.assertRaises(ValueError):
            list(split([row,row],131074))

    def test_gaps_and_double_credit(self):
        check_span({0:2,2:1},{0,1,2})
        for starts in ({0:2,1:2}, {0:1,2:1}, {0:4}, {0:0,1:2}):
            with self.assertRaises(ValueError):
                check_span(starts,{0,1,2})

    def test_symbols(self):
        sym = "c0:0003 Example\n"
        c = dict(indirect=[],direct=[],functions=[dict(pc="C00003",name="Example")])
        rom = bytes([32,3,0,96])
        self.assertEqual(flow(rom,{0:3,3:1},c,sym),(1,0))
        with self.assertRaises(ValueError):
            flow(rom,{0:3,3:1},c,"")
        with self.assertRaises(ValueError):
            flow(bytes([0x6C,0,0]),{0:3},c,"")

    def test_no_mirrors(self):
        self.assertEqual(offset("FF:FFFF"), 4194303)
        for addr in ("008000","7E:0000","1000000"):
            with self.assertRaises(ValueError):
                offset(addr)

    def test_only_date(self):
        text = b"; WLALINK ($VER: x)\n; 2026-01-01 01:02:03\n; sample\n"
        self.assertEqual(normalized("a.lst",text), normalized("a.lst",text.replace(b"2026",b"2027")))
        self.assertNotEqual(normalized("a.lst",text), normalized("a.lst",text+b"; extra\n"))
        self.assertEqual(normalized("a.sym",text),text)
        with self.assertRaises(ValueError):
            normalized("a.lst",text.replace(b"2026",b"data"))


class SourceTests(unittest.TestCase):
    def test_missing_duplicate_and_alias(self):
        from tools.review.source import inspect
        for sample in ("Top:\nTop:", ".DEFINE Top $34\nTop:", "jsr.w Missing",
                       "bbs Test.0,Lost", "dbnz y,Lost"):
            with self.assertRaises(ValueError):
                inspect({"a.asm": sample},True)
        sample = ".DEFINE Key $80\n.DEFINE Flag $80\nChangeAt04:\n    lda.l $002100\n    bra ChangeAt04"
        out = inspect({"a.asm":sample})
        self.assertEqual(out["aliases"], {"$80":["Key","Flag"]})
        self.assertEqual(out["totals"]["weak"],1)
        self.assertEqual(out["totals"]["numeric_io"],1)
        self.assertEqual(out["symbols"]["ChangeAt04"][2],1)

    def test_physical_table_link(self):
        from types import SimpleNamespace
        from tools.review.source import table_bases
        parts = [SimpleNamespace(kind="resource",start=128,name="Res_Example_000080")]
        line = ".DEFINE romExample $C00080"
        self.assertEqual(table_bases(line,parts),{"Example":"C00080"})
        for wrong in ("",line+"\n"+line,line.replace("80","81"),line.replace("Example","Test")):
            with self.assertRaises(ValueError):
                table_bases(wrong,parts)


class ContractTests(unittest.TestCase):
    def test_extent(self):
        from tools.review.routines import tally
        a = dict(name="First",at="C00000",end="C00010",group="Startup",observed=True)
        b = dict(a,name="Other",at="C00010",end="C00014")
        self.assertEqual(tally([a,b])["bytes"],20)
        for bad in (a,dict(b,at="C0000F"),dict(b,end=b["at"]),
                    dict(b,at="0200",end="0202",group="SPC700")):
            if bad["group"]=="SPC700":
                a = dict(a,at="C62AAC",end="C62AAE")
            with self.assertRaises(ValueError):
                tally([a,bad])

    def test_evidence(self):
        from tools.review.routines import check_claim
        keys = ["inputs","result","stack","effects"]
        claim = dict(name="First",at="C00000",end="C00010",mode=[0,32,126,0],
                     caller="C00100",**dict.fromkeys(keys,"Reviewed field"))
        facts = dict(claim,callers=[["C00100","jsr"]],modes=[claim["mode"]],tails=[],
                     returns=[["C0000F","rts"]])
        check_claim(claim,facts,keys)
        for bad in (dict(claim,at="C00001"),dict(claim,caller="C20000"),
                    dict(claim,mode=[0,32,126,768]),dict(claim,stack="")):
            with self.assertRaises(ValueError):
                check_claim(bad,facts,keys)
        for bad in (dict(facts,tails=["C00010"]),dict(facts,returns=[])):
            with self.assertRaises(ValueError):
                check_claim(claim,bad,keys)


class Gameplay(unittest.TestCase):
    def test_conditional_edges(self):
        from tools.review.gameplay import branch
        image = bytes([0x90,0xFD])
        self.assertTrue(branch(image,0xC00000,0xC0FFFF))
        self.assertFalse(branch(image,0xC00000,0xC00002))
        for op,arg,target in ((0x90,0,0xC00002),(0x80,4,0xC00006),(0xD0,1,0xC10003),
                              (0x30,0xFD,0xC000FF)):
            with self.assertRaises(ValueError):
                branch(bytes([op,arg]),0xC00000,target)

    def test_no_roll_credit_for_missing_table(self):
        from tools.review.gameplay import scaling, specialty
        with self.assertRaises(ValueError):
            scaling([(1,"rng",0,0,0)],b"")
        with self.assertRaises(ValueError):
            specialty("wrap",[(0,"preview",0xC59645,0,0,0)])
