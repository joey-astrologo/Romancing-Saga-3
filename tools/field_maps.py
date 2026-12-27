"""Bank F8 map records. Boundary analysis only, no assembly credit for payloads."""
from collections import Counter
from struct import unpack_from

from .cartridge import require

DIRECTORY = 0x380500
SLOTS = 896
ACTOR_FIELDS = ((32, 0, 2), (16, 2, 3), (8, 5, 1), (4, 6, 2), (2, 8, 2))


def bounds(raw):
    west, north, east, south = raw
    x0, x1 = (west+17)*8, (east-17)*8
    y0, y1 = (north+16)*8, ((south if south >= 32 else 28)-13)*8
    walk = bytes(v & 255 for v in (north+4, west+2, south-1, east-2))
    return y0 & 65535, x0 & 65535, y1 & 65535, x1 & 65535, int.from_bytes(walk, "big"), int(x0 >= (x1 & 65535))


def flags_match(pair, packed):
    index, interval = pair
    n = packed & 15 if index & 1 else packed >> 4
    return interval >> 4 <= n <= interval & 15


class Reader:
    def __init__(self, data):
        self.raw = data
        self.pos = 0
        self.sites = {}

    def take(self, n):
        stop = self.pos+n
        require(0 <= n and stop <= len(self.raw), f"Record ends at offset {self.pos:X}")
        block = self.raw[self.pos:stop]
        self.pos = stop
        return block

    def byte(self):
        return self.take(1)[0]

    def word(self):
        return int.from_bytes(self.take(2), "little")

    def mark(self, site):
        self.sites[site] = self.pos

    def actors(self):
        template = [None]*10
        while True:
            start = self.pos
            mask = self.byte()
            if mask & 128:
                return
            fields = template.copy()
            for bit, offset, count in ACTOR_FIELDS:
                if mask & bit:
                    fields[offset:offset+count] = self.take(count)
            if mask & 1:
                template = fields
            yield dict(offset=start, mask=mask, fields=fields)

    def record(self):
        layout = self.byte()
        require(layout & 128, "Missing layout tag")
        sources = [int.from_bytes(self.take(3), "little") for _ in
                   range(2+bool(layout & 64)+bool(layout & 32))]
        self.take(3+2*bool(layout & 32))
        self.mark(0x3D3C)
        limits = self.take(4)
        place, options, features, sections = self.take(4)
        extra = self.word() if features & 1 else 0
        if features & 2:
            self.take(4*self.byte())
        self.mark(0x3DDC)
        objects = list(self.actors()) if sections & 128 else []
        self.mark(0x3E85)
        if sections & 64:
            count = self.byte()
            self.take(2)
            for _ in range(count):
                self.take(5 if self.byte() & 12 == 8 else 4)
        self.mark(0x3EF9)
        if sections & 32:
            self.take(5)
        self.mark(0x3F3B)
        if sections & 16:
            self.take(6 if self.byte() & 32 else 4)
        self.mark(0x3FFC)
        if sections & 8:
            self.take(6*self.byte())
        self.mark(0x404B)
        if sections & 4:
            for _ in range(self.byte() & 127):
                if self.word() >> 10 == 63:
                    self.take(1)
        self.mark(0x4084)
        if sections & 2:
            self.take(2)
        self.mark(0x40A0)
        if features & 128:
            self.take(2)
        self.mark(0x425A)
        if features & 64:
            self.take(8)
        self.mark(0x4289)
        if features & 32:
            self.take(1 if sections & 1 else 3)
        self.mark(0x42B6)
        if features & 16:
            layers = self.byte()
            for bit in (16, 32, 64, 128):
                if layers & bit:
                    count = self.byte()
                    self.take((count & 127)*(3 if count & 128 else 5))
        self.mark(0x447E)
        if features & 8:
            self.take(3)
        if extra & 0x4000:
            self.take(1)
        self.mark(0x44DB)
        if extra & 0x8000:
            self.take(2)
            while self.byte():
                self.take(1)
        self.mark(0x453D)
        if features & 4:
            self.take(2)
        if extra & 0x2000:
            for _ in range(self.byte()):
                self.take(2)
                if self.byte() & 128:
                    self.take(2)
        self.mark(0x457E)
        if extra & 0x1000:
            self.take(3)
        self.mark(0x45B3)
        if extra & 0x0800:
            self.take(1)
            while True:
                lead = self.byte()
                if lead == 254:
                    break
                if lead != 255:
                    self.take(3)
        self.mark(0x4626)
        self.mark(0x472B)
        words = []
        while True:
            low = self.byte()
            if low == 255:
                break
            words.append(low | self.byte() << 8)
        self.mark(0x4741)
        return dict(layout=layout, sources=sources, bounds=list(limits), place=place,
                    options=options, features=features, sections=sections, extra=extra,
                    actors=objects, actions=words, continuation=self.pos, sites=self.sites)


def scan(image):
    words = unpack_from(f"<{SLOTS}H", image, DIRECTORY)
    starts = sorted(set(words))
    require(starts[0] == 0xC00, "Directory boundary")
    records, unresolved = {}, {}
    for a, b in zip(starts, starts[1:]+[65536]):
        reader = Reader(image[0x380000+a:0x380000+b])
        try:
            record = reader.record()
        except ValueError as exc:
            unresolved[a] = str(exc)
            continue
        record["available"] = b-a-reader.pos
        records[a] = record
    return words, records, unresolved


