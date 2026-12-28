import unittest

from tools.trade_rules import directory, field_map, parse


class TradeRules(unittest.TestCase):
    def test_clause_formats(self):
        payload = bytes([5, 0x22, 0xBB, 9, 129, 8, 1, 2, 3, 4, 5, 6, 7, 8, 0])
        records = directory(payload, [0, len(payload)])
        first, second = records[0]["clauses"]
        self.assertEqual(first["args"], (0xBB22, 9))
        self.assertTrue(first["negate"])
        self.assertEqual(first["combine"], "and")
        self.assertEqual(second["args"], (513, 1027, 1541, 2055))
        fields = field_map(records)
        self.assertEqual(fields[0x2F0006], (".dw", 8))
        self.assertEqual(sum(n for _, n in fields.values()), len(payload))

    def test_nested_and_empty(self):
        data = bytes([1, 0, 2, 0, 128, 2, 2, 1])
        self.assertEqual([r["depth"] for r in directory(data, [0, 2, 2, 5, 8])], [1, 0, 2, 3])
        for bad in (1, 2, 3, 4):
            with self.assertRaises(ValueError):
                directory(data[:3]+bytes([bad])+data[4:], [0, 2, 2, 5, 8])

    def test_malformed(self):
        for data in ([11, 0], [1, 2], [8, 0], [0, 1, 9]):
            with self.assertRaises(ValueError):
                parse(bytes(data), 0, len(data))
        with self.assertRaises(ValueError):
            directory(bytes([1, 0]), [0, 2, 1])
