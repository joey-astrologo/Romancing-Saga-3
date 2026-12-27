"""Make new Japanese event decoder coverage measurable before editing scripts."""
import json
import unittest
from tools.cartridge import fixture, sha
from tools.events import event_rebuild as events, sfc, windows


class JapaneseRebuild(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.rom=fixture()
        cls.records=events.extract(cls.rom)

    def test_round_trip(self):
        data=json.loads(json.dumps(self.records))
        result,stats=events.reinsert(self.rom,data)
        self.assertEqual(sha(result),sfc.SHA256)
        self.assertEqual([b["bytes"] for b in stats["banks"]],[20439,63481,55337])
        self.assertEqual(sum(b["pointers"] for b in stats["banks"]),3072)
        self.assertEqual((stats["decoded"],stats["empty"],len(stats["held"])),(2545,347,180))
        self.assertEqual((stats["instructions"],stats["decoded_bytes"],stats["held_bytes"]),
                         (83776,128492,10765))
        for n in (0x401,0x846,0x852,0x853,0x854,0x855,0x856,0x857):
            self.assertIn("ops",data[n])

    def test_wrong_number_or_start(self):
        for key,value in (("id","001"),("start",0x3a0801),("length",0)):
            records=self.records.copy()
            records[0]={**records[0],key:value}
            with self.subTest(key=key),self.assertRaises(ValueError):
                events.reinsert(self.rom,records)

    def test_unsupported_bytes_protected(self):
        records=self.records.copy()
        raw=bytes.fromhex(records[1]["held"])
        records[1]=dict(records[1],held=(bytes([raw[0]^1])+raw[1:]).hex())
        with self.assertRaisesRegex(ValueError,"differs"):
            events.reinsert(self.rom,records)
        with self.assertRaisesRegex(ValueError,"ambiguous"):
            events.encode(dict(records[1],ops=[]))

    def test_reject_false_call(self):
        records=self.records.copy()
        ops=records[0x853]["ops"].copy()
        pos=next(i for i,op in enumerate(ops) if op[0]==windows.DEST)
        ops[pos]=[windows.CALL,*ops[pos][1:]]
        records[0x853]=dict(records[0x853],ops=ops)
        self.assertEqual(events.encode(records[0x853]),events.encode(self.records[0x853]))
        with self.assertRaisesRegex(ValueError,"metadata"):
            events.reinsert(self.rom,records)

    def test_changed_glyph(self):
        records=self.records.copy()
        ops=records[0x854]["ops"].copy()
        idx=next(i for i,(code,_,_) in enumerate(ops) if 0x50<=code<=0xff)
        ops[idx]=[ops[idx][0]^1,[],0]
        records[0x854]=dict(records[0x854],ops=ops)
        with self.assertRaisesRegex(ValueError,"differs"):
            events.reinsert(self.rom,records)

    def test_archival_widths(self):
        from tools.events import event_widths
        forms=event_widths.forms(self.rom)
        self.assertEqual(forms,{0x0F:"B",0x3D:">H",0x47:""})
        for site in (0x1bc6,0x1c17,0x3b10,0x337b,0x3b24,0x3047,0x1c7a):
            bad=bytearray(self.rom)
            bad[site]^=1
            with self.subTest(pc=site),self.assertRaises(ValueError):
                event_widths.forms(bad)

    def test_supplemental_archive(self):
        records=events.extract(self.rom,extended=True)
        image,stats=events.reinsert(self.rom,json.loads(json.dumps(records)),extended=True)
        self.assertEqual(image,self.rom)
        self.assertEqual((stats["decoded"],stats["instructions"],stats["decoded_bytes"],
                          len(stats["held"]),stats["held_bytes"]),(2725,89126,139257,0,0))
        self.assertEqual(stats["row_limits"],{"565":[6],"B2D":[6],"944":[4,4],"945":[4,4],"946":[4,4],
                                              "916":[7],"93B":[6],"93C":[6]})
        self.assertEqual(set(stats["unresolved_loops"]),{"A77","A8F"})
        for warning in stats["unresolved_loops"].values():
            self.assertIsNone(warning["runtime_limit"])
            self.assertEqual(warning["overlap_index"],6)
        self.assertEqual(set(stats["alternate_edges"]),{"08C","414","51F","BAC"})
        self.assertEqual(stats["alternate_edges"]["414"][-1]["op"],[0x3c,[1,23,32]])
        self.assertEqual(stats["alternate_edges"]["08C"][1]["event"],0xed)
        self.assertEqual(stats["alternate_edges"]["BAC"][0]["target"],0x3cdbc2)
        self.assertEqual(stats["alternate_edges"]["51F"][0]["target"],0x3b61c7)
        self.assertEqual(sum(code==windows.DEST and args==[0x728]
                             for code,args,n in records[0x725]["ops"]),3)
        del records[0x916]["row_limits"]
        with self.assertRaisesRegex(ValueError,"metadata"):
            events.reinsert(self.rom,records,extended=True)

    def test_overlay_guards(self):
        from tools.events import event_overlaps as views
        bounds={n:(a,b) for n,_,a,b in sfc.event_ranges(self.rom)}
        for n,site in ((0x414,0x2e1f),(0x414,0x3b0f42),(0x08c,0x2f5f),
                       (0x08c,0x3a2c30),(0x51f,0x3b61c7),(0xbac,0x3cdbc2)):
            damaged=bytearray(self.rom)
            damaged[site]^=1
            with self.subTest(n=n,offset=site),self.assertRaises(ValueError):
                views.decode(damaged,n,bounds,extra_forms=events.supplemental(self.rom),
                             extra_gates=events.event_extended.GATES)

    def test_metadata_is_required(self):
        for n,key in ((0xa77,"loop"),(0x414,"alternate_edges"),(0x4f6,"context")):
            records=events.extract(self.rom,extended=True)
            del records[n][key]
            with self.subTest(n=n),self.assertRaisesRegex(ValueError,"metadata"):
                events.reinsert(self.rom,records,extended=True)
