"""Inventory direct, unindexed stores into each interrupt pointer byte.

A pattern match is not a classification. DBR, indexed and indirect accesses
need separate proof. Preserve unowned matches in the report.
"""
from collections import Counter
import re

from .cartridge import BASE, bus, require
from .survey import reviewed

STORES = re.compile(rb"(?=([\x8c-\x8e\x9c][\x00-\x05]\x13|"
                    rb"\x8f[\x00-\x05]\x13[\x00-\x3f\x7e\x80-\xbf]))")

# Explicitly reviewed entries and RTI sites. The same target can serve both slots.
EXITS = {
    0xFF00B1: 0xFF030C, 0xC5F3C5: 0xC5F50F, 0xC0CF98: 0xC0CFCD,
    0xC1CEE0: 0xC1D107, 0xC33586: 0xC335E7, 0xC3476F: 0xC347DB,
    0xC3FC62: 0xC3FCBC, 0xC4407A: 0xC44164, 0xC44165: 0xC44165,
    0xC51D85: 0xC51F15, 0xEAB2E3: 0xEAB4AC, 0xFEA032: 0xFEA0B1,
    0xFEA0B2: 0xFEA0C8, 0xFF9614: 0xFF9655,
}


def scan(image, instructions):
    for match in STORES.finditer(image):
        p, raw = match.start(), match[1]
        if (p & 65535)+len(raw) > 65536:
            continue
        yield dict(pc=bus(p), reviewed=instructions.get(p) == len(raw), byte=raw[1],
                   bank="DBR" if len(raw) == 3 else f"{raw[3]:02X}")


def inventory(output, spans, image, report):
    instructions, labels = reviewed(output, spans)
    stores = list(scan(image, instructions))
    targets = []
    hits = Counter(int(e["target"], 16) for e in report["nmi"])
    for pc, ret in sorted(EXITS.items()):
        require(pc-BASE in instructions and ret-BASE in instructions and image[ret-BASE] == 0x40,
                f"Missing handler or RTI at {pc:06X}")
        targets.append(dict(entry=f"{pc:06X}", label=labels[pc-BASE], rti=f"{ret:06X}",
                            observed=hits[pc]))
    return dict(entries=targets, direct_stores=stores)
