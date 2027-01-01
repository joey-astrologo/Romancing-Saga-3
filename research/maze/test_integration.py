"""Offline guards for the integration pass. No game, emulator or user saves."""
import unittest
from . import integration, integration_guide, journey, journey_pad, starts, summit


def cases(kind):
    script = kind()
    for label in ("sphinx","wish","family","child","woods","summit"):
        script.ref(label)
    script.names = [f"{i:02x}"*8 for i in range(8)]
    return starts.cases(script)


class Integration(unittest.TestCase):
    def test_stable_starts(self):
        current = cases(integration.Script)
        old = cases(summit.Script)
        self.assertEqual(list(current),list(integration_guide.HELP))
        self.assertEqual(list(current.items())[:60],list(old.items()))
        self.assertEqual(len(current),67)
        self.assertEqual([current[k].name for k in integration.KEYS],[f"{i:02x}"*8 for i in range(8)])
        self.assertEqual((current["lance"].x,current["lance"].gate),(39,5))

    def test_new_leads(self):
        for start in cases(integration.Script).values():
            if start.captain<0:
                continue
            body = bytearray([255])*2730
            body[2:248:41] = bytes((0,1,2,3,4,6))
            body[3:249:41] = bytes((1,4,5,3,6,0))
            body[0x2e3],body[0x313] = 7,5
            integration.position(body,start,starts.ACTORS)
            i = start.captain
            self.assertEqual(body[2],i)
            self.assertEqual(body[starts.ACTORS+19],integration.PORTRAITS[i])
            party = list(body[2:248:41])
            self.assertEqual(len(set(party)),6)
            self.assertNotIn(i,body[0x2e3:0x6d3:48])
            self.assertEqual(body[0x205:0x209].hex(),"".join(
                "c" if n==i else "a" if n in party else "0" for n in range(8)))

    def test_pad(self):
        pad = journey_pad.Pad({"paths":{901:{128:"left"},1901:{128:"right"}}})
        w = bytearray(65536)
        w[0xd0a7:0xd0a9] = (901).to_bytes(2,"little")
        w[0xd9ac] = 8
        w[0x1300:0x1303] = bytes.fromhex("b100ff")
        self.assertEqual(pad.buttons(5500,bytes(w),0),64)
        self.assertEqual(pad.buttons(5503,bytes(w),0),0)
        w[0xf505] = 16
        self.assertEqual(pad.buttons(5512,bytes(w),0),128)
        w[0x76] = 1
        self.assertEqual(pad.buttons(5530,bytes(w),0),256)
        self.assertEqual(pad.buttons(166000,bytes(w),32),32)

    def test_order(self):
        self.assertEqual([n for n in journey.ROOMS if 897<=n<=917 and n not in (901,906,911,916,917)],
                         [n for n in range(897,917) if (n-896)%5])
        self.assertEqual(journey.ROOMS[-3:],[917,41,917])
        self.assertEqual([n for n,_ in journey.BOSSES],list(range(176,182)))
