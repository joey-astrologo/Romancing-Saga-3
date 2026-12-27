"""Split an opaque interval for an explicitly reviewed CPU section."""
import argparse
import json
from pathlib import Path

from .cartridge import BANK, ledger, require


def claim(rows, start, end, name, source, kind="cpu"):
    require(0 <= start < end and start // BANK == (end-1) // BANK, "Bad section extent")
    require(name.isidentifier() and all(row.get("name") != name for row in rows), "Bad section name")
    for i, row in enumerate(rows):
        lo, hi = int(row["start"], 16), int(row["end"], 16)
        if lo <= start < end <= hi and row["kind"] == "opaque":
            split = []
            if lo < start:
                split.append(dict(row, end=f"{start:06X}"))
            split.append(dict(start=f"{start:06X}", end=f"{end:06X}", kind=kind,
                              name=name, source=source))
            if end < hi:
                split.append(dict(row, start=f"{end:06X}"))
            return rows[:i]+split+rows[i+1:]
    raise ValueError("New section must fit entirely within one opaque range")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--kind", choices=("cpu", "table"), default="cpu")
    parser.add_argument("source", help="relative path under src")
    parser.add_argument("sections", nargs="+", help="hex file start:end:SectionName")
    args = parser.parse_args()
    root = Path(__file__).resolve().parents[1]
    path = root / "analysis/ownership.json"
    source = root / "src" / args.source
    require(source.resolve().is_relative_to(root / "src") and source.suffix == ".asm",
            "Expected assembly source under src")
    text = source.read_text()
    ledger(path)
    rows = json.loads(path.read_text())
    for item in args.sections:
        lo, hi, name = item.split(":")
        require(f'.SECTION "{name}" FORCE' in text and f"{name}:" in text and
                f"{name}End:" in text, f"Missing section or labels for {name}")
        rows = claim(rows, int(lo, 16), int(hi, 16), name, args.source, args.kind)
    path.write_text("[\n"+",\n".join("  "+json.dumps(row, separators=(",", ":"))
                                     for row in rows)+"\n]\n")
    ledger(path)


if __name__ == "__main__":
    main()
