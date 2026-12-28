"""Disposable perturbation of *candidates*, never an allocator."""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from struct import pack_into
import json

from english import layout
from english.exchange import ACTORS, ALT, WHEN
from english.replay import run
from tools.cartridge import sha
from tools.review import exchange, platforms
from . import checked, require, write

WINDOWS = [(0x402000, 0x408000), (0x440000, 0x445f00), (0x4d0000, 0x4d5800)]


def scramble(image, stock, ledger, windows):
    layout.validate(image, stock)
    clone = bytearray(image)
    for a, b in windows:
        layout.extent(a, b-a)
        require(0x40 <= a >> 16 < 0x70 and ((b-1) & 65535) < 32768, "Outside low test window")
        require(a >> 16 != 0x43, "Item dictionary reservation")
        require(any(x <= a < b <= y and name == "mirror" and kind == "shared"
                    for x, y, name, kind, *_ in ledger), "Not one shared mirror")
        require(clone[a:b] == stock[a-layout.SIZE:b-layout.SIZE], "Not original mirror bytes")
        for i in range(a, b):
            clone[i] ^= 0xa5
    total = sum(clone) & 65535
    for h in layout.HEADERS:
        pack_into("<HH", clone, h+44, total ^ 65535, total)
    layout.validate(clone, stock)
    return bytes(clone)


def compare(slot, images):
    at = ALT.get(slot, WHEN[slot])
    end = at + (2080 if slot == 7 else 790)
    keys = platforms.buttons(slot, at, end)
    times = [60, 180, 600, 3000, at, at+320, end]
    a, b = [run(image, end, keys, times, times) for image in images]
    for record in (a, b):
        require(record["core"] == "Snes9x" and all(set(record[k]) == set(times)
                for k in ("ram", "vram", "video")), "Missing Snes9x checkpoints")
    require(a["ram"][at][0xf000] == ACTORS[slot], "Wrong protagonist")
    for i in range(3 if slot == 7 else 1):
        exchange.stored(a["save"], i)
    for field in ("ram", "vram", "video", "save"):
        require(a[field] == b[field], f"Perturbation differed in {field} on route {slot}")
    print(f"Route {slot} matched through {end}")
    return dict(slot=slot, frames=times, save=sha(a["save"]), core=a["core"])


def main():
    source = checked("build/english/english/rs3.sfc")
    ledger = json.loads(source.with_name("manifest.json").read_text())["ledger"]
    image = source.read_bytes()
    stock = checked("build/rs3.sfc").read_bytes()
    variant = scramble(image, stock, ledger, WINDOWS)
    with ThreadPoolExecutor(2) as pool:
        results = list(pool.map(lambda i: compare(i, (image, variant)), range(8)))
    write("stress", dict(source=sha(image), probe=sha(variant), spans=WINDOWS, results=results))


if __name__ == "__main__":
    main()
