"""Offline fourth relay invariants. No ROM, controller or reference database needed."""
from pathlib import Path
from struct import unpack_from
from tempfile import TemporaryDirectory
from types import SimpleNamespace
import json
import unittest
from unittest.mock import patch

from . import dialogue, encounters, episode, formations, fourth, library, playtest, revision, starts


class Fourth(unittest.TestCase):
    def test_groups(self):
        roster = set(encounters.FOURTH)
        self.assertEqual(len(roster),19)
        self.assertFalse(roster.intersection(encounters.SCRIPTS+encounters.SECOND+encounters.THIRD))
        self.assertEqual({n-6400 for n in roster if n!=6580},
                         set(fourth.POSITIONS)-set(fourth.third.POSITIONS))
        row = dict(floor=20,slot=10,group=255,sequence=6,path=[(3,1),(4,1)])
        data = revision.directory([row])
        self.assertEqual(unpack_from("<H",data,628),(640,))
        self.assertEqual(data[640:],bytes((255,6,4,3,1,4,1)))
        for edit in [dict(floor=21),dict(slot=15),dict(group=180),dict(group=249)]:
            with self.assertRaises(ValueError):
                revision.directory([dict(row,**edit)])

    def test_dispatch(self):
        vm = fourth.Script()
        vm.versions("test",lambda n:bytes([n//2,46]))
        lib = library.Library([b"abc",episode.END]+[bytes((90,n)) for n in range(238)])
        lib.intern(b"shared tail")
        vm.link_variants(lib)
        body = vm.blocks["test"]
        self.assertEqual(body[:2],b"\x4e\xf0")
        self.assertEqual(unpack_from("<8H",body,2),tuple(241+i//2 for i in range(8)))
        self.assertEqual(len(lib.entries),245)
        self.assertEqual(len(fourth.LINES),12)

    def test_overlay(self):
        bg = bytearray(36)
        bg[3:5] = bytes((1,1))
        bg[35] = 64
        data = bytes.fromhex("400a420c600e620a")
        self.assertEqual(list(formations.cells(bg,data)),
            [(0,0,0x3440),(1,0,0x3842),(0,1,0x3c60),(1,1,0x3462)])
        for bad in (None,b"",bytes(8)):
            with self.assertRaises(ValueError):
                list(formations.cells(bg,bad))

    def test_dialogue(self):
        log = []
        with patch.object(dialogue,"presets",return_value={3:"L",4:"M"}), \
                patch.object(dialogue,"font",return_value=SimpleNamespace(size=lambda s:len(s)*6)), \
                patch.object(dialogue,"line",side_effect=lambda s:s.encode()):
            with dialogue.measured(log):
                self.assertTrue(dialogue.speech("Short.",(1,)).startswith(b"\x4f\x1a"))
                self.assertTrue(dialogue.speech("Short.",(4,)).startswith(b"\x4d"))
                self.assertTrue(dialogue.speech("Short.",(3,)).startswith(b"\x28"))
                dialogue.speech("one "*13)
                dialogue.speech("one "*40)
            self.assertTrue(dialogue.speech("Short.").startswith(b"\x28"))
        self.assertEqual([r[2] for r in log],list("SMLML"))
        self.assertEqual(log[-1][3],2)

    def test_keys(self):
        names = [bytes([i]*8).hex() for i in range(8)]
        vm = SimpleNamespace(labels=dict(sphinx=1,wish=2,family=3,child=4,woods=5),
                             fixed_patrols=True,second=True,third=True,fourth=True,names=names)
        cases = starts.cases(vm)
        self.assertEqual(len(cases),51)
        for i,key in [(29,"sarah"),(33,"boy-away"),(34,"boy-member"),(39,"point3"),
                      (42,"woods-away"),(48,"point4"),(50,"woods-sarah")]:
            self.assertEqual(list(cases)[i],key)
            self.assertTrue(cases[key].sword_arts)
        self.assertFalse(cases["zahhak-loss"].strong)
        self.assertEqual(cases["sarah"].name,cases["woods-sarah"].name)
        self.assertEqual(cases["sarah"].name,names[2])
        self.assertEqual(cases["point4"].fourth,198)

    def test_port_whitelist(self):
        with TemporaryDirectory() as tmp,patch.object(Path,"home",return_value=Path(tmp)):
            self.assertEqual(playtest.controllers(),{})
            f = Path(tmp)/playtest.PROFILE/"settings.json"
            f.parent.mkdir(parents=True)
            port = {"Mapping1":{"A":"X"},"Type":"SnesController"}
            data = dict(Debug={},Snes=dict(Port1=dict(**port,unrelated=12),Port2=port,Video=9))
            f.write_text(json.dumps(data),encoding="utf-8-sig")
            original = f.read_bytes()
            self.assertEqual(playtest.controllers(),dict(Port1=port,Port2=port))
            self.assertEqual(original,f.read_bytes())
