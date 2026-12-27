"""Private checks on the exact event views, FD records and edit boundaries."""
import copy
import json
import struct
import unittest

from tools import data, edit
from tools.cartridge import fixture, SHA256
from tools.events import event_rebuild as events, sfc, windows


class Archive(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.rom = fixture()
        cls.archive = json.loads(json.dumps(data.extract(cls.rom)))
        cls.events = cls.archive["events"]

    def test_mutable_input_never_reuses_identity(self):
        cart = bytearray(self.rom)
        self.assertTrue(sfc.rev1(cart))
        cart[-1] ^= 1
        self.assertFalse(sfc.rev1(cart))

    def test_all_directory_entries(self):
        blocks, stats = data.produce(self.rom, self.archive)
        self.assertEqual(stats["held"], {})
        self.assertEqual(sum(map(len, blocks.values())), 147719)
        for i, bank in enumerate(sfc.BANKS):
            entries = self.events[1024*i:1024*i+1024]
            words = struct.unpack_from("<1024H", self.rom, bank)
            self.assertEqual(tuple(e["end_word"] for e in entries), words)
            self.assertEqual(sum("empty" in e for e in entries), (50, 159, 138)[i])
            for j, e in enumerate(entries):
                self.assertEqual(e["id"], f"{1024*i+j:03X}")
                self.assertEqual(e.get("empty", False), words[j] == (words[j-1] if j else 0))
        self.assertEqual(sum(len(e.get("grant_jumps", [])) for e in self.events), 18)
        self.assertEqual(self.events[0x853]["grant_jumps"],
                         [[0x3C28AA, 0x3C28B0, 0x323], [0x3C28AC, 0x3C28B0, 0x323]])

    def test_pilot_control_flow(self):
        room, opening = self.events[0x401], self.events[0x846]
        self.assertEqual((room["start"], room["length"]), (0x3B08B4, 70))
        self.assertEqual((opening["start"], opening["length"]), (0x3C1399, 459))
        self.assertEqual(room["ops"][-3:], [[0x2F, [], 2], [windows.DEST, [0x40D], 0],
                                            [0x2E2E, [], 0]])
        view = {r["at"]: r for r in data.preview(room)}
        self.assertEqual(view["FB:08B9"]["args"], ["842"])
        self.assertEqual(view["FB:08F5"]["slots"], ["FB:08F6", "FB:08F8"])
        self.assertEqual(sum(r.get("op") == "option" for r in view.values()), 2)
        view = {r["at"]: r for r in data.preview(opening)}
        self.assertEqual(view["FC:1430"]["text"], "異常なし！")
        self.assertEqual(view["FC:1509"], dict(at="FC:1509", op="name", args=["02"]))
        self.assertEqual(view["FC:1561"]["args"], ["848"])

    def test_same_bytes_cannot_change_semantics(self):
        rows = self.events.copy()
        row = rows[0x401] = copy.deepcopy(rows[0x401])
        row["ops"][-3][2] = 3
        self.assertEqual(events.encode(row), events.encode(self.events[0x401]))
        with self.assertRaisesRegex(ValueError, "metadata"):
            events.produce(self.rom, rows, extended=True)
        rows = self.events.copy()
        rows[0x074] = dict(rows[0x074], end_word=0)
        with self.assertRaisesRegex(ValueError, "end word"):
            events.produce(self.rom, rows, extended=True)

    def test_fd_names_and_aliases(self):
        names = self.archive["names"]
        self.assertEqual(len(names), 256)
        self.assertEqual(len({r["text"] for r in names}), 238)
        self.assertEqual(sum(r["padding"] for r in names), 924)
        self.assertEqual(data.pack_names(names), self.rom[0x3D1480:0x3D1C80])
        self.assertEqual(names[2]["text"], "サラ")
        with self.assertRaises(ValueError):
            data.pack_names(names[::-1])

    def test_battle_directory_numbering(self):
        table = self.archive["battle"]
        self.assertEqual(data.pack_battle(table), self.rom[0x3D9800:0x3D988E])
        rows = table["entries"]
        self.assertEqual([r["slot"] for r in rows if not r["length"]], list(range(46, 50)))
        self.assertEqual([r["start"] for r in rows[46:51]], [0x3D9B3C]*5)
        self.assertEqual(rows[table["special_00"]]["slot"], 50)
        self.assertEqual(rows[-1]["start"]+rows[-1]["length"], 0x3D9CAD)
        for key, value in (("special_00", 0), ("terminal", 0x2AE),
                           ("entries", rows[:46]+rows[50:])):
            with self.assertRaises(ValueError):
                data.pack_battle(dict(table, **{key: value}))

    def test_isolated_edits(self):
        for change in (edit.PUNCTUATION, edit.Edit("event", 0x401, 0x3B08DB, "？", "！"),
                       edit.Edit("event", 0x846, 0x3C1430, "異", "今"),
                       edit.Edit("name", 2, 0x3D1490, "サ", "カ")):
            variant, report = edit.reversible(self.rom, change)
            self.assertEqual(report["restored"], SHA256)
            self.assertNotEqual(variant, self.rom)
            if change == edit.PUNCTUATION:
                self.assertEqual(report["changes"], {"FC:1436": ["EA", "EB"],
                                 "C0:FFDC": ["F4", "F3"], "C0:FFDE": ["0B", "0C"]})
                for p in (0xFFDC, 0x3D9800, 0x3C1436):
                    bad = bytearray(variant)
                    bad[p] ^= 1
                    with self.assertRaisesRegex(ValueError, "variant diff"):
                        edit.differences(self.rom, bad, change)

    def test_unsafe_changes(self):
        for change in (edit.Edit("event", 0x401, 0x3B08E0, "成", "異"),
                       edit.Edit("event", 0x401, 0x3B08F5, "！", "？"),
                       edit.Edit("event", 0xA77, 0x3C0000, "！", "？"),
                       edit.Edit("event", 0x846, 0x3C1431, "異", "今"),
                       edit.Edit("event", 0x846, 0x3C1436, "？", "！"),
                       edit.Edit("event", 0x846, 0x3C1436, "！", "今"),
                       edit.Edit("name", 2, 0x3D1492, "　", "カ"),
                       edit.Edit("battle", 50, 0x3D9864, "！", "？")):
            with self.subTest(change=change), self.assertRaises(ValueError):
                edit.reversible(self.rom, change)
