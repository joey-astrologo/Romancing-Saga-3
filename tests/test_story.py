"""Synthetic story traces. No cartridge, screenshots or emulator required."""
import unittest

from tools import story


class StoryTest(unittest.TestCase):
    def test_animation(self):
        a, b = bytes(9), bytes(range(9))
        self.assertEqual(story.differences({"end": a}, {"end": b}), {"end": 3})
        for key in ("page11", "coast"):
            with self.assertRaises(ValueError):
                story.differences({key: a}, {key: b})
        with self.assertRaises(ValueError):
            story.differences({"end": a}, {})

    def test_event_provenance(self):
        rows = [(1, "step", 0xC00001, 2, 3), (2, "step", 0x7ED570, 10, 11)]
        image = bytes([1, 2, 3])
        data = story.script(rows, image)
        self.assertEqual((data["wram_steps"], data["rom_steps"]), (1, 1))
        self.assertNotEqual(data, story.script(rows[::-1], image))
        for pc in (0x7ED470, 0xBFFFFE, 0xC00000, 0xC00002):
            with self.assertRaises(ValueError):
                story.script([(1, "step", pc, 2, 3)], image)

    def test_start_skips_prologue(self):
        rows = [(38, "show", 0xFF3423), (800, "request", 0xC01B4C, 0x805),
                (800, "show", 0xFF3935, 0x805, 0xFC093D, 0x9C9),
                (815, "show", 0xFF3970, 0x805, 0xFC09C9, 0x9C9),
                (2500, "show", 0xC000DA), (2503, "show", 0xFF5B57)]
        self.assertFalse(story.legend("skip", rows, None)["restart"])
        for i in range(len(rows)):
            with self.assertRaises(ValueError):
                story.legend("skip", rows[:i]+rows[i+1:], None)

    def test_staff_roll(self):
        def sample(f, pc, page=0, line=0, demo=0):
            return (f, "end", pc)+(0,)*9+(0xFEA032, page, line, 0xEA3C+20*demo, 0xEB90+14*demo)
        pages = []
        rows = [sample(0, pc) for pc in (0xC0BB7C, 0xC2FD6F, 0xC2FDB8)]
        line = 0
        for i in range(18):
            f = 300*i
            rows.append(sample(f, 0xC2FE61, i, line, i))
            pages.append([])
            for j in range(3+i%2):
                pages[-1].append((line, 12, 4, j, 0xD70000+line, i))
                rows.append((f+1, "line")+pages[-1][-1])
                line += 1
            rows.append(sample(f+20, 0xC2FED2, i, line, i))
            rows.append(sample(f+200, 0xC2FEDA, i, line, i))
            if i < 17:
                rows.append(sample(f+220, 0xC2FE09, i+1, line, i))
        rows.extend(sample(5400, pc, 18, 63, 17) for pc in (0xC2FEE5, 0xC2FF05))
        story.roll(rows, pages)
        for i in range(len(rows)):
            with self.assertRaises(ValueError):
                story.roll(rows[:i]+rows[i+1:], pages)
        rows[7] = (19,)+rows[7][1:]
        with self.assertRaisesRegex(ValueError, "timing"):
            story.roll(rows, pages)
