import unittest
from tools.cartridge import fixture
from tools.resources import actions,archive,enemies,encounters


class Enemies(unittest.TestCase):
    def test_encounter_and_ai(self):
        image = fixture()
        units = [*actions.extract(image),*enemies.extract(image),*encounters.extract(image)]
        archive.layout(units)
        self.assertEqual(sum(u.end-u.start for u in units),20829)
        lookup = {(u.family,u.slot):u for u in units}
        self.assertEqual(lookup["Encounters",242].end,lookup["Encounters",243].start)
        self.assertNotIn("reserve",lookup["Encounters",242].fields)
        self.assertEqual(sum(len(lookup["ActionPages",i].fields["slots"])for i in range(256)),2048)
        for u in units:
            self.assertEqual(u.pack(u.fields),image[u.start:u.end],u.key)
