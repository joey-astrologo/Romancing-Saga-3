"""Local overrides, assembly width checks and cross-unit transfers, without a ROM."""
import unittest
from english.resources import apply,fields
from english.audit.listings import widths
from tools.flow import Instruction


class Overrides(unittest.TestCase):
    def setUp(self):
        self.row=dict(path=["labels","menu","items",0,1],before="A",after="B",
                      reason="sample",evidence="unit test")
        self.source=dict(labels=dict(menu=dict(items=[[1,"A"]],places=["A"]*58)))

    def test_search_edit(self):
        apply(self.source,[self.row])
        self.assertIn((tuple(self.row["path"]),"B"),list(fields(self.source)))

    def test_bad_edit(self):
        for changes in (dict(evidence=""),dict(after="A"),dict(before="C"),dict(notes=""),
                        dict(path=["labels","menu","items",0,0]),
                        dict(path=["labels","menu","items",False,1]),
                        dict(path=["labels","menu","items",1,1]),
                        dict(path=["labels","menu","places",57]),
                        dict(path=["labels","menu","places",-1]),
                        dict(path=["metadata","placements"]),dict(path=["labels"])):
            with self.subTest(changes=changes),self.assertRaises(ValueError):
                apply(self.source,[dict(self.row,**changes)])
        with self.assertRaisesRegex(ValueError,"Duplicate"):
            apply(self.source,[self.row,self.row])

    def test_controls(self):
        for after in ("{actor} $01","{name} $02","{name}\n$01","{name} {name} $01"):
            with self.assertRaisesRegex(ValueError,"live controls"):
                apply({},[dict(self.row,before="{name} $01",after=after)])

    def test_pixels(self):
        for after in ("..","@x@"):
            with self.assertRaisesRegex(ValueError,"tile edit"):
                apply({},[dict(self.row,path=["art",0,4,0],before=".+#",after=after)])


class Status(unittest.TestCase):
    def test_branch_into_word_reader(self):
        code={0:Instruction(0xc00000,"sep","imm",2,32),
              2:Instruction(0xc00002,"bne","rel",2,4),
              4:Instruction(0xc00004,"rep","imm",2,32),
              8:Instruction(0xc00008,"jml","long",4,0x500000),
              0x500000:Instruction(0x500000,"cmp","m",3,123)}
        with self.assertRaisesRegex(ValueError,"Accumulator width"):
            widths(code)
        code[8]=Instruction(0xc00008,"rep","imm",2,32)
        code[10]=Instruction(0xc0000a,"jml","long",4,0x500000)
        self.assertEqual(widths(code),[[8,0x500000,0]])

    def test_unknown_after_plp(self):
        code={0:Instruction(0xc00000,"sep","imm",2,32),
              2:Instruction(0xc00002,"plp","imp",1,0),
              3:Instruction(0xc00003,"cmp","m",3,123)}
        self.assertEqual(widths(code),[])
