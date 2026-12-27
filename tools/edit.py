"""Make one reversible Japanese glyph edit in a private copy."""
import argparse
from dataclasses import dataclass, replace
import json
from pathlib import Path
import struct
import sys

from . import data
from .cartridge import BASE, SHA256, bus, fixture, require, sha, verify
from .events import event_menu_context, event_rebuild, windows
from .events.sfc import event_ranges

# Half-open runs of dialogue. Choices, commands and name substitutions stay locked.
SPEECH = {0x401: ((0x3B08CF, 0x3B08D2), (0x3B08D3, 0x3B08DC)),
          0x846: ((0x3C1430, 0x3C1437), (0x3C1438, 0x3C1440))}
CHECK = 0xFFDC


@dataclass(frozen=True)
class Edit:
    kind: str
    number: int
    offset: int
    before: str
    after: str


PUNCTUATION = Edit("event", 0x846, 0x3C1436, "！", "？")


def event_block(image, change):
    n, p = change.number, change.offset
    require(any(a <= p < b for a, b in SPEECH.get(n, ())), "Menu or unreviewed event is locked")
    _, _, start, end = next(row for row in event_ranges(image) if row[0] == n)

    def read(source):
        ops = event_menu_context.classify_gated(windows.decode(source, start, end))
        require(p in ops and ops[p].glyph, "Expected a glyph boundary")
        return ops

    ops = read(image)
    require(ops[p].code == data.CODES[change.before], "Wrong original event glyph")
    ops[p] = replace(ops[p], code=data.CODES[change.after])
    record = dict(start=start, length=end-start,
                  ops=[[op.code, list(op.args), op.options] for op in ops.values()])
    block = event_rebuild.encode(record)
    require(len(block) == end-start and read(image[:start]+block+image[end:]) == ops,
            "Changed event layout or control flow")
    return start, block


def name_block(image, change):
    n, p = change.number, change.offset
    require(0 <= n < 256 and 0x50 not in (data.CODES[change.before], data.CODES[change.after]),
            "Invalid slot or space edit")
    start = data.NAMES+8*n
    row = data.name_record(n, image[start:start+8])
    pc = start
    for i, char in enumerate(row["text"]):
        if pc == p:
            require(char == change.before, "Wrong original name glyph")
            row["text"] = row["text"][:i]+change.after+row["text"][i+1:]
            return start, data.pack_name(n, row)
        pc += len(data.glyph_bytes(char))
    raise ValueError("Expected a name glyph boundary")


def _apply(image, change):
    """Encode the affected record and regenerate the variant checksum pair."""
    writer = {"name": name_block, "event": event_block}
    require(change.kind in writer, "Unsupported edit type")
    old, new = map(data.glyph_bytes, (change.before, change.after))
    require(len(old) == len(new) and old != new, "Expected one different same-width glyph")
    start, block = writer[change.kind](image, change)
    result = bytearray(image)
    result[start:start+len(block)] = block
    # A complementary pair always contributes 510 to the byte sum.
    checksum = sum(result) & 0xFFFF
    struct.pack_into("<HH", result, CHECK, checksum ^ 0xFFFF, checksum)
    return bytes(result)


def differences(original, variant, change):
    """An independent oracle for the permitted field and header changes."""
    old, new = map(data.glyph_bytes, (change.before, change.after))
    p = change.offset
    require(len(original) == len(variant) and original[p:p+len(old)] == old,
            "Unexpected size or original field")
    expected = bytearray(original)
    expected[p:p+len(old)] = new
    checksum = (struct.unpack_from("<H", original, CHECK+2)[0]+sum(new)-sum(old)) & 0xFFFF
    struct.pack_into("<HH", expected, CHECK, 65535-checksum, checksum)
    require(variant == expected and sum(variant) & 65535 == checksum, "Unexpected variant diff")
    return {bus(i): [f"{original[i]:02X}", f"{variant[i]:02X}"]
            for i in (*range(CHECK, CHECK+4), *range(p, p+len(old))) if original[i] != variant[i]}


def reversible(original, change):
    verify(original)
    variant = _apply(original, change)
    diff = differences(original, variant, change)
    reverse = replace(change, before=change.after, after=change.before)
    restored = _apply(variant, reverse)
    require(restored == original, "Failed reverse edit")
    return variant, dict(input=SHA256, variant=sha(variant), restored=sha(restored), changes=diff)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("kind", choices=("event", "name"))
    parser.add_argument("id", type=lambda v: int(v, 16), help="hex event or name slot")
    parser.add_argument("at", help="canonical bus address, e.g. FC:1436")
    parser.add_argument("before")
    parser.add_argument("after")
    args = parser.parse_args()
    offset = int(args.at.replace(":", ""), 16) - BASE
    change = Edit(args.kind, args.id, offset, args.before, args.after)
    output = Path(__file__).resolve().parents[1] / "build/edits"
    variant, result = reversible(fixture(), change)
    output.mkdir(parents=True, exist_ok=True)
    path = output / (result["variant"] + ".sfc")
    path.write_bytes(variant)
    print(json.dumps(result, indent=2))
    print(f"PASS reversible edit saved to {path}")


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError) as exc:
        sys.exit(f"ERROR: {exc}")
