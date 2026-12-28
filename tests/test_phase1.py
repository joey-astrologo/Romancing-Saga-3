"""ROM-free checks for the ownership, mapping and reporting contracts."""
import json
from pathlib import Path
import tempfile
import unittest

from tools import audit, cartridge as cart, check_files, smoke
from tools.build import ROOT, binary_source


class Mapping(unittest.TestCase):
    def test_reset_mirrors(self):
        for bank in (0x00, 0x40, 0x80, 0xC0):
            self.assertEqual(cart.physical(bank << 16 | 0xFF00), 0xFF00)

    def test_all_bank_edges(self):
        for bank in range(64):
            for pos in (0, 0x7FFF, 0x8000, 0xFFFF):
                offset = bank * cart.BANK + pos
                canonical = int(cart.bus(offset).replace(":", ""), 16)
                self.assertEqual(canonical, cart.BASE + offset)
                self.assertEqual(cart.physical(canonical), offset)
                if bank < 62:
                    self.assertEqual(cart.physical(0x400000 + offset), offset)
                if pos >= 0x8000:
                    self.assertEqual(cart.physical(offset), offset)
                    self.assertEqual(cart.physical(offset + 0x800000), offset)
        self.assertEqual(cart.physical(0xFD1480), 0x3D1480)

    def test_non_rom(self):
        for addr in (-1, 0x1000000, 0x1300, 0x802100, 0x306000, 0x7EFFFF, 0x7FFFFF):
            with self.assertRaises(ValueError):
                cart.physical(addr)
        for offset in (-1, cart.SIZE):
            with self.assertRaises(ValueError):
                cart.bus(offset)


