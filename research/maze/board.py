"""8G1c. Disposable descriptors and graphics for the actual field reader."""
from dataclasses import dataclass
import json

import numpy as np
from PIL import Image

from enhanced.tests import media, probe
from research import require
from research.c1 import seal
from tools import field_maps
from tools.resources import background, layouts, maps, tiles
from tools.resources.packing import Reader
from . import OUTPUT, depth, native, verify


@dataclass
class Room:
    number: int
    palettes: bytes
    pages: bytes
    layers: list
    exits: tuple = ()
    terrain: bytes = b""
    reference: tuple = ()
    art: dict = None
    bounds: tuple = ()

    def chars(self):
        return b"".join(tiles.vram(tiles.planar(tile, 4), 4)
                        for _, patterns in pages(self.pages) for tile in patterns)


def pages(blob):
    rd = Reader(blob)
    for _ in range(5):
        start = rd.p
        block = background.read_page(rd)
        yield blob[start:rd.p], block["tiles"]
    require(rd.p == len(blob), "Unexpected page count")


def hub(target):
    folder = OUTPUT/"d40in1"
    require(not json.loads((folder/"margins.json").read_text())["patches"], "Hub margins")
    return Room(885, (folder/"colors.pal").read_bytes(), (folder/"pages.rle").read_bytes(),
                [verify.layout((folder/"grid.layout").read_bytes())],
                ((32, 23, target, 7, 41), (32, 35, 592, 12, 58)))


def chair():
    folder = OUTPUT/"d40ev2/revised"
    layers = []
    for i in range(2):
        raw = verify.layout((folder/f"plane{i}.layout").read_bytes())
        require(raw.shape == (64, 64) and np.all(raw[44:] == raw[-1, 0]), "Dining padding")
        plane = np.pad(raw[2:, 12:44], ((0, 2), (0, 0)), constant_values=raw[-1, 0])
        layers.append(plane)
    return Room(341, (folder/"colors.pal").read_bytes(), (folder/"pages.rle").read_bytes(), layers)


def floor(overlay=False):
    folder = OUTPUT/"d40in12"
    pal = (folder/"colors.pal").read_bytes()
    data = (OUTPUT/"common.rle").read_bytes() + (folder/"fifth.rle").read_bytes()
    refs = verify.layout((folder/"shared.layout").read_bytes())
    layer = refs[14:110, 12:140].copy()
    outside = np.ones_like(refs, bool)
    outside[14:110, 12:140] = False
    require(len(np.unique(refs[outside])) == 1, "Floor margins")
    result = Room(552, pal, data, [layer], ((7, 38, 885, 32, 31),))
    if overlay:
        result.number = 530
        add_depth(result, folder)
    return result


def add_depth(room, folder):
    """High BG1 cutouts above a low 32-square backing. BG1 hides its repeats."""
    base, = room.layers
    info = json.loads((folder/"room.json").read_text())
    mask = depth.coverage(folder, info)
    with Image.open(folder/"doors.png") as image:
        door = np.asarray(image.resize(mask.shape[::-1], Image.Resampling.NEAREST))[:, :, 3]
    full, edges = depth.split(np.pad((mask | (door >= 128))[112:, 96:1120], ((0,48),(0,0))))
    _, ids = verify.raster(room.pages, base, room.palettes, with_indices=True)
    art = ids.reshape(96, 8, 128, 8).transpose(0, 2, 1, 3).reshape(96, 128, 64)
    require(art.min() > 0, "BG1 must hide BG2 outside the cutouts")
    used = set((base & 1023).ravel())
    free = sorted(set(range(512))-used)
    chars = bytearray(room.chars())
    backing = np.full((32, 32), base[0, 0], dtype="<u2")
    seen = set()
    base[full] |= depth.HIGH
    for y, x in np.argwhere(edges.any(axis=2)).tolist():
        pos = y % 32, x % 32
        require(pos not in seen and free, "Backing alias or pattern overflow")
        seen.add(pos)
        backing[pos] = base[y, x]
        patched, refs = native.encode([np.where(edges[y, x], art[y, x], 0).astype("u1")],
                                      [int(base[y, x] >> 10 & 7)-1], (1, 1))
        index = free.pop(0)
        chars[32*index:32*index+32] = patched
        base[y, x] = int(refs[0, 0]) | index | depth.HIGH
    room.pages = native.pack_pages(bytes(chars))
    room.layers.append(backing)


def donor(seed, number, x, y):
    """Move just the lab's generated Julian slot. Drop the other field objects."""
    old = media.page(seed, 0)
    body = bytearray(media.inspect(old, 0))
    require(body[262:264] == bytes([80, 2]) and body[-768:-766] == bytes([12, 58]), "Seed map")
    body[262:264] = number.to_bytes(2, "little")
    body[-768:-766] = bytes((x, y))
    body[-749:-5] = bytes(744)
    out = media.replace(seed, 0, media.packet(old, body=body))
    require(media.select(out)[0] == media.page(out, 0), "Invalid test slot")
    return out


