"""Rev 1 interpreter guards for supplemental 4F command lengths."""
from collections import Counter
import unittest
from tools.cartridge import fixture

from tools.events import event_extended as ext, sfc, windows


class ExtendedEvents(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.rom = fixture()
        cls.bounds = {n:(a,b) for n,_,a,b in sfc.event_ranges(cls.rom) if a!=b}
        cls.formats = ext.forms(cls.rom)
        cls.reader = windows.Program(cls.rom,cls.bounds,extra_forms=cls.formats,extra_gates=ext.GATES)

    def decode(self,raw):
        data = bytes.fromhex(raw)
        return windows.decode(data,0,len(data),extra_forms=self.formats,extra_gates=ext.GATES)

    def test_dispatch_and_handler_guards(self):
        bad = bytearray(self.rom)
        def reject(pos):
            bad[pos] ^= 1
            try:
                with self.subTest(pos=hex(pos)),self.assertRaises(ValueError):
                    ext.forms(bad)
            finally:
                bad[pos] ^= 1
        reject(ext.TABLE-2)
        for code,(_,start,end,_) in ext.HANDLERS.items():
            reject(ext.TABLE+2*(code&255))
            reject(start)
            reject(end-1)
        for start,end,_ in ext.PATHS:
            reject(start)
            reject(end-1)
        self.assertEqual(ext.forms(bad),self.formats)

    def test_one_item_and_conditional_transfer(self):
        # The item ID belongs to 4F57. The following pair is a normal call.
        event = self.reader.event(0xA98)
        op = event[0x3CA292]
        self.assertEqual((op.code,op.args,op.successors()),(0x4F57,(0x74,),(0x3CA295,)))
        self.assertEqual((event[op.end].code,event[op.end].args),(windows.CALL,(0xAA2,)))
        self.assertEqual(ext.TRANSFERS,(0x4F16,))
        seq = self.reader.event(1)
        self.assertEqual([(op.pc,op.args) for op in seq.values() if op.code==0x4F16],
                         [(0x3A0832,(6,)),(0x3A0837,(7,))])
        self.assertEqual((seq[0x3A083D].encode(),seq[0x3A083F].code),(b"\x4f\x11",0xE7))
        for data in ("4f 57","4f 16","4f 03 06","4f 20 7c","4f 4d 00"):
            with self.subTest(data=data),self.assertRaisesRegex(ValueError,"Truncated"):
                self.decode(data)

    def test_gate_slots(self):
        op = self.reader.event(0x4EA)[0x3B5265]
        self.assertEqual((op.code,op.args,op.successors()),(0x4F42,(),(0x3B5267,0x3B5269)))
        self.assertEqual(self.decode("4f 42 04 ec 2e")[2].code,windows.DEST)
        with self.assertRaisesRegex(ValueError,"Split or external"):
            self.decode("4f 42 4f 20 7c 11 2e")

    def test_indirect_display_and_writes(self):
        ops = tuple(self.reader.event(0xBFB).values())
        self.assertEqual([op.args for op in ops if op.code==0x4F02],[(12,),(15,),(18,),(21,)])
        self.assertEqual([op.args for op in ops if op.code==0x4F00],[(9,)])
        self.assertEqual([op.args for op in ops if op.code==0x30],[(0xBFC,0xBFD),(0xBFE,0xBFF)])
        self.assertEqual(self.reader.event(0xBFC)[0x3CE019].args,(6,1))
        self.assertEqual(self.reader.event(0x452)[0x3B1F06].args,(0x2000,))
        self.assertEqual(self.decode("4f 20 7c 11")[0].args,(0x7C,0x11))

    def test_archive_scope(self):
        self.assertFalse(self.formats.keys() & windows.FORMS.keys())
        with self.assertRaisesRegex(ValueError,"Unknown command"):
            self.decode("4f 53")
        plain = windows.Program(self.rom,self.bounds)
        counts = Counter()
        held = {}
        for n,(a,b) in self.bounds.items():
            try:
                plain.event(n)
            except ValueError as exc:
                if not str(exc).startswith("Unknown command 4F"):
                    continue
            else:
                continue
            try:
                ops = self.reader.event(n)
            except ValueError as exc:
                held[n] = str(exc)
                continue
            self.assertEqual(b"".join(op.encode() for op in ops.values()),self.rom[a:b])
            counts.update(events=1,bytes=b-a,instructions=len(ops))
            counts.update(op.code for op in ops.values() if op.code in self.formats)
        self.assertEqual(held,{0x99D:"Unknown command 0F at 3C7B97"})
        self.assertEqual((counts["events"],counts["bytes"],counts["instructions"]),(62,3126,1639))
        self.assertEqual((counts[0x4F57],counts[0x4F16]),(22,10))
        self.assertTrue(all(counts[k] for k in self.formats))
