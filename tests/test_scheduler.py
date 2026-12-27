"""Action index bounds and input edge cases without the private cartridge."""
import unittest
from tools.actions import resolve
from tools.controls import parse, predict


class Scheduling(unittest.TestCase):
    def test_first_press_repeat_and_release(self):
        self.assertEqual(predict(0, 0, 0, 0), (0xC008A2, 255, 0, 0))
        _, delay, repeat, old = predict(0x80, 255, 0, 0)
        self.assertEqual((delay, repeat, old), (30, 128, 128))
        pulses = []
        for time in range(1, 62):
            _, delay, repeat, old = predict(128, delay, repeat, old)
            if repeat:
                pulses.append(time)
        self.assertEqual(pulses, [30, 45, 60])
        self.assertEqual(predict(0, delay, repeat, old), (0xC008C5, 30, 0, 0))

    def test_held_a_reloads_delay_without_publication(self):
        for stale in (0, 128):
            self.assertEqual(predict(0x8080, 7, stale, 128), (0xC008B8, 30, stale, 128))
        self.assertEqual(predict(0x8000, 30, 0, 128), (0xC008C5, 30, 0x8000, 0x8000))

    def test_bad_input_trace(self):
        with self.assertRaisesRegex(ValueError, "hardware"):
            parse("1 C0088B 1F72 00 00 00 00 00 00 00 00\nDONE 1190")
        with self.assertRaisesRegex(ValueError, "Incomplete"):
            parse("DONE 1189")

    def test_timing_anchor_disagreement(self):
        with self.assertRaisesRegex(ValueError, "post-transition"):
            parse("1034 FF0376 1F64 00 15 00 00 0846 13DF 00 00B1\nDONE 1191")

    def test_packet_index(self):
        primary = list(range(32))
        extended = list(range(132))
        self.assertEqual(resolve(0xFF08, primary, extended), (8, None))
        self.assertEqual(resolve(0x8317, primary, extended), (23, 131))
        for word in (-1, 0x20, 0x8417, 0x10000):
            with self.assertRaises(ValueError):
                resolve(word, primary, extended)