def verify_actors(candidates, rows):
    attempts = [r for r in rows if r[1:3] == ("spawn", 0xC04A79)]
    require(len(attempts) == len(candidates), "Spawn count")
    admitted, expected = [], []
    for actor, row in zip(candidates, attempts):
        frame, _, _, slot, data, bypass, flag = row
        fields = data.to_bytes(10, "big")
        require(all(v is None or v == f for v, f in zip(actor["fields"], fields)),
                "Actor template inheritance")
        require(slot == (1+len(admitted))*64 and bypass == int(not actor["mask"] & 64),
                "Spawn gate or slot")
        if bypass or flags_match(fields[:2], flag):
            admitted.append(fields)
            expected.append((frame, "spawn", 0xC04A9C, slot, data, bypass, flag))
    require([r for r in rows if r[1:3] == ("spawn", 0xC04A9C)] == expected, "Spawn outcomes")
    live = [r for r in rows if r[1:3] == ("live", 0xC04BF7)]
    require(len(live) == len(admitted), "Live actor count")
    for slot, (actor, row) in enumerate(zip(admitted, live), 1):
        data = row[4].to_bytes(64, "big")
        require(row[3] == slot and unpack_from("<HH", data, 16) == (actor[2]*8, actor[3]*8)
                and data[56:58] == actor[6:8][::-1], "Actor placement or action")
    return len(admitted)


def verify_loader(words, record, index, rows):
    start = 0xF80000 + words[index]
    loads = [r for r in rows if r[1] == "loader"]
    require([r[3:7] for r in loads if r[2] == 0xC03C95] ==
            [(index, start, words[index+1], 0)], "Map pointer")
    sites = record["sites"]
    require([(r[2] & 65535, r[6]) for r in loads if r[2] & 65535 in sites] ==
            list(sites.items()), "Map cursor")
    require([r[8] for r in loads if r[2] == 0xC04807] ==
            [start+record["continuation"]], "Exit pointer")
    limits = bounds(record["bounds"])
    require([r[2:] for r in rows if r[1] == "bounds"] == [limits], "Map bounds")
    w, h, base = 64, 96 if index == 0x256 else 64, 0x7F0000
    n = w*h
    planes = (w, h, 2*n, base, base+n, base+2*n, base+2*n+n//4, w//4, 5*n//2, 9*n//2)
    require([r[2:] for r in rows if r[1] == "planes"] == [planes], "Map plane layout")
    return verify_actors(record["actors"], rows)


def verify_transfers(image, rows, words, records):
    visits = []
    starts = [i for i, row in enumerate(rows) if row[1:3] == ("transition", 0xC0C1DF)]
    require(len(starts) == 3, "Stairs transfers")
    sequence = [0xC1DF, 0xC220, 0xC22B, 0xC301, 0xC333, 0x9D6E, 0xA1E8, 0xC462, 0xC47C]
    for visit, (a, b) in enumerate(zip(starts, starts[1:]+[len(rows)])):
        group = rows[a:b]
        trace = [r for r in group if r[1] == "transition" and (r[2] & 65535) in sequence]
        require([r[2]-0xC00000 for r in trace] == sequence, "Exit path")
        first, retire, fade, read, placed, camera, anchor, _, done = trace
        source, action = first[3], first[7]
        require(action == (0x10, 0x110, 0x110)[visit], "Map action")
        base = words[source]
        pointer = 0xF80000+base+records[base]["continuation"]
        address = pointer+5*(action >> 8)
        require(first[8] == pointer and retire[9] == read[9] == address and fade[7] == 255,
                "Exit selector")
        flags, number, x, y = unpack_from("<BHBB", image, address-0xC00000)
        index, x, y = number & 1023, x*8, y*8
        require(index == (0x256, 0x25F, 0x25F)[visit] and placed[3:6] == (index, x, y) and
                camera[3:7] == done[3:7] == (index, x, y, flags & 3), "Map arrival")
        record = records[words[index]]
        y0, x0, y1, x1, _, _ = bounds(record["bounds"])
        require(anchor[11:13] == (max(x0, min(x, x1))-136+12, max(y0, min(y, y1))-128+12),
                "Camera placement")
        count = verify_loader(words, record, index, group)
        require((first[15], count) == ((2, 4), (2, 4), (3, 7))[visit], "Story flag or actors")
        visits.append(dict(frame=first[0], source=source, destination=index, descriptor=address,
                           x=x, y=y, story=first[15], actors=count, anchor=anchor[11:13]))
    return visits


def survey(image):
    words, records, unresolved = scan(image)
    require(not unresolved and len(records) == 662, "Unparsed F8 record")
    actors = [actor for r in records.values() for actor in r["actors"]]
    totals = dict(slots=len(words), unique=len(records), actors=len(actors),
                  gated=sum(bool(a["mask"] & 64) for a in actors),
                  prefixes=sum(r["continuation"] for r in records.values()),
                  remaining=Counter(r["available"] for r in records.values()))
    return dict(words=words, records=records, unresolved=unresolved, totals=totals)
