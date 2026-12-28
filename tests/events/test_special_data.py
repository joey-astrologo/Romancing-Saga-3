import unittest
from collections import defaultdict
from tools.cartridge import fixture
from tools.resources import army, market, market_checks, bracket


class SpecialData(unittest.TestCase):
    def test_all(self):
        image = fixture()
        data = defaultdict(dict)
        for source in (army.extract,market.extract,market.views,bracket.views):
            for u in source(image):
                self.assertEqual(u.pack(u.fields),image[u.start:u.end])
                data[u.family][u.slot] = u
        report = market_checks.validate(image,data)
        self.assertEqual((len(report["only_list"]),len(report["only_hint"])),(21,45))
        program = data["ArmyScript"][0].fields["commands"]
        self.assertEqual((len(program),sum(c["reachable"] for c in program)),(3010,2915))
        self.assertEqual(len(data["Squads"]),28)
        self.assertEqual(data["ArmyScenarios"][15].end,data["ArmyScenarios"][16].start)
        self.assertEqual(data["ArmyScenarios"][16].fields["type_mask"],0)
        self.assertEqual(len(data["MarketRules"][0].fields["rules"]),255)
