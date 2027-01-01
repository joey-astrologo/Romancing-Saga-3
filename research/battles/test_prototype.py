"""Offline checks. No player files, cartridge, managed input or emulator."""
from unittest import TestCase

from . import prototype, trials, verify
from .playtest import LAUNCHERS


class PrototypeTests(TestCase):
    def test_filter_excludes_routine_and_preserves_mixed_hits(self):
        cart = bytearray(0x3e2d00)
        for i,mask in enumerate((1,2,4,8,16,32,64,128,129,15)):
            cart[0x3e1d04+i*16] = mask
        cart[0x3e1d0a+9*16] = 22
        self.assertEqual(prototype.eligibility(cart), [0,1,2,3,8])

    def test_overlaps_or_unknown_versions_fail_closed(self):
        for edits in ({1:(b"a",b"b"),0:(b"aa",b"cc")},{0:(b"b",b"c")},{0:(b"a",b"cc")}):
            with self.assertRaises(ValueError):
                prototype.apply(b"aaaa",edits)
        with self.assertRaises(ValueError):
            prototype.link(b"unknown")

    def test_delta_and_low_fp(self):
        for name,menu,points in (("reverse","021A4B",2),("crescent","011A",2),
                                 ("none","0304515F",0),("one","0304515F",1)):
            frames = trials.SETUPS[name]["frames"]
            log = [f"menu 1120 {menu} {points}", f"last {frames} 301 4 0 1 0", f"DONE {frames} {name}"]
            verify.battle(name,log)
            for bad in (["menu 1120 0445 2"]+log[1:],log[:-1],log[:1]+["ordered 1220 1"]+log[1:]):
                with self.assertRaises(ValueError):
                    verify.battle(name,bad)

    def test_practice_cleanup_and_caster_order(self):
        log = ["menu 1 0304515F 2 1","fresh 1 0 1 0 FF FF","select 2 51 2"]
        for p,m,t in (("1597","CD","0"),("1588","51","80"),("15A6","CD","0"),
                      ("1588","51","81"),("154C","2","80"),("155B","2","81")):
            log.append(f"move 3 {p} {m} {t} 0 4 2710 2710 3A2")
        log.extend(f"magic 3 {enemy}" for enemy in ("2000","2080","2080","2000"))
        log += ["fresh 4 0 1 0 FF FF","menu 4 0304515F 1 2","last 3670 301 5 2 0","DONE 3670 spells"]
        verify.drill("spells",log)
        for i,line in ((-4,"fresh 4 4 1 0 FF 80"),(-5,"magic 3 2080"),(3,"move 3 1597 CD 0 1 4 2710 2710 3A2")):
            bad = log.copy()
            bad[i] = line
            with self.assertRaises(ValueError):
                verify.drill("spells",bad)

    def test_drills_and_diagnostics_are_separate(self):
        self.assertEqual(set(trials.DRILLS),set(trials.PHOTOS))
        self.assertEqual(set(trials.DRILLS),set(LAUNCHERS))
        self.assertFalse(set(trials.DRILLS) & (set(trials.SETUPS)|set(trials.CONTROLS)))
        self.assertNotIn("matrix",LAUNCHERS)
        self.assertTrue(all(c["proto"] and not c.get("bypass") for c in trials.SETUPS.values()))
