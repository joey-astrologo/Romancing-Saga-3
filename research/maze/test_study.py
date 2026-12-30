"""Pure synthetic controls, independent of installed games, saves and cores."""
from itertools import permutations
from types import SimpleNamespace
import unittest
from unittest.mock import patch

import numpy as np

from . import closures,patrols,phrases,study_review,vitality


class Geometry(unittest.TestCase):
    def test_first_and_repeat(self):
        a = (1,2)
        points = [(4,2),(4,8),(3,2)]
        encoded = patrols.pack(a,points)
        self.assertEqual(encoded,bytes([4,4,136,130,3]))
        for start,length in ((a,17),(points[-1],15)):
            decoded = patrols.unpack(start,encoded)
            path = patrols.sweep(start,decoded)
            self.assertEqual(path,patrols.sweep(start,points))
            self.assertEqual(len(path),length)
            self.assertEqual(patrols.distance((2,5),path),2)
            self.assertEqual(path[-1],points[-1])

    def test_mixed_axes(self):
        self.assertEqual(patrols.sweep((3,4),[(1,2)]),[(3,4),(3,3),(3,2),(2,2),(1,2)])

    def test_bad_commands(self):
        for bad in ([(0,0)],[(128,1)],[(1,-1)],[(0,1),(0,0)]*128,[]):
            with self.assertRaises(ValueError):
                patrols.pack((0,0),bad)
        for data in (b"",bytes(1),bytes([1]),bytes([1,0,1])):
            with self.assertRaises(ValueError):
                patrols.unpack((0,0),data)

    def test_parser_rejects_pursuit(self):
        source = "".join(f"move_data{i:03x},,,\n,speed,0,\nloop_x,,,\n,mova,4,7\n,goto,loop_x,\n"
                         for i in range(0x300,0x325))
        self.assertEqual(patrols.orders(source)[0x30a],[(4,7)])
        for a,b in (("mova","approach"),("speed,0","speed,1"),("goto,loop_x","goto,loop_y")):
            with self.assertRaises(ValueError):
                patrols.orders(source.replace(a,b,1))

    def test_pursuit(self):
        rows = [f"task 200 {i:X} 90A7 E8CD 1 A 8 140 128 148 198 0".split()
                for i in range(1,11)]
        targets = {167:0xe8cd}
        with self.assertRaises(ValueError):
            patrols.pursuit(rows,200,204,targets)
        rows.append("task 202 5 10A7 E8CD 6 8F 0 140 148 148 198 0".split())
        observed = patrols.pursuit(rows,200,204,targets)
        self.assertEqual(observed[5][1]["delta"],(-8,-80))
        with self.assertRaises(ValueError):
            patrols.pursuit(rows,200,204,{167:0xe982})

    def test_report(self):
        room = SimpleNamespace(reached=np.ones((2,3),dtype=bool),check=lambda p:p)
        hit = dict(cell=[1,1],frame=222,group=145,nearest=0,flags=31,room=901)
        result = dict(routes=[],idle=dict(back=dict(floor_distance=14,landing=(1,2),to_contact=11),
                                           won=dict(to_contact=12)),
                      walks=dict(control=dict(contacts=[hit,hit]),paged=dict(contacts=[])))
        with patch.object(study_review.ground,"read",return_value=room):
            page = study_review.render(result)
        self.assertEqual(page.count("<svg "),5)
        self.assertEqual(page.count('<circle class="control"'),1)
        self.assertEqual(page.count("Playtest *"),2)
        self.assertIn('id="f5" checked',page)
        self.assertNotIn("https:",page)


class Dictionary(unittest.TestCase):
    def test_deterministic(self):
        messages = [b"A"*31,b"BA"*40,b"ABBA"*22,bytes(range(1,230))]
        tab,codes = phrases.train(messages)
        self.assertEqual(tab,phrases.train(messages[::-1])[0])
        self.assertLess(sum(map(len,codes)),sum(map(len,messages)))
        for row,tokens in zip(messages,codes):
            self.assertEqual(phrases.decode(tab,tokens,len(row)),row)

    def test_full_alphabet(self):
        data = bytes(range(1,256))*5
        table,(packed,) = phrases.train([data])
        self.assertEqual(phrases.decode(table,packed,len(data)),data)

    def test_invalid(self):
        for rows in ([],[b""],[bytes([1,0,1])]):
            with self.assertRaises(ValueError):
                phrases.train(rows)
        table,(tokens,) = phrases.train([b"ABC"])
        for data,stream,n in ((table,tokens,2),(table,tokens,4),(table,tokens[:-1],3),
                              (table,b"\xff",1),(table[:-1],tokens,3),(table[:12],tokens,3)):
            with self.assertRaises(ValueError):
                phrases.decode(data,stream,n)

    def test_guarded_fit(self):
        p = 0x402000
        ext = SimpleNamespace(raw=bytes(p+2)+b"Hello",free=[[p+9,p+24]],
                              writes=[(p+2,p+7,"dialogue")])
        self.assertEqual(phrases.capacity(ext,{b"Hello":3},[5])["available"],4)
        self.assertEqual(ext.free,[[p+9,p+24]])
        for items,costs in (({b"Hello":10},[7]),({b"Missing":1},[])):
            with self.assertRaises(ValueError):
                phrases.capacity(ext,items,costs)


class Fixtures(unittest.TestCase):
    def test_flag_operands(self):
        r = closures.Replay({})
        r.call(bytes.fromhex("338c04")).call(bytes.fromhex("378c"))
        self.assertEqual(r.ram[0xf800:r.pos],bytes.fromhex("338c044d4d4d378c4d4d4d4d"))
        self.assertEqual(len(list(permutations(closures.ROUTES))),24)
        with self.assertRaises(ValueError):
            r.call(bytes([0x33,1,2,3]))

    def test_battle_limits(self):
        self.assertEqual(sum(vitality.LOSSES),65535)
        self.assertEqual(len(vitality.GUARD[1]),len(vitality.GUARD[2]))
        for hp,hit in ((0,0),(66666,0),(1,-1),(1,65536)):
            with self.assertRaises(ValueError):
                vitality.exercise(b"","hit",hp,hit)


if __name__=="__main__":
    unittest.main()
