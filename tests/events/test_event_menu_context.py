"""Static Japanese menu proofs and exact transfer metadata."""
import unittest
from tools.cartridge import fixture

from tools.events import event_extended, event_menu_context as menus, event_rebuild, sfc
from tools.events import windows as w


class EventMenuContext(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.rom=fixture()
        cls.bounds={n:(a,b)for n,_,a,b in sfc.event_ranges(cls.rom)}
        cls.forms=event_rebuild.supplemental(cls.rom)
        cls.events={k:menus.decode(cls.rom,k,cls.bounds,extra_forms=cls.forms,
                                   extra_gates=event_extended.GATES) for k in menus.EVENT_IDS}

    def test_exact_scope_and_roundtrip(self):
        old=event_rebuild.extract(self.rom)
        unresolved={n for n,row in enumerate(old) if row.get("reason") in
                    ("Option outside choice","Missing choice table")}
        self.assertEqual(len(unresolved),59)
        self.assertEqual(unresolved-menus.EVENT_IDS,set(menus.HELD))
        self.assertEqual(menus.EVENT_IDS-unresolved,{0x882})
        self.assertEqual(sum(len(ops) for ops in self.events.values()),1685)
        self.assertEqual(sum(self.bounds[n][1]-self.bounds[n][0] for n in self.events),3728)
        for n,ops in self.events.items():
            with self.subTest(event=hex(n)):
                a,b=self.bounds[n]
                self.assertIn("held",old[n])
                self.assertEqual((min(ops),ops[max(ops)].end),(a,b))
                self.assertEqual(b"".join(o.encode() for o in ops.values()),self.rom[a:b])
                row=dict(ops=[[o.code,list(o.args),o.options]for o in ops.values()],start=a,length=b-a)
                self.assertEqual(event_rebuild.encode(row,self.forms),self.rom[a:b])

    def test_inherited_rows_count_towards_selection(self):
        widths={n:o.options for n,ops in self.events.items() for o in ops.values() if o.code==0x2F}
        self.assertEqual(len(widths),41)
        for n in (0x5F8,0x5FA,0x67C,0x728,0x763,0xA05,0xA0C):
            with self.subTest(event=hex(n)):
                ops=self.events[n]
                table,=[o for o in ops.values() if o.code==0x2F]
                self.assertEqual(widths[n],3 if n in (0x5F8,0x5FA) else 2)
                self.assertEqual(widths[n],1+sum(o.code==0x26 for o in ops.values()))
                self.assertEqual([pc-table.end for pc in table.successors()],list(range(0,2*widths[n],2)))
        for n in (0x4C5,0x4C6,0x5A8,0x5A9,0x939,0x93A):
            self.assertEqual(widths[n],3 if n in (0x939,0x93A) else 2)
        a=self.bounds[0x5F8][0]
        self.assertEqual(self.events[0x5F8][a+26].code,0x2E2E)

    def test_confirmed_and_returned_tables(self):
        for n in (0x85D,*menus.BATTLE):
            ops=self.events[n]
            table,=[o for o in ops.values() if o.code==0x2F]
            self.assertEqual(table.options,4)
            self.assertEqual(table.pc-min(ops),0 if n==0x85D else 2)
            if n!=0x85D:
                self.assertEqual((ops[min(ops)].code,ops[min(ops)].args),(w.CALL,(0x95F,)))
        for n in menus.SHOP:
            ops=self.events[n]
            table,=[o for o in ops.values() if o.code==0x2F]
            self.assertEqual((ops[table.pc-2].code,ops[table.pc-2].args,table.options),(w.CALL,(0x882,),2))
        shop=self.events[0x882]
        a=min(shop)
        self.assertEqual(shop[a+32].args,(0xEF00,))
        self.assertEqual((shop[a+55].code,shop[a+55].args),(w.DEST,(0x884,)))

    def test_no_guessed_width_in_conditional_fragments(self):
        self.assertEqual(len(menus.CALLERS),11)
        for n in menus.CALLERS:
            rows=list(self.events[n].values())
            self.assertTrue(any(o.code==0x26 for o in rows))
            self.assertTrue(all(o.options==0 for o in rows))
        for n in (0xA76,0xA8E):
            last=self.events[n][max(self.events[n])]
            self.assertEqual((last.code,last.args),(w.DEST,(n,)))
        self.assertTrue({0x916,0x93B,0x93C}<=menus.CONTEXT_DEPENDENT)
        for n in menus.HELD:
            with self.subTest(event=hex(n)),self.assertRaises(ValueError):
                menus.decode(self.rom,n,self.bounds,extra_forms=self.forms,extra_gates=event_extended.GATES)

    def test_gate_only_and_dual_purpose_slots(self):
        for first,kind in (("4E 02",w.DEST),("24 24",w.CALL)):
            data=bytes.fromhex("33 01 22 "+first+" 07 28 2E")
            ops=w.decode(data,0,len(data))
            updated=menus.classify_gated(ops)
            self.assertEqual(ops[5].code,w.CALL)
            self.assertEqual(updated[5].code,kind)
            self.assertEqual(b"".join(i.encode() for i in updated.values()),data)
        original=w.decode(self.rom,*self.bounds[0x725])
        checked=menus.classify_gated(original)
        self.assertEqual([pc-min(checked) for pc,o in checked.items()
                          if o.code==w.DEST and o.args==(0x728,)],[0x28,0x2D,0x3B])

    def test_guard_callers_and_supplemental_forms(self):
        for child,parent in ((0x4C5,0x684),(0x85D,0x95F),(0xAB4,0xAAC),(0x863,0x882),
                             (0x947,0x94F),(0xA8E,0xA8D),(0xA05,0xB4D),(0x93D,0x93C)):
            a,b=self.bounds[parent]
            bounds={**self.bounds,parent:(a,b-1)}
            with self.subTest(child=hex(child)),self.assertRaisesRegex(ValueError,"pointer bounds"):
                menus.decode(self.rom,child,bounds,extra_forms=self.forms,extra_gates=event_extended.GATES)
        for n in (0x863,0x939):
            with self.subTest(child=hex(n)),self.assertRaisesRegex(ValueError,"Unknown command"):
                menus.decode(self.rom,n,self.bounds,extra_forms={},extra_gates=())
        changed=bytearray(self.rom)
        changed[self.bounds[0x5F5][0]+0x25]=0x24
        with self.assertRaisesRegex(ValueError,"Japanese Rev 1"):
            menus.decode(changed,0x5F8,self.bounds,extra_forms=self.forms,extra_gates=event_extended.GATES)
