from collections import defaultdict
from pathlib import Path
import unittest

from tools.cartridge import fixture,ledger
from tools.events import symbolic as vm


class ScriptViews(unittest.TestCase):
    def test_reencode(self):
        image = fixture()
        rows = vm.events.extract(image,extended=True)
        ops = vm.directory(rows,image)[0]
        names = vm.dictionary(image,ledger(Path("analysis/ownership.json")))
        commands = vm.invert(names[0],{op.code for _,op in ops.values() if not op.glyph})
        actions = vm.invert(names[1],{op.args[0] for _,op in ops.values() if op.code==23})
        self.assertEqual((len(commands),len(actions)),(121,72))
        forms = vm.events.supplemental(image)
        by_id = defaultdict(list)
        for number,op in ops.values():
            by_id[number].append(op)
        for i,r in enumerate(rows):
            view = vm.unpack(r,by_id[i],names)
            p = r["start"]
            self.assertEqual(vm.pack(view,p,(commands,actions),forms),image[p:p+r["length"]])
            if "loop" in view["context"]:
                with self.assertRaises(ValueError):
                    vm.checked_script(dict(view,context={}),view,p,(commands,actions),forms)
