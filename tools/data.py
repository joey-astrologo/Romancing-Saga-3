"""Typed producers for the Rev 1 event banks and three FD tables."""
import json
from pathlib import Path
import struct

from .cartridge import bus, require, sha, verify
from . import spc
from .resources import archive as resources
from .events import event_rebuild as events, windows
from .events.sfc import BANKS, TABLE

# A schema change, including a same-byte reinterpretation, needs explicit review.
ARCHIVE_SHA = "23e3ea2ebfc3fff606284044fe049f7f8b14c9c3b1b530e577fc09aab7edaa02"
NAMES = 0x3D1480
TEAMS = 0x3D5960
DIRECTORY = 0x3D9800
MESSAGES = 0x3D9A00
GLYPHS = {int(k, 16): v for k, v in json.loads(
    (Path(__file__).resolve().parents[1] / "analysis/pilot-glyphs.json").read_text()).items()}
CODES = {v: k for k, v in GLYPHS.items()}
require(len(GLYPHS) == len(CODES) and all(windows.Op(0, k).glyph and len(v) == 1
        for k, v in GLYPHS.items()), "Ambiguous pilot alphabet")

# Independent inventory of file positions and output sizes, including final ends.
LAYOUT = {TEAMS: ("teams", 16 * 8), NAMES: ("names", 256 * 8), DIRECTORY: ("battle", 71 * 2)}
for bank, length in zip(BANKS, (20439, 63481, 55337)):
    LAYOUT[bank] = ("ends", TABLE)
    LAYOUT[bank+TABLE] = ("events", length)

COMMANDS = {
    windows.CALL: "call", windows.DEST: "destination", 0x10: "local_map", 0x11: "map",
    0x17: "action", 0x1E: "sound", 0x24: "newline", 0x25: "select", 0x26: "option",
    0x27: "end_select", 0x28: "player_window", 0x29: "other_window", 0x2A: "close",
    0x2B: "wait", 0x2C: "pause", 0x2E: "end", 0x2E2E: "inline_end", 0x2F: "dispatch",
    0x32: "goto", 0x33: "if_flag", 0x3C: "position_window", 0x40: "set_byte",
    0x41: "set_word", 0x48: "fill", 0x4A: "name", 0x4B: "speaker", 0x4D: "medium_window",
    0x4E: "skip", 0x4F0C: "fade_in", 0x4F0D: "fade_out", 0x4F24: "change_tail",
    0x4F30: "tail", 0x4F31: "formation", 0x4F37: "flash", 0x4F45: "write_indirect",
}


def name_record(slot, block):
    require(len(block) == 8, "Expected eight-byte name")
    pos, text = 0, ""
    while pos < 8:
        end = pos + (2 if 0x20 <= block[pos] <= 0x23 else 1)
        code = int.from_bytes(block[pos:end], "big")
        require(end <= 8 and code in GLYPHS, f"Invalid name token in slot {slot}")
        text += GLYPHS[code]
        pos = end
    name = text.rstrip(GLYPHS[0x50])
    return dict(slot=slot, text=name, padding=len(text)-len(name))


def glyph_bytes(char):
    require(char in CODES, f"Unknown pilot glyph {char!r}")
    return windows.Op(0, CODES[char]).encode()


def pack_name(slot, row):
    require(0 <= row["padding"] <= 8, "Invalid name padding")
    block = b"".join(map(glyph_bytes, row["text"])) + bytes([0x50])*row["padding"]
    require(name_record(slot, block) == row, f"Noncanonical name {slot}")
    return block


def pack_names(rows):
    require(len(rows) == 256, "Wrong name count")
    return b"".join(pack_name(slot, row) for slot, row in enumerate(rows))


def pack_teams(rows):
    require(len(rows) == 16 and rows[0]["text"] == rows[10]["text"], "Tournament aliases or count")
    return b"".join(pack_name(i, row) for i, row in enumerate(rows))


def battle_directory(rom):
    words = struct.unpack_from("<71H", rom, DIRECTORY)
    require(words[0] == 0 and words[-1] == 0x2AD and words[50] == 0x13C,
            "Changed battle directory anchors")
    rows = []
    for slot, (a, b) in enumerate(zip(words, words[1:])):
        require(a <= b and (a == b) == (46 <= slot < 50), f"Invalid battle slot {slot}")
        rows.append(dict(slot=slot, start=MESSAGES+a, length=b-a))
    return dict(entries=rows, special_00=50, terminal=words[-1])


