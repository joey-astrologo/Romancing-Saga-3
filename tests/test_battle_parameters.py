"""C2 byte, word and mixed field boundaries, without an input cartridge."""
from pathlib import Path
from struct import pack
from tempfile import TemporaryDirectory
import unittest

from tools.battle_parameters import field, parse
from tools.cartridge import Span
from tools.survey import reviewed


class CombatParameters(unittest.TestCase):
    def test_member_pairs(self):
        rows = [(0, 255, 255), (0, 1, 0), (0, 1, 2), (0, 2, 3), (0, 3, 4)]
        raw = b"".join(pack("<BBBHHH", *ids, *(65535 if j == 255 else 0x2280+128*j for j in ids))
                       for ids in rows)
        self.assertEqual([r["indices"] for r in parse("CombinationRoles", raw)], rows)
        self.assertTrue(field("CombinationRoles", 12, ".dw", 6))
        self.assertFalse(field("CombinationRoles", 9, ".db", 9))
        for bad in (raw[1:], bytes([1])+raw[1:], raw[:-1]+bytes([0])):
            with self.assertRaises(ValueError):
                parse("CombinationRoles", bad)

    def test_bits_and_limits(self):
        self.assertEqual(parse("AutomaticEffectBits", bytes([128, 1, 0, 0, 0, 0, 16])), [0, 15, 51])
        self.assertEqual(parse("StageFiveMessages", bytes([21, 128])),
                         [dict(height=0, message=21), dict(height=4, message=50)])
        for name, bad in (("StageFiveMessages", [0, 255]), ("DropRollMaxima", [0, 16, 32, 64]),
                          ("AutomaticEffectBits", [0]*6+[1]), ("ConditionChoices", [8, 4, 2, 1]),
                          ("EnemyPageThresholds", [9, 5, 4, 3]), ("EnemyRoundBits", [1, 2, 4])):
            with self.subTest(name=name), self.assertRaises(ValueError):
                parse(name, bytes(bad))

    def test_terminated_lists(self):
        for bad in ([1, 20, 1, 20, 255], [1, 20, 2, 20, 0], [1, 20, 255, 20, 255]):
            with self.assertRaises(ValueError):
                parse("AreaRequirements", bytes(bad))
        self.assertTrue(field("AreaRequirements", 4, ".db", 1))
        self.assertFalse(field("AreaRequirements", 0, ".db", 5))

    def test_real_end_name(self):
        with TemporaryDirectory() as tmp:
            p = Path(tmp)
            (p/"rs3.sym").write_text("[labels]\nC2:1234 CheckBattleEnd\nC2:1235 CheckBattleEndEnd\n")
            _, names = reviewed(p, [Span(0x21234, 0x21235, "table", "CheckBattleEnd", "")])
            self.assertEqual(names, {0x21234: "CheckBattleEnd"})
