import unittest

from tools import combat as c


class Combat(unittest.TestCase):
    def test_order_ties_and_skips(self):
        self.assertEqual(c.turn_order([0, 5, 6, 0, 0, 7, 6]), [0x1597, 0x155B, 0x15A6, 0x154C])
        with self.assertRaises(ValueError):
            c.turn_order([255]*7)

    def test_defense_and_damage_floor(self):
        image = {0x3E3174: 2}
        actor = bytearray(36)
        actor[33] = 11
        self.assertEqual(c.damage(image, 256, 10, actor), 206)
        self.assertEqual(c.damage(image, 50, 100, actor), 0)
        actor[5] = 64
        self.assertEqual(c.damage(image, 256, 0, actor), 0)

    def test_power_truncation(self):
        params = (0, 10, 1, 4, 15, 18, 0, 8, 3, 1, 0, 0)
        self.assertEqual(c.power({0x3E0001: 7}, False, params, 1, 5), 72)
        self.assertEqual(c.power({}, True, params, 2, 5), 83)

    def test_target_fixture(self):
        before = bytes([255])*1280
        after = c.fixture(before, 0x2300)
        self.assertEqual(after[:640], before[:640])
        self.assertEqual(after[645:648], bytes([128, 0, 132]))
        self.assertEqual(after[788:790], bytes([1, 0]))
        with self.assertRaises(ValueError):
            c.fixture(before, 0x2080)

    def test_random_call_and_result(self):
        image = bytearray(0x17E63D)
        image[0x20002:0x20005] = bytes.fromhex("202E03")
        image[-1] = 255
        rows = [(0, "rand", 0xC2032E, 0, 1, 100, 4), (0, "rand", 0xC20378, 1, 56, 100)]
        self.assertEqual(c.draws(image, rows)[0]["caller"], "C20002")
        with self.assertRaises(ValueError):
            c.draws(image, rows[:1])
        image[-1] -= 1
        with self.assertRaises(ValueError):
            c.draws(image, rows)