def pack_battle(directory):
    rows = directory["entries"]
    require(len(rows) == 70 and directory["special_00"] == 50, "Battle numbering changed")
    words = [0]
    for i, row in enumerate(rows):
        size = row["length"]
        require(row["slot"] == i and row["start"] == MESSAGES+words[-1] and
                size >= 0 and (size == 0) == (46 <= i < 50), f"Invalid battle entry {i}")
        words.append(words[-1]+size)
    require(words[50] == 0x13C and words[-1] == directory["terminal"] == 0x2AD,
            "Battle message bounds changed")
    return struct.pack("<71H", *words)


def preview(entry):
    """Human-readable view. The archive retains numeric codes and exact starts."""
    rows, pc = [], entry["start"]
    for code, args, options in entry["ops"]:
        op = windows.Op(pc, code, tuple(args), options)
        if op.glyph:
            if not rows or "text" not in rows[-1]:
                rows.append(dict(at=bus(pc), text=""))
            rows[-1]["text"] += GLYPHS[code]
        else:
            row = dict(at=bus(pc), op=COMMANDS[code])
            if args:
                row["args"] = [f"{k:02X}" for k in args]
            if code in (0x2F, 0x33, 0x4E):
                row["slots"] = [bus(p) for p in op.successors()]
            rows.append(row)
        pc = op.end
    require(pc == entry["start"]+entry["length"], "Wrong preview extent")
    return rows


def extract(rom):
    verify(rom)
    return dict(schema=2, events=events.extract(rom, extended=True),
                names=[name_record(i, rom[p:p+8])
                       for i, p in enumerate(range(NAMES, NAMES+2048, 8))],
                teams=[name_record(i, rom[p:p+8])
                       for i, p in enumerate(range(TEAMS, TEAMS+128, 8))],
                battle=battle_directory(rom))


def produce(rom, archive):
    require(set(archive) == {"schema", "events", "names", "battle", "teams"} and archive["schema"] == 2,
            "Unexpected archive schema")
    blocks, stats = events.produce(rom, archive["events"], extended=True)
    require(not stats["held"] and stats["decoded"] == 2725 and stats["empty"] == 347 and
            stats["instructions"] == 89126, "Incomplete event archive")
    blocks[TEAMS] = pack_teams(archive["teams"])
    blocks[NAMES] = pack_names(archive["names"])
    blocks[DIRECTORY] = pack_battle(archive["battle"])
    require(battle_directory(rom) == archive["battle"], "Battle metadata changed")
    require(blocks.keys() == LAYOUT.keys(), "Unexpected producer set")
    for p, block in blocks.items():
        require(len(block) == LAYOUT[p][1] and block == rom[p:p+len(block)],
                f"Reconstructed data differs at {p:06X}")
    return blocks, stats


ARTIFACTS = ("spc-report.json", "archive.json", "pilot.json", "data.json", "resources.json", "resource-report.json")


def generate(stage, spans, rom):
    spc.generate(stage, spans, rom)
    resources.generate(stage, spans, rom)
    path = stage / "archive.json"
    path.write_text(json.dumps(extract(rom), ensure_ascii=False, sort_keys=True,
                               separators=(",", ":"))+"\n", encoding="utf-8")
    archive = json.loads(path.read_text())
    blocks, stats = produce(rom, archive)
    for span in spans:
        if span.start in blocks:
            (stage / (span.name + ".bin")).write_bytes(blocks[span.start])
    views = {key: preview(archive["events"][int(key, 16)]) for key in ("401", "846")}
    (stage / "pilot.json").write_text(json.dumps(views, ensure_ascii=False, indent=2)+"\n")
    receipt = dict(events=stats, teams=len(archive["teams"]), names=len(archive["names"]), messages=len(archive["battle"]["entries"]),
                   archive=sha(path.read_bytes()), products={bus(p): sha(b) for p, b in blocks.items()})
    (stage / "data.json").write_text(json.dumps(receipt, sort_keys=True, indent=2)+"\n")


def audit(folder, spans, image):
    resources.audit(folder, spans, image)
    actual = {s.start: (s.kind, s.size) for s in spans if s.source == "data.asm"}
    require(actual == LAYOUT, "Data owners disagree with codec boundaries")
    receipt = json.loads((folder / "data.json").read_text())
    require(receipt["archive"] == ARCHIVE_SHA == sha((folder / "archive.json").read_bytes()) and
            receipt["products"] == {bus(p): sha(image[p:p+n]) for p, (_, n) in LAYOUT.items()},
            "Archive or producer hash mismatch")
    return spc.audit(folder, spans, image)
