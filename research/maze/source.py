"""Bounded readers for the pinned d40 subset. All coordinates are top left."""
from collections import Counter
from contextlib import contextmanager
from hashlib import sha256
from io import BytesIO
from struct import unpack, unpack_from
from zlib import crc32

import numpy as np
from PIL import Image

from research import PRIVATE, checked, require
from research.floors import directory


@contextmanager
def archive():
    root = PRIVATE / "remaster/StreamingAssets"
    path = checked(root / "data.bin")
    index = directory(checked(root / "data.idx").read_bytes(), path.stat().st_size)
    with path.open("rb") as stream:
        def read(name):
            entry = index.get(crc32(name.encode("ascii")))
            require(entry is not None, f"Missing archive member {name}")
            start, length = entry
            stream.seek(start)
            raw = stream.read(length)
            require(len(raw) == length, f"Short read {name}")
            return raw

        yield read


def chunks(raw, tail=4):
    """Chunks include their own alignment bytes, followed by a zero sentinel."""
    end = len(raw) - tail
    require(end > 0 and not any(raw[end:]), "Bad chunk trailer")
    result = []
    p = 0
    while p < end:
        require(p + 8 <= end, "Short chunk header")
        tag, size = unpack_from("<4sI", raw, p)
        p += 8
        require(size % 16 == 8 and p + size <= end, f"Bad extent {tag!r}")
        result.append((tag.decode("ascii"), raw[p:p+size]))
        p += size
    return result


def padded(raw, length):
    require(0 <= len(raw)-length < 16 and not any(raw[length:]), "Bad alignment or tail")
    return raw[:length]


def string(raw, p):
    end = raw.index(0, p)
    require(p < end, "Empty name")
    return raw[p:end].decode("ascii"), end+1


def histogram(array):
    return dict(sorted(Counter(array.ravel().tolist()).items()))


def terrain_table():
    # BgMap..cctor RID 5717, InitializeArray token 0x04003771. PE file
    # offset of FieldRVA 0x349AF0, valid only for the pinned assembly.
    dll = checked(PRIVATE / "remaster/Managed/Assembly-CSharp.dll")
    raw = dll.read_bytes()[0x347EF0:0x3482F0]
    require(sha256(raw).hexdigest() == "1d948cc89bf604d087c6d071ffcffb3b3d59c7c78df4c0c761c894cc71e6b5ed",
            "Attribute table changed")
    return np.frombuffer(raw, "<u4")


def attributes(raw):
    sections = chunks(raw)
    require([k for k, _ in sections] == ["ATHD", "ATEV", "ATCO"], "Attribute sections")
    header, events, terrain = [b for _, b in sections]
    require(len(header) == 24, "Attribute header")
    w, h, dx, dy, *bounds = unpack("<12h", header)
    require(w in (32, 64, 96, 128) and h in (64, 96), "Attribute dimensions")
    for i in (0, 4):
        left, top, right, bottom = bounds[i:i+4]
        require(left < right and top < bottom, "Inverted field bounds")

    def grid(data):
        return np.frombuffer(padded(data, 2*w*h), "<u2").reshape(h, w)

    codes = grid(terrain)
    require(codes.max() < 256, "Terrain lookup out of range")
    return dict(grid=[w, h], offset=[dx, dy], bounds=bounds[:4], outer=bounds[4:]), grid(events), codes


def doors(raw, width, height):
    n, = unpack_from("<I", raw)
    require(1 <= n <= 2, "Unexpected object count")
    p, result = 4, []
    for _ in range(n):
        require(p+12 < len(raw), "Short object")
        kind, x, y = unpack_from("<3i", raw, p)
        name, p = string(raw, p+12)
        require(kind == 1 and 0 <= x < width and 0 <= y < height and name.startswith("door_"),
                "Unsupported door")
        result.append(dict(name=name, xy=[x, y]))
    padded(raw, p)
    return result


