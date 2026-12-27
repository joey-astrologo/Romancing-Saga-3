"""Japanese archive evidence for retained menu indices."""
import unittest
from tools.cartridge import fixture

from tools.events import event_extended, event_menu_context as menus, event_rebuild, event_rows, event_tail as tail
from tools.events import sfc, windows as w


class MenuTail(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.rom=fixture()
        cls.bounds={n:(a,b) for n,_,a,b in sfc.event_ranges(cls.rom)}
        cls.formats=dict(extra_forms=event_rebuild.supplemental(cls.rom),extra_gates=event_extended.GATES)
        cls.ops={n:tail.decode(cls.rom,n,cls.bounds,**cls.formats) for n in tail.EVENT_IDS}

    def test_exact_bytes_and_roles(self):
        self.assertEqual({n:len(ops) for n,ops in self.ops.items()},
                         {0x4F6:123,0x684:87,0x916:57,0x93B:26,0x93C:26})
        self.assertEqual(sum(self.bounds[n][1]-self.bounds[n][0]for n in self.ops),678)
        for n,ops in self.ops.items():
            a,b=self.bounds[n]
            with self.subTest(event=hex(n)):
                record=dict(start=a,length=b-a,ops=[[o.code,list(o.args),o.options] for o in ops.values()])
                self.assertEqual(event_rebuild.encode(record,self.formats["extra_forms"]),self.rom[a:b])
                for o in ops.values():
                    self.assertTrue(all(pc in ops or pc==b for pc in o.successors()))
                if n in tail.METADATA:
                    with self.assertRaises(ValueError):
                        w.decode(self.rom,a,b,**self.formats)

    def test_action_queue_keeps_unused_word(self):
        ops=self.ops[0x4F6]
        table=ops[0x3B54A8]
        self.assertEqual(table.options,9)
        self.assertEqual([ops[p].code for p in table.successors()],[0x37]*7+[0x4E,0x2E2E])
        self.assertEqual(ops[0x3B54B7].successors(),(0x3B54BB,))
        self.assertFalse(ops[0x3B54B9].successors())
        packet=ops[0x3B54C8]
        self.assertEqual((packet.code,packet.options,packet.args),
                         (0x30,9,(0x4F8,0x738,0x4FA,0x4FB,0x4FC,0x737,0x73B,0x4FF,0x2E2E)))
        self.assertNotIn(0x3B54D9,ops)
        self.assertEqual(packet.end,0x3B54DB)
        self.assertEqual((ops[packet.end].code,ops[packet.end].args),(w.CALL,(0x73F,)))
        self.assertEqual(tail.METADATA[0x4F6]["unused_slot"],8)

    def test_second_selection_excludes_return(self):
        ops=self.ops[0x684]
        first=ops[0x3BD182]
        self.assertEqual([ops[p].successors() for p in first.successors()],
                         [(0x3BD189,),(0x3BD189,),()])
        second=ops[0x3BD1F9]
        self.assertEqual(second.successors(),(0x3BD1FA,0x3BD1FC))
        self.assertEqual([(ops[p].code,ops[p].args) for p in second.successors()],
                         [(w.DEST,(0x73C,)),(0x36,(0xAD,0))])
        self.assertNotIn(0x3BD1FE,ops)
        self.assertEqual(tail.METADATA[0x684]["second_selection_indices"],[0,1])

    def test_optional_helpers_and_entry_points(self):
        self.assertEqual(tail.VARIABLE_ROWS,{0x916:(7,),0x93B:(6,),0x93C:(6,)})
        for n in (*range(0x917,0x91C),0x93D):
            ops=menus.decode(self.rom,n,self.bounds,**self.formats)
            self.assertEqual(event_rows.row_counts(ops),set(range(6)) if n==0x93D else {0,1})
        for n in tail.VARIABLE_ROWS:
            ops=self.ops[n]
            table,=[o for o in ops.values() if o.code==0x2F]
            self.assertEqual([ops[p].code for p in table.successors()],
                             [0x38]*6+[0x4F2B] if n==0x916 else [0x37]*6)

    def test_mismatched_context_fails_closed(self):
        for n in (0xA77,0xA8F):
            with self.assertRaisesRegex(ValueError,"reviewed"):
                tail.decode(self.rom,n,self.bounds,**self.formats)
        for n,dep in ((0x684,0x684),(0x916,0x919),(0x93B,0x93D)):
            with self.assertRaisesRegex(ValueError,"bounds"):
                tail.decode(self.rom,n,{**self.bounds,dep:(0,1)},**self.formats)
        changed=bytearray(self.rom)
        changed[0x3B54D9]=0
        with self.assertRaisesRegex(ValueError,"Rev 1"):
            tail.decode(changed,0x4F6,self.bounds,**self.formats)
