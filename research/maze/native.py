"""Native character, palette, tile and field-program checks for the offline lab."""
from collections import Counter
from struct import unpack_from

import numpy as np
from PIL import Image

from research import require
from tools.resources import actors, background, colors, layouts, maps, tiles
from tools.resources.packing import Reader, pack_lane
from .palette import assemble, display


def indices(rows):
    return np.array([[int(v, 16) for v in row] for row in rows], dtype="u1")


def actor(rom):
    """Facing forward, from the 3x3 pose core plus the last three foot tiles."""
    a = actors.arrays(rom)[1]
    start = actors.sprite_source(a)
    c = 0x2C8000 + 32*a["palette"]
    pal = display(colors.colors(rom[c:c+32])["rgb5"])
    base = actors.E1

    def word(offset):
        return unpack_from("<H", rom, base+offset)[0]

    pose = word(4*a["layout"])
    frame = word(pose)+4*rom[base+pose+3]+12
    p = base+(word(frame) & 32767)
    rows = actors.pattern_fields(rom[p:p+21])["rows"]
    refs = [r[:3] for r in rows[1:]] + [[r[-1] for r in rows[:3]]]
    require(refs == [[16*y+x for x in range(3)] for y in range(4)], "Scale pose changed")
    def tile(i):
        return indices(tiles.pixels(rom[start+32*i:start+32*i+32]))
    data = np.block([[tile(i) for i in row] for row in refs])
    return Image.fromarray(np.dstack((pal[data], (data != 0).astype("u1")*255)))


def reference(rom, folder):
    """Reference swatches and raw page shapes, without inventing palette bindings."""
    ref = next(r.fields["map"] for r in maps.extract(rom) if 873 in r.fields["ids"])
    p = 0x3CF400+7*ref["palettes"]
    ids = colors.field_rows(ref["layout"] & 3, dict(indices=list(rom[p:p+7])))
    pal = b"".join(rom[0x2CA400+i*32:0x2CA420+i*32] for i in ids)
    rows = display(colors.colors(pal)["rgb5"]).reshape(7, 16, 3)
    Image.fromarray(rows).resize((256, 112), 0).save(folder/"reference-palette.png")
    start = 0x39A800+ref["pages"]*5
    pages = list(rom[start:start+5])
    data = []
    for i in pages:
        p = int.from_bytes(rom[0x39AD00+i*3:0x39AD03+i*3], "little")
        page = background.read_page(Reader(rom, p-0xC00000))
        data.extend(indices(t).ravel() for t in page["tiles"])
    sheet = assemble(np.repeat(np.array(data)[:, :, None]*17, 3, axis=2), 32)
    Image.fromarray(sheet).save(folder/"reference-indices.png")
    return dict(field=873, rows=ids, pages=pages, unique=len(set(t.tobytes() for t in data)),
                luminance=levels(rows[:, 1:]))


def levels(rgb):
    y = np.asarray(rgb).astype(int) @ [2, 3, 1] // 6
    return np.percentile(y, [5, 50, 95]).round().astype(int).tolist()


def canonical(pattern):
    tile = pattern.reshape(8, 8)
    return min((v.tobytes(), flip) for flip, v in enumerate((tile, tile[:, ::-1], tile[::-1], tile[::-1, ::-1])))


def encode(patterns, banks, shape, common=()):
    """Collapse horizontal/vertical mirrors, sharing tiles across palette rows."""
    store = {pattern: i for i, pattern in enumerate(common)}
    require(len(store) == len(common), "Repeated common tile")
    refs = []
    for pattern, bank in zip(patterns, banks):
        raw, flip = canonical(pattern)
        index = store.setdefault(raw, len(store))
        refs.append(layouts.tile_word(dict(tile=index, palette=int(bank)+1,
                                          priority=False, h=bool(flip & 1), v=bool(flip & 2))))
    require(len(store) <= 640, "Field page overflow")
    chr_data = bytearray()
    for raw in store:
        strips = ["".join(tiles.DIGITS[v] for v in raw[p:p+8]) for p in range(0, 64, 8)]
        chr_data.extend(tiles.vram(tiles.planar(strips, 4), 4))
    return bytes(chr_data), np.array(refs, dtype="<u2").reshape(shape)


def decode(chars, refs, pal):
    """Use the Phase 5 pixel reader, independent of palette fitting and mirror selection."""
    require(len(pal) == 224 and 0 < len(chars) <= 20480 and not len(chars) % 32, "Field payload")
    banks = np.array(colors.colors(pal)["rgb5"]).reshape(7, 16, 3)
    require(banks.max() < 32 and not banks[:, 0].any(), "Bad RGB555 field rows")
    data = np.stack([indices(tiles.pixels(chars[p:p+32])) for p in range(0, len(chars), 32)])
    variants = np.stack((data, data[:, :, ::-1], data[:, ::-1], data[:, ::-1, ::-1]))
    words = refs.ravel()
    tile_id = words & 1023
    bank = words >> 10 & 7
    require(tile_id.max() < len(data) and bank.min() > 0, "Unknown tile or palette")
    ids = variants[words >> 14, tile_id].reshape(-1, 64)
    return assemble(display(banks[bank[:, None]-1, ids]), refs.shape[1])


def pack_pages(chars):
    """Pad the last 128-tile page and round-trip its four native lane streams."""
    out = bytearray()
    for p in range(0, len(chars), 4096):
        raw = chars[p:p+4096].ljust(4096, b"\0")
        patterns = [tiles.pixels(raw[i:i+32]) for i in range(0, 4096, 32)]
        blob = b"".join(pack_lane(row) for row in background.page_lanes(dict(tiles=patterns, spill=[[]]*4)))
        reader = Reader(blob)
        decoded = background.read_page(reader)
        require(decoded["tiles"] == patterns and reader.p == len(blob), "Field page mismatch")
        out.extend(blob)
    return bytes(out)


def program(refs):
    """Independent 32-aligned plane, in artwork coordinates. No field binding."""
    h, w = refs.shape
    fill = Counter(refs.ravel().tolist()).most_common(1)[0][0]
    commands = []
    for y, x in np.argwhere(refs != fill).tolist():
        graphic = layouts.tile_ref(int(refs[y, x]))
        obj = dict(op="single", x=x, y=y, graphic=graphic)
        if graphic["tile"] >= 512:
            # A bare single here would be parsed as a layout opcode.
            obj.update(op="compact_rectangle", size=[1, 1])
        commands.append(obj)
    # FillLayoutPlane ($FF0B98) uses the same literal bias as commands.
    # The stock header codec preserves the raw word, including stamp IDs.
    require(fill & 1023 < 768, "Fill tile exceeds literal range")
    fields = dict(width=(w+31)//32*32, height=(h+31)//32*32,
                  fill=layouts.tile_ref(fill+256), commands=commands)
    blob = layouts.pack_layout(fields)
    reader = Reader(blob)
    parsed = layouts.layout(reader)
    require(reader.p == len(blob) and parsed == fields, "Layout parse mismatch")
    restored = np.full(refs.shape, layouts.tile_word(parsed["fill"])-256, dtype="<u2")
    for cmd in parsed["commands"]:
        restored[cmd["y"], cmd["x"]] = layouts.tile_word(cmd["graphic"])
    require(np.array_equal(restored, refs), "Layout reconstruction")
    return blob, [fields["width"], fields["height"]]
