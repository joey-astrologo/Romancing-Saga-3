import unittest

from tools.resources import army, bracket, market, strategy
from tools.resources.packing import Reader
from tools.resources.records import decode, encode


class StrategyData(unittest.TestCase):
    def verify(self,schema,raw):
        f = decode(schema,Reader(raw))
        self.assertEqual(encode(schema,f),raw)
        with self.assertRaises(ValueError):
            decode(schema,Reader(raw[:-1]))
        return f

    def test_military(self):
        for schema,size in ((army.initial,34),(army.commander,12),(army.troops,6),
                            (army.caption,16),(army.terrain,128),(army.order,4),(army.diagram,22)):
            self.verify(schema,bytes(size))
        self.verify(army.preset,bytes.fromhex("01 92 95")+bytes(8))
        scenario = bytes(17)+bytes.fromhex("92 95")+bytes(5)+bytes([1,2,1,3,8])*2
        self.verify(army.scenario,scenario)
        with self.assertRaises(ValueError):
            decode(army.scenario,Reader(scenario[:-4]+bytes([60,1,3,8])))
        with self.assertRaises(ValueError):
            decode(army.diagram,Reader(bytes(21)+bytes([192])))

    def test_formation_masks(self):
        raw = bytes(7)+bytes([1,1,0,1,0,0,1,0])
        f = self.verify(army.formation,raw)
        for key in ("placement","leader_squad","squad_count"):
            with self.assertRaises(ValueError):
                encode(army.formation,dict(f,**{key:3}))
        with self.assertRaises(ValueError):
            encode(army.formation,dict(f,groups=[dict(members=2)]))

    def test_scripts(self):
        names = strategy.handlers()
        raw = bytes([34,4,0,255,16,1,2,255,255])
        fields = strategy.decode_program(Reader(raw),[0],names)
        self.assertFalse(fields["commands"][-1]["reachable"])
        self.assertEqual(strategy.assemble(fields,[0],names,0),raw)
        for bad in (bytes([4,1,0]),bytes([96]),bytes([17,255,0,255]),bytes([34,0])):
            with self.assertRaises(ValueError):
                strategy.decode_program(Reader(bad),[0],names)

    def test_market(self):
        for schema,n in ((market.saved,99),(market.firm,8),(market.weight,16),(market.area,32),
                         (market.strategy,32),(market.product,8),(market.outputs,8),(market.factors,16),
                         (market.tactic,8),(market.opening,8),(market.profile,16),(market.supply,2),(market.owner,2)):
            self.verify(schema,bytes(n))
        self.verify(market.location,bytes([0,1,0,0]))
        for schema,data in ((market.firm,bytes([0,0,28])+bytes(5)),(market.outputs,bytes([129])+bytes(7)),
                            (market.supply,bytes([3,0])),(market.owner,bytes([255,0]))):
            with self.assertRaises(ValueError):
                decode(schema,Reader(data))
        with self.assertRaises(ValueError):
            market.boundary(dict(offsets=[2]),[0])
        with self.assertRaises(ValueError):
            market.emit_rules(dict(rules=[[]]*255),[0x4900]*255+[0x4902])

    def test_bracket(self):
        with self.assertRaises(ValueError):
            bracket.draws(dict(positions=[1,1]),[1,2])
        with self.assertRaises(ValueError):
            bracket.assemble(dict(rounds=[[dict(left=[0],right=[1])]]))
        amount = dict(op="FillEventScratch",values=[1,0,0,0],scratch=1,at="a")
        nodes = [amount,dict(op="CheckReserveFunds",at="b"),amount,dict(op="DebitReserveFunds",at="c")]
        source = {"Event_914":dict(script=[dict(op="EventStoreByte",scratch=16,value=v) for v in (1,2,3)]),
                  "Event_95B":dict(script=nodes)}
        self.assertEqual(bracket.treasury(source)["proposal"][0]["amount"],1)
        nodes[2] = dict(amount,values=[2,0,0,0])
        with self.assertRaises(ValueError):
            bracket.treasury(source)
