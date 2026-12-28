"""Private Phase 8C1 controls. No production build imports these tools."""
from functools import lru_cache
import json
from pathlib import Path
from struct import pack_into

from english import layout
from english.build import encoded
from tools.cartridge import require, sha
from research import checked
from research.stress import WINDOWS

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "build/phase8c1"
SOURCE = Path("build/english/english/rs3.sfc")
HERE = Path(__file__).resolve().parent


def read(path):
    return path.read_text() if path.suffix != ".json" else json.loads(path.read_text())


def save(path, data):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, sort_keys=True, indent=2)+"\n")


def seal(rom):
    total = sum(rom) & 65535
    for h in layout.HEADERS:
        pack_into("<HH", rom, h+44, total ^ 65535, total)
    require(sum(rom) & 65535 == total, "Header checksum pair lost its invariant")
    return bytes(rom)


@lru_cache(None)
def inputs():
    require(Path.cwd() == ROOT, "Run from project root")
    stock = checked("build/rs3.sfc").read_bytes()
    image = checked(SOURCE).read_bytes()
    ledger = read(SOURCE.with_name("manifest.json"))["ledger"]
    layout.validate(image, stock)
    for a,b in WINDOWS:
        layout.extent(a,b-a)
        require(any(x <= a < b <= y and owner == "mirror" and kind == "shared"
                    and src == x-layout.SIZE and sha(image[x:y]) == digest
                    and stock[src:src+y-x] == image[x:y]
                    for x,y,owner,kind,src,digest in ledger), "Lost candidate ownership")
    return stock,image,ledger


@lru_cache(None)
def variant(index):
    """One independent address-varying, nonzero mask per range, or all together."""
    stock,image,_ = inputs()
    if index == -1:
        return image
    require(index in range(4), "Unknown substitution")
    clone = bytearray(image)
    for i,(a,b) in enumerate(WINDOWS):
        if index in (i,3):
            for p in range(a,b):
                clone[p] ^= 1 + ((p*73 + (p>>8)*5 + 43*i + index*51) % 255)
    test = seal(clone)
    layout.validate(test, stock)
    for i,(a,b) in enumerate(WINDOWS):
        require(sum(x!=y for x,y in zip(test[a:b],image[a:b])) == (b-a if index in (i,3) else 0),
                "Wrong changed count")
        clone[a:b] = image[a:b]
    require(seal(clone) == image, "Unexpected change outside test range")
    return test