def background(raw):
    parts = chunks(raw)
    tag, header = parts.pop(0)
    require(tag == "MHDR" and len(header) == 56, "Map header")
    w, h, cw, ch, aw, ah, sheets, n, count, pages, side, masks = unpack("<12i", padded(header, 48))
    require((cw, ch, sheets, masks, side) == (36, 36, 1, 0, 2048), "Unknown texture layout")
    pitch = side // cw * cw
    require(0 < w <= pitch*2 and 0 < h <= pitch and not (w % cw or h % ch)
            and pages == (w+pitch-1)//pitch, "Bad page geometry")
    require(1 <= n <= 5 and 0 < count <= (aw//cw)*(ah//ch)
            and aw in (64, 128, 256, 512) and ah in (64, 128, 256, 512), "Bad atlas")
    total = (w//cw)*(h//ch)
    planes = []
    for _ in range(n):
        require(parts and parts[0][0] == "MLAY", "Expected layer")
        body = parts.pop(0)[1]
        require(len(body) >= 20, "Short layer")
        length, x, y, width, height = unpack_from("<5i", body)
        require(length in (0, total) and (x, y, width, height) == (0, 0, w, h), "Bad layer dimensions")
        ids = np.frombuffer(padded(body, 20+length*2), "<i2", offset=20)
        require(((ids >= -1) & (ids < count)).all(), "Invalid alpha index")
        flags = None
        if parts and parts[0][0] == "MBG3":
            flags = np.frombuffer(padded(parts.pop(0)[1], total), "u1")
            require(len(ids) == total and np.array_equal(flags == 255, ids == -1), "BG3 holes")
        planes.append((ids, flags))
    require(parts and parts[0][0] == "MLAN", "Expected layer names")
    names = parts.pop(0)[1]
    layers, p = [], 0
    for ids, flags in planes:
        name, p = string(names, p)
        require((name == "bg3") == (flags is not None), "BG3 flag binding")
        require(name in ("bg1", "bg2", "bg3") or name.endswith(".fld"), f"Unknown layer {name}")
        require(len(ids) or name.endswith(".fld"), "Missing raster")
        layers.append((name, ids, flags))
    padded(names, p)
    require(layers[0][0] == "bg1" and np.all(layers[0][1] == 0), "Incomplete base layer")
    require([k for k, _ in parts] in ([], ["MDOR"]), "Unexpected BG section")
    return dict(canvas=[w, h], chip=[cw, ch], atlas=[aw, ah], alpha_chips=count, pitch=pitch,
                pages=pages, doors=doors(parts[0][1], w, h) if parts else []), layers


def expand_lzw(stream, length, *, partial=False):
    """Read GIF indices. Bound the dictionary and output even on a corrupt stream."""
    output = bytearray()
    width, bit, previous, table = 9, 0, b"", []
    while bit+width <= 8*len(stream):
        p = bit//8
        value = (int.from_bytes(stream[p:p+3], "little") >> (bit % 8)) & ((1 << width)-1)
        bit += width
        if value == 256:
            table = [bytes([i]) for i in range(256)] + [b"", b""]
            previous, width = b"", 9
            continue
        if value == 257:
            require(len(output) == length and 8*len(stream)-bit < 8, "GIF extent")
            return bytes(output)
        require(table and (value < len(table) or (previous and value == len(table))), "Bad GIF code")
        entry = table[value] if value < len(table) else previous+previous[:1]
        require(len(output)+len(entry) <= length, "Long GIF output")
        output.extend(entry)
        if previous and len(table) < 4096:
            table.append(previous+entry[:1])
            if len(table) == 1 << width and width < 12:
                width += 1
        previous = entry
    require(partial and len(output) == 16330, "Missing GIF end code")
    return bytes(output)


def alpha(raw, size, count):
    """Single frame, 8-bit identity palette. Return only complete referenced chips."""
    w, h = size
    require(len(raw) > 819 and raw[:6] == b"GIF89a" and unpack_from("<HHB", raw, 6) == (w, h, 119)
            and unpack_from("<B4HB", raw, 40) == (44, 0, 0, w, h, 135)
            and raw[50:818] == bytes(i for i in range(256) for _ in range(3)) and raw[818] == 8,
            "Unsupported alpha GIF")
    p = 819
    data = bytearray()
    while p < len(raw) and raw[p]:
        n = raw[p]
        data.extend(raw[p+1:p+1+n])
        p += n+1
    require(raw[p:] == b"\0;", "GIF block trailer")
    short = sha256(raw).hexdigest() == "ac8aa1fcdd0ad7333d2ba850f4d1484d332eaa36be092a5c0ef0b7487a7c7dbe"
    indices = expand_lzw(data, w*h, partial=short)
    if not short:
        with Image.open(BytesIO(raw)) as ref:
            require(ref.size == (w, h) and ref.tobytes() == indices, "GIF readers disagree")
    columns = w//36
    used_rows = ((count+columns-1)//columns)*36
    require(used_rows*w <= len(indices), "Referenced alpha bytes unavailable")
    sheet = np.frombuffer(indices, "u1", count=used_rows*w).reshape(used_rows, w)
    chips = sheet[:, :columns*36].reshape(-1, 36, columns, 36).transpose(0, 2, 1, 3).reshape(-1, 36, 36)
    return chips[:count], w*h-len(indices)


def png(raw, expected=None):
    with Image.open(BytesIO(raw)) as image:
        require(image.format == "PNG" and max(image.size) <= 2048 and
                (expected is None or image.size == tuple(expected)), "Wrong color page")
        return image.convert("RGBA"), image.mode


class Effects:
    """Follow the placement, child-model and texture bindings, without running the player."""

    def __init__(self, read):
        self.read = read
        self.models = {}
        self.images = {}

    def model(self, name):
        if name in self.models:
            return self.models[name]
        path = "fld/"+name
        raw = self.read(path+".map")
        parts = chunks(raw, tail=8)
        geo = chunks(self.read(path+".geo"), tail=8)
        data = dict(parts)
        require(len(data) == len(parts) and geo[0][0] == "MDHD", "Invalid model")
        md = data["FMDL"]
        count, = unpack_from("<I", md)
        require(1 <= count <= 3 and len(md) == 8+48*count, "Model descriptors")
        names = [string(raw, unpack_from("<I", md, 32+i*48)[0])[0] for i in range(count)]
        require(names == data["FNAM"].rstrip(b"\0").decode("ascii").split("\0"), "Model names")
        area = data["FMAP"]
        n, capacity, flags, _, _, merge = unpack_from("<6i", area)
        require(0 < n == capacity <= 32, "Field object count")
        padded(area, 24+86*n)
        objects = []
        for i in range(n):
            # ChunkFile.readPosition negates the second axis. Z is up in the
            # orthographic projection after BgMap's quarter turn about X.
            x, y, z, key, rx, ry, rz, model, common, sx, sy, sz, uid, bits, priority = unpack_from(
                "<3fi3fhh3fiii", area, 24+80*i)
            require(0 <= model < count and np.isfinite([x, y, z, rx, ry, rz, sx, sy, sz]).all(),
                    "Invalid field object")
            objects.append(dict(key=key, position=[x, -y, z], rotation_raw=[rx, ry, rz],
                                scale=[sx, sy, sz], model=names[model], common=common,
                                uid=uid, bits=bits, priority=priority))
        table = unpack_from(f"<{n}h", area, 24+84*n)
        textures = {}
        strings = dict(geo)["MDST"].rstrip(b"\0").decode("ascii").split("\0")
        for tex in strings:
            if tex.endswith(".png"):
                if tex not in self.images:
                    self.images[tex], mode = png(self.read("fld/tex/"+tex))
                    self.images[tex].info["original_mode"] = mode
                img = self.images[tex]
                textures[tex] = dict(size=img.size, mode=img.info["original_mode"])
        row = dict(objects=objects, indices=table, flags=flags, merge=merge,
                   map_chunks={t: len(b) for t, b in parts}, geo_chunks={t: len(b) for t, b in geo},
                   textures=textures, additive_materials=[s for s in strings if "_add_" in s])
        self.models[name] = row
        return row

    def placements(self, name, canvas):
        parent = self.model(name)
        points = []
        for item in parent["objects"]:
            model = item["model"]
            if model in ("fire_purple02", "fire_a01", "danro_fire_a01"):
                self.model(model)
            else:
                require(model == "hkr_mahou01" and "hkr_mahou01.png" in parent["textures"],
                        f"Unknown child {model}")
            x, _, z = item["position"]
            points.append(dict(model=model, origin=[round(canvas[0]/2+x*36), round(canvas[1]/2-z*36)]))
        return points


def scenery(name, read, effects, folder):
    """Stitch color by position. Chip IDs address the opacity atlas, never RGB."""
    base = "map/"+name
    info, layers = background(read(base+".bg"))
    w, h = info["canvas"]
    pitch = info["pitch"]
    chips, missing = alpha(read(base+"_00.png"), info["atlas"], info["alpha_chips"])
    require(np.all(chips[0] == 255), "Base mask not opaque")
    info.update(alpha_unavailable_tail=missing, layers=[], color_modes=[])
    rgb = Image.new("RGB", (w, h))
    for i in range(info["pages"]):
        page, mode = png(read(base+f"_{i}.jpg"), (2048, h))
        box = (0, 0, min(w-pitch*i, pitch), h)
        patch = page.crop(box)
        require(patch.getchannel("A").getextrema() == (255, 255), "Nonopaque used page")
        rgb.paste(patch.convert("RGB"), (pitch*i, 0))
        info["color_modes"].append(mode)
    # Color pages use bottom-origin UVs. Layer indices and attributes run top down.
    rgb = rgb.transpose(Image.Transpose.FLIP_TOP_BOTTOM)
    priority = 2560
    coverage = np.zeros((h//18, w//18), dtype=bool)
    for label, ids, flags in layers:
        row = dict(name=label, encoded_indices=histogram(ids))
        if label.endswith(".fld"):
            priority += 2
            row.update(priority=priority, effects=effects.placements(label[:-4], (w, h)))
        else:
            row["priority"] = {"bg1": 2600, "bg3": 2602, "bg2": 2800}[label]
            priority = max(priority, row["priority"])
            if label != "bg1":
                mask = np.where((ids >= 0)[:, None, None], chips[ids], 0)
                raster = mask.reshape(h//36, w//36, 36, 36).transpose(0, 2, 1, 3).reshape(h, w)
                Image.fromarray(raster).save(folder/(label+".png"))
                active = raster.reshape(h//18, 18, w//18, 18).max(axis=(1, 3)) > 0
                coverage |= active
                row.update(cells=int(active.sum()), fractional=int(((raster > 0) & (raster < 255)).sum()))
        if flags is not None:
            row["depth_flags"] = histogram(flags)
            (folder/"bg3.flags").write_bytes(flags.tobytes())
        info["layers"].append(row)
    # Object sprites stay separate from the static surface, including doors.
    objects = Image.new("RGBA", (w, h))
    for obj in info["doors"]:
        img, mode = png(read("common/"+obj["name"]+".png"))
        obj.update(size=img.size, mode=mode)
        x, y = obj["xy"]
        require(x+img.width <= w and y+img.height <= h, "Door exceeds canvas")
        objects.alpha_composite(img, (x, y))
    if info["doors"]:
        objects.save(folder/"doors.png")
    return info, rgb, coverage
