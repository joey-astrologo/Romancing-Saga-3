"""Archive index, floor registry and field records. No texture extraction."""
import struct
import zlib

from . import PRIVATE, checked, require


def directory(index, size):
    tag, length, count, unit, files, block = struct.unpack_from("<4sIII4sI", index)
    require((tag, length, unit, files) == (b"THDR", 8, 16, b"TFIL"), "Index header")
    require(len(index) == count * 12 + 32 and block == count * 12 + 4, "Index length")
    result = {k: (o * unit, n) for k, o, n in struct.iter_unpack("<III", index[24:-8])}
    require(len(result) == count, "Duplicate archive key")
    end = unit
    for start, n in sorted(result.values()):
        require(start == end and start + n <= size, "File extent")
        end = (start + n + 15) & ~15
    require(end == size, "Archive tail")
    return result


def registry(data):
    tag, length, count = struct.unpack_from("<4sII", data)
    require(tag == b"FLOR" and length + 8 <= len(data), "Floor chunk")
    p = 12
    rows = {}
    for _ in range(count):
        floor, chest, battle, boss, location = struct.unpack_from("<5h", data, p)
        p += 10
        a = data.index(0, p)
        b = data.index(0, a + 1)
        key = data[p:a].decode("ascii")
        require(key not in rows, "Duplicate floor")
        rows[key] = dict(id=floor, chest=chest, battle=battle, boss=boss,
                         location=location, title=data[a+1:b].decode())
        p = b + 1
    require(0 <= length+8-p < 8 and not any(data[p:length+8]), "Floor tail")
    return rows


def field(words):
    """Decode MapInfo.Init (6789) up to its exit table, bounded physically."""
    p = 0

    def take(n):
        nonlocal p
        require(0 <= n <= len(words)-p, f"Map section overruns at {p}")
        p += n
        return words[p-n:p]

    def word():
        return take(1)[0]

    _, area, settings, mask = take(4)
    extra = word() if mask & 1 else 0
    if mask & 2:
        word()
    actors, chests, events, jumps = [], [], [], []
    if mask & 0x8000:
        # Bit 0 promotes a record to the template for later omitted fields.
        base = {"event": -1}
        while True:
            bits = word()
            if bits == 255:
                break
            actor = dict(base, flags=bits)
            for bit, names in [(32, "condition low high"), (16, "x y facing speed a b c"),
                               (8, "picture"), (4, "event"), (2, "type collision movement")]:
                if bits & bit:
                    actor.update(zip(names.split(), take(len(names.split()))))
            if bits & 1:
                base = actor
            actors.append(actor)
    if mask & 0x4000:
        count, _, _ = take(3)
        chests = [dict(zip("flag value index x y graphic".split(), take(6))) for _ in range(count)]
    if mask & 0x2000:
        take(6)
    if mask & 0x1000:
        take(7 if word() & 32 else 4)
    if mask & 0x800:
        take(7 * word())
    if mask & 0x400:
        word()
    exit_jump = (word() << 8) + word() if mask & 0x200 else None
    script = word() if mask & 128 else None
    edges = take(8) if mask & 64 else ()
    levels = take(1 if mask & 256 else 4) if mask & 32 else ()
    if mask & 16:
        opts = word()
        for bit in [32, 64, 128, 16]:
            if opts & bit:
                n = word()
                if not n & 128:
                    take(3 * n)
    if mask & 8:
        take(3)
    if extra & 0x4000:
        word()
    tick = take(4) if extra & 4096 else ()
    if mask & 4:
        take(3)
    if extra & 2048:
        word()
        while word() != 254:
            take(8)
    while True:
        event = word()
        if event == 255:
            break
        events.append((event, word()))
    while p < len(words):
        jumps.append(take(4))
    return dict(area=area, settings=settings, actors=actors, chests=chests, events=events,
                exits=jumps, edge_events=edges, script=script, levels=levels, tick=tick,
                exit_jump=exit_jump)


def maps():
    stream = PRIVATE / "remaster/StreamingAssets"
    path = checked(stream / "data.bin")
    entries = directory(checked(stream / "data.idx").read_bytes(), path.stat().st_size)
    with path.open("rb") as archive:
        def read(key, limit=None):
            start, n = entries[zlib.crc32(key.encode("ascii"))]
            archive.seek(start)
            return archive.read(n if limit is None else min(limit, n))

        floors = registry(read("etc/floor_list.bin"))
        info = read("map_info.bin")
        words = struct.unpack(f"<{len(info)//2}H", info)
        offsets = words[:words[0]]
        bounds = sorted(set(offsets) - {0})
        require(bounds[0] == len(offsets) and bounds[-1] == len(words), "Field bounds")
        stops = dict(zip(bounds, bounds[1:]))
        # The directory is non-monotone. Do not read through the next distinct
        # physical start, even where the loader would expand a backward range.
        records = {}
        for a, b in stops.items():
            try:
                records[a] = field(words[a:b])
            except ValueError as exc:
                records[a] = {"unresolved": str(exc)}
        for name, row in floors.items():
            n = row["id"]
            if n >= 0:
                start = offsets[n]
                row.update(start=start, end=stops[start], next_offset=offsets[n+1])
                row.update(records[start])
            for ext, tag in [("atr", b"ATHD"), ("bg", b"MHDR")]:
                key = f"map/{name}.{ext}"
                crc = zlib.crc32(key.encode())
                if crc in entries:
                    header = read(key, 32)
                    require(header.startswith(tag), f"Wrong resource type {name}.{ext}")
                    row[ext] = entries[crc][1]
                    if ext == "atr":
                        row["size"] = struct.unpack_from("<2H", header, 8)
        return floors, records
