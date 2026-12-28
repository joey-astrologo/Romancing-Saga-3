"""Clock shifts must not hide changed playback, color or menu data."""
import unittest

from english.movie import cadence
from english.pilot_check import water, pixels


class TimingTests(unittest.TestCase):
    @staticmethod
    def timeline(delay):
        return ([(3939,"clock",0xfcb029,0)]+
                [(4113+delay+i,"movie",0xeaadcc if i else 0xea9601,i)for i in range(750)]+
                [(14636+delay,"clock",0xfcb02b,10456)])

    def test_startup_only(self):
        baseline=cadence(self.timeline(0))
        self.assertEqual(baseline["timing"],cadence(self.timeline(2))["timing"])
        events=self.timeline(1)
        events[300]=(4414,"movie",0xeaadcc,299)
        self.assertNotEqual(baseline["timing"],cadence(events)["timing"])

    def test_bad_clock(self):
        for replacement in ((14639,"clock",0xfcb02b,10456),(14636,"clock",0xfcb02b,10455)):
            events=self.timeline(0)
            events[-1]=replacement
            with self.assertRaises(ValueError):
                cadence(events)
        with self.assertRaises(ValueError):
            cadence(self.timeline(0)[1:])

    def test_palette(self):
        colors=bytes.fromhex("8318a41c6214")
        def row(i,v):
            return (i,"video",0,int.from_bytes(bytes(154)+v+bytes(352),"big"),0)
        samples=[row(i,colors if i<10 else colors[2:]+colors[:2]) for i in range(7,14)]
        self.assertEqual(water(samples,10)[0],10)
        with self.assertRaises(ValueError):
            water(samples,12)
        with self.assertRaises(ValueError):
            water(samples[:3]+[row(i,bytes(6))for i in range(10,14)],10)

    def test_missing_name_or_changed_hold(self):
        frame=bytes(range(256))*717
        samples=dict.fromkeys(("early","spoken","late","hold4","hold5","hold6"),frame)
        pixels("fixed",samples,samples)
        for k in ("spoken","hold5"):
            with self.assertRaises(ValueError):
                pixels("fixed",samples,dict(samples,**{k:frame[:-1]+b"!"}))
