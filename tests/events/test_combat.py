import unittest

from tools.cartridge import fixture
from tools.combat import accuracy, damage, power


class AttackRecords(unittest.TestCase):
    def test_attack_terms(self):
        rom = fixture()
        terms = (110, 10, 1, 4, 15, 18, 255, 8, 3, 1, 255, 48)
        self.assertEqual(power(rom, False, terms, 1, 5), 72)
        target = bytearray(36)
        target[32:34] = bytes([16, 13])
        self.assertEqual(accuracy(rom, 0x8AF6, terms, target), 110)
        self.assertEqual(damage(rom, 72, 8, target), 48)
        target[32] = 99
        self.assertEqual(accuracy(rom, 0x8AF6, terms, target), 0)