class Ownership(unittest.TestCase):
    path = ROOT / "analysis/ownership.json"

    def test_partition(self):
        spans = cart.ledger(self.path)
        raw = [s for s in spans if s.kind == "opaque"]
        self.assertLessEqual(sum(s.size for s in raw), 4046493)
        self.assertEqual(binary_source(spans, "opaque.asm").count(".INCBIN"), len(raw))
        from tools.tables import LAYOUTS, extent
        table_size = sum(extent(name) for name in LAYOUTS)
        self.assertEqual(sum(s.size for s in spans if s.kind == "table"), table_size)
        assets = [s for s in spans if s.kind == "resource"]
        driver = [s for s in spans if s.kind in ("spc","spc_table")]
        self.assertEqual(sum(s.size for s in driver), 6912+630)
        copies = [s for s in spans if s.kind=="replica"]
        self.assertEqual(sum(s.size for s in copies),17675+1088)
        self.assertEqual(binary_source(spans,"resources.asm").count(".INCBIN"), len(assets+driver+copies))
        self.assertGreaterEqual(sum(s.size for s in assets), 190374)
        self.assertEqual(sum(s.size for s in spans if s.kind == "cpu"),
                         cart.SIZE - sum(s.size for s in raw+assets+driver+copies) - 147799 - table_size)
        for n in range(64):
            self.assertEqual(sum(s.size for s in spans if s.start // cart.BANK == n), cart.BANK)

    def test_reject_bad_ownership(self):
        for i, key, value in [(0, "end", "000024"), (0, "end", "000026"),
                              (0, "start", "C00000"), (2, "name", "NativeIrq"),
                              (1, "kind", "unknown"), (1, "end", "000025"),
                              (-1, "end", "3FFFFF"), (-1, "end", "400001")]:
            with self.subTest(i=i, field=key, value=value), tempfile.TemporaryDirectory() as tmp:
                rows = json.loads(self.path.read_text())
                rows[i][key] = value
                p = Path(tmp) / "bad.json"
                p.write_text(json.dumps(rows))
                with self.assertRaises(ValueError):
                    cart.ledger(p)

    def test_symbol_and_section_bounds(self):
        span = cart.Span(0xFF00, 0xFF01, "cpu", "Entry", "code.asm")
        text = "[labels]\nc0:ff00 Entry\nc0:ff01 EntryEnd\n[sections]\n0000ff00 c0:ff00 ff00 00000001 Entry"
        audit.check_symbols(text, [span])
        for bad in (text.replace("ff01", "ff02"), text.replace("00000001", "00000000"),
                    text.replace("c0:", "00:"), text + "\n0000ff00 c0:ff00 ff00 00000001 Other"):
            with self.assertRaises(ValueError):
                audit.check_symbols(bad, [span])

    def test_raw_reclassification_and_listing_gaps(self):
        span = cart.Span(0, 1, "cpu", "entry", "code.asm")
        image = bytes([0x78])
        for token, kind in [("sei", "cpu"), (".db", "opaque")]:
            self.assertEqual(audit.classify(span, {0: (token, image)}, image), {kind: 1})
        for invalid in ({}, {0: ("clc", image)}, {0: ("sei", b"\xff")}):
            with self.assertRaises(ValueError):
                audit.classify(span, invalid, image)

    def test_mismatch_reports_owner(self):
        with self.assertRaisesRegex(ValueError, "00FF04 .*C0:FF04.*ResetEntry"):
            cart.compare(bytes(0xFF05), bytes(0xFF04) + b"\x01", cart.ledger(self.path))


class Guards(unittest.TestCase):
    def test_size_and_digest(self):
        for n in (cart.SIZE - 1, cart.SIZE, cart.SIZE + 512, 2 * cart.SIZE):
            with self.assertRaises(ValueError):
                cart.verify(bytes(n))

    def test_private_payloads(self):
        check_files.check(Path("docs/notes.md"), b"Test evidence")
        for name, data in [("build/out.md", b"local"), ("rom.SFC", b"x"),
                           ("main.asm", b'.incbin "rom"'), ("secret.md", b"PK\x03\x04"),
                           ("image.py", bytes(15)), ("a.md", b"f" * 1024),
                           ("screenshots/battle.png", b"changed"),
                           ("screenshots/other.png", b"unreviewed")]:
            with self.assertRaises(ValueError):
                check_files.check(Path(name), data)

    def test_instruction_operands_and_literal_dumps(self):
        path = Path("src/code/probe.asm")
        code = b"    lda.b #$01\n    sta.b $02\n"*300
        check_files.check(path, code)
        for extra in (b".DB $02\n"*512, b"    lda.b #$01, $02\n"*512,
                      b"; $01\n"*512, b'.incbin "a"'):
            with self.assertRaises(ValueError):
                check_files.check(path, code+extra)

    def test_status_comparison_is_narrow(self):
        def row(frame, flags):
            return list(smoke.comparable(f"exec\t{frame}\t00FF07\tDC\t00FF07\t{flags}"))
        self.assertEqual(row(149, "24"), row(149, "A7"))
        self.assertNotEqual(row(148, "24"), row(148, "A7"))
        self.assertNotEqual(row(149, "24"), row(149, "04"))

    def test_synthetic_nmi(self):
        # Exercise late cold-boot variation independently of an emulator or file.
        def pair(value, dest="FF00B1"):
            return (f"exec\t149\t00FF07\tDC\t00FF07\t{value}\t0\t00\t1C00\n"
                    "slots\tFF00B1\tFF00B1\n"
                    f"exec\t149\t{dest}\t08\tFF00B1\t{value}\t0\t00\t1C00")
        self.assertEqual(list(smoke.comparable(pair("25"))), list(smoke.comparable(pair("A4"))))
        self.assertNotEqual(list(smoke.comparable(pair("25"))),
                            list(smoke.comparable(pair("25", "FF00B2"))))

    def test_incomplete_boot(self):
        for bad in ("", "done\t180\n", "exec\t0\tC0FF00\ndone\t180\n"):
            with self.assertRaises(ValueError):
                smoke.validate(bad)
