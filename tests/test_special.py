"""Invented rosters, markets, arithmetic and rejection cases."""
import unittest

from tools import data, special, tables


class SpecialModes(unittest.TestCase):
    def test_taxes(self):
        self.assertEqual(special.levy(100, 80, 10), (79360, 80))
        self.assertEqual(special.levy(100, 80, 20), (158720, 60))
        self.assertEqual(special.levy(100, 80, 40), (317440, 21))
        self.assertEqual(special.levy(1, 255, 20), (0, 0))
        for args in ((256, 1, 10), (1, -1, 20), (1, 1, 30)):
            with self.assertRaises(ValueError):
                special.levy(*args)

    def test_troop_exclusions(self):
        self.assertEqual(special.strength(20, 30, 0, 10), 128)
        self.assertEqual(special.strength(20, 30, 0, 30), 1)
        self.assertEqual(special.strength(20, 30, 20, 0), 66)
        self.assertEqual(special.strength(0, 0, 0, 0), 131)
        with self.assertRaises(ValueError):
            special.strength(10, 10, 11, 0)

    def test_bid_boundaries(self):
        self.assertEqual(special.gauge(65534, 1), (65535, 0))
        self.assertEqual(special.gauge(65534, 2), (65535, 1))
        self.assertEqual(special.gauge(1, 65535), (0, 0))
        self.assertEqual(special.gauge(1, 65534), (0, 255))
        self.assertEqual(special.gauge(32768, 32768), (0, 0))
        with self.assertRaises(ValueError):
            special.gauge(65536, 1)

    def test_market_rank(self):
        def market(ids, amounts, rank=2):
            records = b"".join(bytes([i, 0])+v.to_bytes(6, "little") for i, v in zip(ids, amounts))
            return (1, "rank", 0xC428EB, 3, rank, 20 << 40, int.from_bytes(records, "big"), 3)
        good = market([9, 0, 7], [25, 20, 15])
        self.assertEqual(special.ranking(good), dict(rank=2, competitors=3, value=20))
        for bad in (market([9, 0, 7], [25, 20, 15], 1), market([9, 0, 7], [25, 20, 21]),
                    market([0, 0, 7], [25, 20, 15]), market([9, 0, 7], [25, 21, 15])):
            with self.assertRaises(ValueError):
                special.ranking(bad)

    def test_tournament_choice(self):
        # The function returns the slot to remove.
        self.assertEqual(special.resolve_pair([15, 8], [1, 2], True, None), 2)
        self.assertEqual(special.resolve_pair([8, 15], [1, 2], False, None), 2)
        self.assertEqual(special.resolve_pair([11, 7], [5, 4], False, None), 4)
        self.assertEqual(special.resolve_pair([11, 12], [5, 4], False, 0xFB), 5)
        self.assertEqual(special.resolve_pair([11, 12], [5, 4], False, 0xFC), 4)
        with self.assertRaises(ValueError):
            special.resolve_pair([11, 12], [5, 4], False, None)
        with self.assertRaises(ValueError):
            special.resolve_pair([15, 11], [5, 4], False, 4)

    def test_bracket_shape(self):
        groups = [[[i] for i in (1, 2, 3, 4, 7, 8, 9, 10)],
                  [[1, 2], [0], [3, 4], [5], [7, 8], [6], [9, 10], [11]],
                  [range(i, i+3) for i in range(0, 12, 3)], [range(6), range(6, 12)]]
        raw = b"".join(bytes([240+n])+b"\xff".join(map(bytes, sides))
                       for n, sides in enumerate(groups))+b"\xf4"
        self.assertEqual([len(r) for r in tables.tournament_pairs(raw)], [4, 4, 2, 1])
        swapped = bytearray(raw)
        a, b = raw.index(b"\xf3")+1, raw.index(b"\xf3")+8
        swapped[a], swapped[b] = swapped[b], swapped[a]
        for bad in (raw[:-1], raw+b"\xf4", bytes(swapped), raw[:1]+raw[2:]):
            with self.assertRaises(ValueError):
                tables.tournament_pairs(bad)

    def test_team_slots(self):
        teams = [dict(slot=i, text="い", padding=7) for i in range(16)]
        self.assertEqual(len(data.pack_teams(teams)), 128)
        for bad in (teams[:-1], [dict(teams[0], text="う")]+teams[1:], [teams[1]]+teams[1:]):
            with self.assertRaises(ValueError):
                data.pack_teams(bad)
