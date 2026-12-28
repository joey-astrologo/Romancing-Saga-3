import unittest

from tools.battle_rules import field, parse


class BattleRules(unittest.TestCase):
    def test_demo_groups(self):
        roster = b"".join(bytes([240+i, 1, 6, *range(6), *reversed(range(6)), *range(6)]) for i in range(4))
        self.assertEqual(parse("BattleDemoRoster", roster)[0]["placement"], list(range(6)))
        for i in (0, 2, 3, 9, 15):
            with self.assertRaises(ValueError):
                parse("BattleDemoRoster", roster[:i]+bytes([255])+roster[i+1:])
        self.assertTrue(field("BattleDemoRoster", 42, ".db", 3))
        self.assertFalse(field("BattleDemoRoster", 42, ".db", 6))

    def test_property_masks(self):
        unused = bytes([255, 0, 0, 0])*31
        flags = parse("BattleEquipmentProperties", bytes([1, 2, 4, 1])+unused)
        self.assertEqual(flags[0], dict(item=1, flags=1026, schools=1))
        for r in ([255, 1, 0, 0], [1, 0, 8, 0], [1, 0, 0, 64]):
            with self.assertRaises(ValueError):
                parse("BattleEquipmentProperties", bytes(r)+unused)
        self.assertTrue(field("BattleEquipmentProperties", 5, ".dw", 2))
        self.assertFalse(field("BattleEquipmentProperties", 6, ".dw", 2))

    def test_outcome_records(self):
        payload = bytes([2, 0, 1, 6])*9+bytes([255, 255])
        self.assertEqual(parse("BattleEndEffects", payload)[-1], dict(mask=2, parameters=[1, 6]))
        for bad in (payload[:-1], payload[:-1]+bytes([0]), bytes([3])+payload[1:],
                    bytes([0])+payload[1:], bytes([1, 0, 3])+payload[3:]):
            with self.assertRaises(ValueError):
                parse("BattleEndEffects", bad)
        self.assertTrue(field("BattleEndEffects", 36, ".dw", 2))
        self.assertFalse(field("BattleEndEffects", 36, ".db", 2))

    def test_single_byte_records(self):
        valid = bytes([1, 0, 3, 2])
        self.assertEqual(parse("BattleOppositeFacings", valid), list(valid))
        for name, data in (("BattleOppositeFacings", bytes([2, 0, 3, 1])),
                           ("BattleClearByte", bytes([1])), ("BattleClassMasks", bytes(6)),
                           ("BattleEnemyLevels", bytes([32])*6), ("BattleImmunityMasks", bytes(10)),
                           ("BattleRoundMasks", bytes([255])*11), ("BattleSavedFields", bytes(range(20)))):
            with self.subTest(name=name), self.assertRaises(ValueError):
                parse(name, data)

    def test_alternate_action_domain(self):
        from tools.battle_rules import action_fields
        data = bytearray(14*256)
        data[11] = 160
        data[26] = 15
        self.assertEqual(action_fields(data, 14), dict(environment=[0, 32], category_above_ten=[1]))
        for bad in (4, 40, 255):
            data[11] = bad
            with self.assertRaises(ValueError):
                action_fields(data, 14)
        with self.assertRaises(ValueError):
            action_fields(data[:-1], 14)

    def test_disabled_battle_slots(self):
        from tools.battle_rules import live_slot
        for name, hole in (("EffectStatHandlers", 5), ("CombinationHandlers", 10)):
            self.assertFalse(live_slot(name, hole, 65535))
            self.assertTrue(live_slot(name, 0, 456))
            with self.assertRaises(ValueError):
                live_slot(name, hole, 456)
            with self.assertRaises(ValueError):
                live_slot(name, 0, 65535)

    def test_weapon_defaults(self):
        from tools.battle_rules import weapon_defaults
        classes = bytearray([255]*96)
        records = bytearray(14*256)
        classes[3] = 8
        records[8*14+12] = 15
        records[8*14+10] = 4
        rows = weapon_defaults(classes, records)
        self.assertEqual(rows[1], dict(group=8, action=8, effect=4, category=15))
        self.assertEqual(rows[0]["action"], 0)
        for bad in (5, 52, 255):
            records[8*14+10] = bad
            with self.assertRaises(ValueError):
                weapon_defaults(classes, records)
        records[8*14+10] = 4
        with self.assertRaises(ValueError):
            weapon_defaults(bytes(96), records)
