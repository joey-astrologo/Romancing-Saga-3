import unittest
from tools.cartridge import fixture
from tools.resources import gear, skills


class Equipment(unittest.TestCase):
    def test_joins(self):
        image = fixture()
        data = {}
        for source in (gear.views,gear.extract,skills.extract):
            for u in source(image):
                data.setdefault(u.family,{})[u.slot] = u.fields
                self.assertEqual(u.pack(u.fields),image[u.start:u.end])
        gates = {v["action"] for v in data["SparkWeapons"][0]["matches"]}
        gated = {i for i,v in data["PlayerAttacks"].items() if v["priority_flags"]&2}
        self.assertEqual(gated-gates,{13,87})
        prices = {}
        shadowed = []
        for i,v in data["SchoolOffers"].items():
            if prices.setdefault(v["action"],v["price"])!=v["price"]:
                shadowed.append(i)
        self.assertEqual(shadowed,[43,44])
        self.assertEqual(len(data["SharedAttacks"]),len(data["Combinations"]))
        self.assertEqual(len(data["ShopStock"]),40)
        self.assertEqual(len(data["Armor"]),128)
        self.assertEqual(len(data["TechniqueSparks"][0]["sources"]),66)
