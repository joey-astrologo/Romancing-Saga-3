"""Physical ownership and identity for the headerless Japanese revision."""
import hashlib
import json
import os
from pathlib import Path
import struct
from dataclasses import dataclass


SIZE = 0x400000
BANK = 0x10000
BASE = 0xC00000
SHA256 = "3efa91f18cc6cd012bc213ff421813c113df51e62f68180cc54c782f21616897"


def require(condition, message):
    if not condition:
        raise ValueError(message)


def sha(data):
    return hashlib.sha256(data).hexdigest()


def bus(offset):
    require(0 <= offset < SIZE, f"Invalid file offset {offset:X}")
    return f"{0xC0 + offset // BANK:02X}:{offset % BANK:04X}"


def physical(address):
    require(0 <= address <= 0xFFFFFF, f"Invalid bus address {address:X}")
    bank, word = divmod(address, BANK)
    require(bank not in (0x7E, 0x7F) and (bank & 0x40 or word >= 0x8000),
            f"Non-ROM bus address {address:06X}")
    return address & (SIZE - 1)


def validate_header(image):
    # Independent field model for the two data sections, including reserved bytes.
    fmt = struct.Struct("<2s4s7sBBB21s7B2H16H")
    vectors = [0xFFFF] * 16
    vectors[5], vectors[7], vectors[14] = 0xFF07, 0xFF0A, 0xFF00
    expected = (b"C3", b"AL3J", bytes(7), 0, 0, 0, b"ROMANCING SAGA3".ljust(21),
                0x31, 2, 12, 3, 0, 0x33, 1, 0x79F4, 0x860B, *vectors)
    fields = fmt.unpack_from(image, 0xFFB0)
    require(fields == expected and fmt.pack(*fields) == image[0xFFB0:BANK],
            "Unexpected header, revision or vectors")
    require(sum(image) & 0xFFFF == fields[15], "Invalid cartridge checksum")


def verify(image):
    require(len(image) == SIZE,
            f"Expected {SIZE} bytes (headerless JP Rev 1), got {len(image)}")
    digest = sha(image)
    require(digest == SHA256, f"Expected JP Rev 1 SHA-256 {SHA256}, got {digest}")
    validate_header(image)


@dataclass(frozen=True)
class Span:
    start: int
    end: int
    kind: str
    name: str
    source: str

    @property
    def size(self):
        return self.end - self.start


def ledger(path):
    """Split explicit opaque runs at bank boundaries. Never infer missing bytes."""
    return partition(json.loads(path.read_text()))


def partition(rows):
    spans = []
    cursor = 0
    names = set()
    for row in rows:
        start, end = int(row["start"], 16), int(row["end"], 16)
        kind = row["kind"]
        require(start == cursor, f"Gap or overlap at {cursor:06X}, got {start:06X}")
        require(start < end <= SIZE, f"Invalid end {end:06X}")
        require(kind in ("cpu", "table", "header", "vectors", "opaque", "events", "ends", "names", "teams", "battle", "resource", "spc", "spc_table", "replica"), f"Invalid producer {kind}")
        while start < end:
            stop = min(end, (start // BANK + 1) * BANK)
            if kind == "opaque":
                require(set(row) == {"start", "end", "kind"}, "Unexpected opaque attributes")
                name, source = f"Raw_{start:06X}", "opaque.asm"
            else:
                require(stop == end, "Split reviewed sections at bank boundaries")
                require(set(row) == {"start", "end", "kind", "name", "source"}, "Unexpected owner fields")
                name, source = row["name"], row["source"]
                require(source != "opaque.asm" and (source == "resources.asm") == (kind in ("resource","spc","spc_table","replica")) and
                        (source == "data.asm") == (kind in ("events", "ends", "names", "teams", "battle")),
                        "Wrong producer source")
                require(name.isidentifier() and source.endswith(".asm") and
                        not source.startswith("/") and ".." not in source, "Invalid source")
            require(name not in names, f"Duplicate owner {name}")
            names.add(name)
            spans.append(Span(start, stop, kind, name, source))
            start = stop
        cursor = end
    require(cursor == SIZE, f"Missing bytes from {cursor:06X}")
    return spans


def compare(original, linked, spans):
    if linked != original:
        offset = next((i for i, pair in enumerate(zip(original, linked)) if pair[0] != pair[1]),
                      min(len(original), len(linked)))
        if offset == SIZE:
            raise ValueError(f"Trailing bytes at {offset:06X}, output size {len(linked)}")
        owner = next(s for s in spans if s.start <= offset < s.end)
        actual = f"{linked[offset]:02X}" if offset < len(linked) else "EOF"
        raise ValueError(f"Mismatch at {offset:06X} ({bus(offset)}) in {owner.name} "
                         f"[{owner.start:06X},{owner.end:06X}): "
                         f"expected {original[offset]:02X}, got {actual}")
    verify(linked)


def input_path():
    path = os.environ.get("ROM")
    require(path, "Specify ROM='/path/to/private JP Rev 1.sfc'")
    source = Path(path).expanduser().resolve()
    output = Path(__file__).resolve().parents[1] / "build"
    require(output.resolve() not in source.parents, "Keep private input outside build/")
    require(source.is_file() and source.stat().st_size == SIZE,
            f"Expected a {SIZE}-byte headerless JP Rev 1 file at {source}")
    return source


def fixture():
    """Load the explicitly supplied Rev 1 input before any private test."""
    image = input_path().read_bytes()
    verify(image)
    return image
