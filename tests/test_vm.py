import unittest
from tools import vm


class EventDispatch(unittest.TestCase):
    def test_packet_wait_does_not_relax_other_frames(self):
        prior = vm.Sample(1674, 0xC0B05D, 34, 34, 0, 8057, 36, 0x848, 1, 1,
                          0xFC1838, 0x1867, 0x0511, 0, 0, 2)
        start = prior._replace(frame=1838, pc=0xC01B93)
        early = [prior, start, start._replace(frame=1839)]
        late = [prior, start._replace(frame=1840), start._replace(frame=1841)]
        vm.compare(early, late)
        vm.compare(late, early)
        for i, change in [(0, dict(frame=1673)), (1, dict(frame=1841)), (1, dict(x=0)),
                          (2, dict(frame=1840))]:
            bad = late.copy()
            bad[i] = bad[i]._replace(**change)
            with self.assertRaises(ValueError):
                vm.compare(early, bad)

    def test_classification(self):
        self.assertEqual(vm.dispatch(b"\x17\x83"), (("action", 23), ("subcommand", 131)))
        self.assertEqual(vm.dispatch(b"\x4f\x5d"), (("primary", 79), ("extended", 93)))
        self.assertEqual(vm.dispatch(b"\x50"), ())
        self.assertEqual(vm.dispatch(b"\x23\xf4"), (("primary", 35),))
        for data in (b"\x17", b"\x17\x84", b"\x4f", b"\x4f\x5e", b"\x50\0"):
            with self.assertRaises(ValueError):
                vm.dispatch(data)

    def test_jump_and_handler_context(self):
        row = vm.Sample(123, 0xC01BDA, 2, 2, 7, 0x1F75, 0x24, 0, 1, 0, 0xFA0800, 0x803, 2, 0, 0, 0)
        target = row._replace(pc=0xC01C50)
        def check(jump, entry):
            vm.check_jump([None, jump, entry], 1, 1, [0xC01C50]*2, 0xFA0800)
        check(row, target)
        for field in ("x", "cursor", "ps"):
            with self.assertRaises(ValueError):
                check(row._replace(**{field: 0}), target)
        with self.assertRaises(ValueError):
            check(row, target._replace(sp=0x1F77))

    def test_incomplete(self):
        for function in vm.cases, vm.parse:
            with self.assertRaises(ValueError):
                function("1 0000")

    def test_listing_path(self):
        from tools.vm_paths import trace
        # REP #20, INC direct-page cursor, SEP #20, JMP to AdvanceEventByte.
        image = bytes.fromhex("C2 20 E6 78 E2 20 4C 7A 1C")
        refs = {0: 2, 2: 2, 4: 2, 6: 3, 0x1C7A: 2}
        self.assertEqual(trace(image, refs, 0)["cursor"], {"advance": [2]})
        with self.assertRaisesRegex(ValueError, "Short cursor"):
            trace(image, refs, 2)
        with self.assertRaisesRegex(ValueError, "width"):
            trace(image, {**refs, 6: 2}, 0)
        with self.assertRaisesRegex(ValueError, "Unknown VM path"):
            trace(image, {k: v for k, v in refs.items() if k != 4}, 0)
