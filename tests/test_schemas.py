import unittest
from copy import deepcopy

from tools import story
from tools.cartridge import sha
from tools.resources import army, party, records, strict
from tools.review import schemas


class SchemaTests(unittest.TestCase):
    def test_json_types(self):
        for raw in ('{"x":{"a":1,"a":1}}','1.0','NaN','Infinity','1e9'):
            self.assertRaises(ValueError,strict.parse,raw)
        self.assertFalse(strict.same({"a":[1]},{"a":[True]}))
        self.assertTrue(strict.same({"a":[1]},{"a":[1]}))

    def test_mixed(self):
        paths = {}
        schemas.profile([1,"test",None,False],"x",paths)
        self.assertEqual(paths["x[]"]["ranges"],dict(int=[1,1],str=[4,4]))
        data = {"a":dict(paths=paths,fields=["x"])}
        self.assertRaises(ValueError,schemas.notes,data,{},{"a":{"x":"Wrong level of field"}})
        self.assertRaises(ValueError,schemas.notes,data,{"a":{"y":"Unobserved key"}},{})

    def test_traced_encoding(self):
        def example(row):
            for child in row.rows("items",stop=255):
                child.bits(-2,n=12,i=4)
        trace = []
        fields = dict(items=[dict(i=3,n=255)])
        self.assertEqual(records.encode(example,fields,trace=trace),bytes([48,255,255]))
        schemas.check_bits(trace,3)
        self.assertEqual(trace[1],("items[].i",0,2,"big",12,4,0,15))
        for bad in (trace[:2],trace+trace[:1],trace[1:]):
            self.assertRaises(ValueError,schemas.check_bits,bad,3)
        for row in ([],None,dict(n=4095,i=15),dict(i=0,n=True),dict(i=0,n=0,extra=1)):
            self.assertRaises(ValueError,records.encode,example,dict(items=[row]))

    def test_destinations(self):
        self.assertRaisesRegex(ValueError,"shared troop",records.encode,
                               lambda r:army.scenario(r,shared_header=True),
                               dict(party_scale=0,enemy_scale=0,scale_options=0,type_mask=1))
        self.assertRaises(ValueError,records.encode,party.school_rule,
                          dict(specialty=8,star=4,mask=1,school=6))
        self.assertRaises(ValueError,records.encode,party.roster,dict(sprite=1,member=8,label=1,title=2))
        for bad in (dict(skill=7,weapon=0),dict(skill=4,weapon=96)):
            self.assertRaises(ValueError,records.encode,party.specialty,bad)
        self.assertEqual(records.encode(party.specialty,dict(skill=11,weapon=0)),bytes([11,0]))


class AnimationTests(unittest.TestCase):
    def test_coast(self):
        pins = [sha(bytes([v])) for v in range(4)]
        def replay(seq):
            rows,pics = [],{}
            for t,v in enumerate(seq,477):
                key = f"shore{t}"
                rows.extend([(t,"screen",key),(t,"scroll",200-t//3)])
                pics[key]=bytes([int(v)])
            story.coast(rows,pics,pins)
            self.assertEqual(pics,{"coast":bytes([1]),"coast-next":bytes([2])})
        for seq in ("0011123","0112222"):
            replay(seq)
        for seq in ("0011111","0022223","0019123","0012123","001123","0123333"):
            self.assertRaises(ValueError,replay,seq)

    def test_loop(self):
        pics = {k:k.encode() for k in story.screens("legend","loop",0)}
        rows = []
        for i in (1,2):
            rows.append((i*1000,"request",0,0x805))
            for delta,phase,suffix in ((480,9,""),(500,14,"-late")):
                t = i*1000+delta
                key = f"805-{i}"+suffix
                pics[key]=bytes([phase])
                rows.extend([(t,"screen",key),
                             (t,"wave",i,delta,phase,4*phase,144-phase,0xD813+2*phase,0xFFF4)])
        def check(r,p):
            return story.validate_captures("legend","loop",r,p,0)
        self.assertEqual(len(check(rows,pics)),4)
        bad = deepcopy(rows)
        bad[2]=(*bad[2][:-2],0,0xFFF4)
        self.assertRaises(ValueError,check,bad,pics)
        for key in ("805-1-late","806-1"):
            self.assertRaises(ValueError,check,rows,{**pics,key:pics["805-1"]})