def descriptor(room, group, pointers, size, *, limit=896):
    height, width = room.layers[0].shape
    require(len(pointers) in (2, 3) and len(pointers) == len(room.layers)+1 and
            all(len(p) == 3 for p in pointers), "Layer count")
    require(len(room.exits) <= 32 and len({e[:2] for e in room.exits}) == len(room.exits),
            "Invalid trigger list")
    data = bytes([0x82 if len(pointers) == 2 else 0xc2]) + b"".join(pointers)
    data += bytes([group, group, 1, *(room.bounds or (0,0,width-1,height-1)), 80, 32, 0, 0])
    exits = bytearray()
    require(room.exits == tuple(sorted(room.exits, key=lambda a: (a[1], a[0]))), "Trigger order")
    for i, (x, y, dst, tx, ty) in enumerate(room.exits):
        require(0 <= x < width and 0 <= y < height and 0 <= dst < limit, "Exit outside map")
        data += bytes([16, i])
        exits.extend([1, dst & 255, dst >> 8, tx, ty])
    gap = 0 if size is None else size-len(data)-1-len(exits)
    require(gap >= 0 and gap % 2 == 0, "Descriptor size")
    return data + bytes([23, 0])*(gap//2) + b"\xff" + exits


def mirrors(stock, ledger):
    spans = []
    for start, end, name, kind, _, digest in ledger:
        valid = name == "mirror" and probe.sha(stock[start:end]) == digest
        end = min(end, (start & ~65535)+32768)
        start = max(start, 0x402000)
        if (start < 0x700000 and start >> 16 != 0x43 and
                valid and kind == "shared" and end > start):
            spans.append([start, end])

    return spans


def build(rooms, *, extension=None):
    """Use discarded mirrors and sacrificial records only in a temporary image."""
    stock = probe.image()
    image = bytearray(stock)
    ledger = json.loads((probe.OUT/"manifest.json").read_text())["ledger"]
    spans = mirrors(stock,ledger)
    writes = []

    def write(p, data, label):
        stop = p+len(data)
        require(0 <= p < stop <= len(image) and (p >> 16) == ((stop-1) >> 16), "Bank overflow")
        require(all(stop <= a or p >= b for a, b, _ in writes), "Overlapping data")
        if p >= 0x400000:
            require(any(a <= p and stop <= b and (n, k) == ("mirror", "shared")
                        for a, b, n, k, *_ in ledger), "Reserved window")

        writes.append((p, stop, label))
        image[p:stop] = data

    def allocate(blob, name):
        if extension is not None:
            return extension.allocate(blob, name, spans, write)
        slot = next((s for s in spans if s[1]-s[0] >= len(blob)), None)
        require(slot is not None, "No disposable bank-local window")
        p = slot[0]
        slot[0] += len(blob)
        write(p, blob, name)
        return p.to_bytes(3, "little")

    units = list(maps.extract(stock))
    fields = [u.fields["map"] for u in units]
    offsets = field_maps.scan(stock)[0]
    for index, room in enumerate(rooms):
        if extension is None:
            unit = next(u for u in units if u.fields["ids"] == [room.number])
            require(unit.end == 0x380000+min(v for v in offsets if v > offsets[room.number]), "Record alias")
        group = 230+index
        page_ids = bytes(range(195+8*index, 200+8*index))
        rows = bytes(([196,197,198,199,200,201,202], [203,204,205,206,207,217,218],
                      [99,100,101,113,114,115,116])[index])
        for m in fields:
            require(group not in (m["pages"], m["palettes"]), "Group in use")
            p, q = 0x39a800+5*m["pages"], 0x3cf400+7*m["palettes"]
            require(not set(page_ids).intersection(stock[p:p+5]), "Page in use")
            require(m["layout"] & 3 != 2 or not set(rows).intersection(stock[q:q+7]), "Palette in use")
        write(0x39a800+5*group, page_ids, "page set")
        write(0x3cf400+7*group, rows, "palette set")
        require(len(room.palettes) == 224, "Wrong palette size")
        for i, row in enumerate(rows):
            write(0x2ca400+32*(512+row), room.palettes[i*32:i*32+32], "palette")
        for i, (blob, _) in enumerate(pages(room.pages)):
            ptr = allocate(blob, f"{room.number} page {i}")
            write(0x39ad00+3*page_ids[i], ptr, "page ptr")
        ptrs = [allocate(native.program(layer)[0], f"{room.number} plane {i}")
                for i, layer in enumerate(room.layers)]
        if extension is not None:
            extension.record(room, group, ptrs, allocate)
            continue
        flags = [dict(x=x, y=y, size=[1, 1], mask=8, compact=True) for x, y, *_ in room.exits]
        cells = dict(flags=flags, fill=0, start_skip=False, alternate=1, runs=[])
        ptrs.append(allocate(layouts.pack_cells(cells, room.layers[0].size), f"{room.number} cells"))
        data = descriptor(room, group, ptrs, unit.end-unit.start)
        write(unit.start, data, "map")
    if extension is not None:
        extension.install(stock, spans, write)
    return seal(image), writes
