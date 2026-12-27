"""Archive-only openers and bounded variable choices in Japanese Rev 1."""
import unittest
from tools.cartridge import fixture

from tools.events import event_extended, event_menu_context, event_rebuild, event_rows as rows
from tools.events import sfc, windows as w


class MenuRows(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.rom=fixture()
        cls.bounds={n:(a,b) for n,_,a,b in sfc.event_ranges(cls.rom)}
        cls.formats=dict(extra_forms=event_rebuild.supplemental(cls.rom),extra_gates=event_extended.GATES)
        cls.ops={n:rows.decode(cls.rom,n,cls.bounds,**cls.formats) for n in rows.EVENT_IDS}

    def test_exact_bytes_and_scope(self):
        ordinary=w.Program(self.rom,self.bounds)
        self.assertFalse(rows.EVENT_IDS & event_menu_context.EVENT_IDS)
        self.assertEqual(len(self.ops),10)
        self.assertEqual(sum(len(ops)for ops in self.ops.values()),635)
        self.assertEqual(sum(self.bounds[n][1]-self.bounds[n][0]for n in self.ops),1509)
        for n,ops in self.ops.items():
            a,b=self.bounds[n]
            with self.subTest(event=hex(n)):
                with self.assertRaises(ValueError):
                    ordinary.event(n)
                record=dict(start=a,length=b-a,ops=[[o.code,list(o.args),o.options]for o in ops.values()])
                self.assertEqual(event_rebuild.encode(record,self.formats["extra_forms"]),self.rom[a:b])
                self.assertEqual((min(ops),ops[max(ops)].end),(a,b))
                for op in ops.values():
                    self.assertTrue(all(pc in ops or pc==b for pc in op.successors()))

    def test_opener_boundaries(self):
        self.assertEqual(self.ops[0x94F][0x3C6A2C].code,0x25)
        for n,pc in ((0xA75,0x3C9D16),(0xA8D,0x3CA15A)):
            ops=self.ops[n]
            self.assertEqual((ops[pc-4].code,ops[pc-4].args),(0x3C,(5,1,0x25)))
            self.assertNotIn(pc-1,ops)
            self.assertEqual(ops[pc].code,0x25)
            self.assertEqual((ops[pc+1].code,ops[pc+1].args),(0x32,(n+1,)))
        ops=self.ops[0x565]
        self.assertEqual(ops[0x3B7D9B].args,(0,2,0x25))
        self.assertFalse(any(o.code==0x25 for o in ops.values()))
        self.assertEqual((ops[0x3B7D9F].code,ops[0x3B7D9F].args),(w.CALL,(0x566,)))
        self.assertEqual(ops[0x3B7DA1].code,0x31)

    def test_prove_each_optional_row(self):
        for n,count in ((0xB2E,5),(0xB2F,6)):
            ops=self.ops[n]
            opener,=[o for o in ops.values()if o.code==0x25]
            self.assertEqual(rows.row_counts({pc:op for pc,op in ops.items() if pc>=opener.pc}),
                             set(range(1,count+1)))
        for n,helper in ((0x944,0x947),(0x945,0x949),(0x946,0x94B)):
            ops=self.ops[n]
            self.assertEqual(rows.row_counts({pc:op for pc,op in ops.items()if pc>=min(ops)+0x3D}),
                             {1,2,3,4})
            optional=event_menu_context.decode(self.rom,helper,self.bounds,**self.formats)
            self.assertEqual(rows.row_counts(optional),{0,1,2,3})
            calls=[o.args[0]for o in ops.values() if o.code==w.CALL]
            self.assertEqual(calls[:2],[0x94F,helper])

    def test_all_table_entry_points(self):
        self.assertEqual(rows.VARIABLE_ROWS,{0x565:(6,),0xB2D:(6,),0x944:(4,4),0x945:(4,4),0x946:(4,4)})
        for n,limits in rows.VARIABLE_ROWS.items():
            ops=self.ops[n]
            tables=[o for o in ops.values()if o.code==0x2F]
            self.assertEqual(tuple(o.options for o in tables),limits)
            for i,t in enumerate(tables):
                ids=[ops[a].code for a in t.successors()]
                if n in (0x565,0xB2D):
                    self.assertEqual(ids,[0x38]*5+[0x33 if n==0x565 else 0x4F2B])
                else:
                    self.assertEqual(ids,[0x37]*4 if i else [0x38]*3+[0x4F2B])

    def test_same_bytes_different_roles_are_rejected(self):
        for raw in ("2F 4E 02 01 02 2E","2F 4E 02 2E 2E 2E"):
            data=bytes.fromhex(raw)
            variants=[(k,w.decode(data,0,len(data),inherited=True,initial_rows=k,initial_confirmed=0x27))
                      for k in (1,2)]
            with self.assertRaisesRegex(ValueError,"boundaries or roles"):
                rows._same_layout(variants,2)
            with self.assertRaisesRegex(ValueError,"Unproven row limit"):
                rows._same_layout(variants[:1],2)
        with self.assertRaisesRegex(ValueError,"transfer"):
            rows.row_counts({0:w.Op(0,w.CALL,(1,))})

    def test_invalid_context_fails_closed(self):
        for n,dep in ((0x94F,0x946),(0x944,0x947),(0xA75,0xA76),(0x565,0x566),(0xB2D,0xB2E)):
            bounds={**self.bounds,dep:(0,1)}
            with self.subTest(n=hex(n)),self.assertRaisesRegex(ValueError,"pointer bounds"):
                rows.decode(self.rom,n,bounds,**self.formats)
        changed=bytearray(self.rom)
        changed[0x3C9D16]=0x26
        with self.assertRaisesRegex(ValueError,"Rev 1"):
            rows.decode(changed,0xA75,self.bounds,**self.formats)
        for n in (0x4F6,0x684,0xA77,0xA8F):
            with self.assertRaisesRegex(ValueError,"reviewed"):
                rows.decode(self.rom,n,self.bounds,**self.formats)
