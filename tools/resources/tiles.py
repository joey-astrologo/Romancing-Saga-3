"""SNES tile rows, packed planes, and the per-tile C1 zero codec."""
from functools import lru_cache
from itertools import groupby

from ..cartridge import require

DIGITS = "0123456789ABCDEF"


@lru_cache(32768)
def unpack_row(planes):
    return "".join(DIGITS[sum(((b>>x)&1)<<k for k,b in enumerate(planes))] for x in range(7,-1,-1))


@lru_cache(32768)
def pack_row(pixels, depth):
    require(len(pixels)==8 and not set(pixels)-set(DIGITS[:1<<depth]), "Invalid pixel index")
    indices = [DIGITS.index(c) for c in pixels]
    return bytes(sum((index>>k & 1)<<(7-x) for x,index in enumerate(indices)) for k in range(depth))


def tile(raw):
    require(len(raw) in (8,16,24,32), "Invalid plane count")
    return [unpack_row(raw[i::8]) for i in range(8)]


def planar(rows, depth):
    require(len(rows)==8 and 1<=depth<=4, "Invalid tile geometry")
    return b"".join(map(bytes,zip(*(pack_row(row,depth) for row in rows))))


def vram(raw, depth):
    """Consecutive planes to VRAM, padding a final odd lane."""
    require(len(raw)<=depth*8 and len(raw)%8==0 and depth in (2,4), "Invalid VRAM tile")
    lanes = raw.ljust(depth*8,b"\0")
    return b"".join(bytes(pair) for i in range(0,len(lanes),16)
                    for pair in zip(lanes[i:i+8],lanes[i+8:i+16]))


def pixels(data):
    require(len(data) in (16,32), "Invalid native tile size")
    return tile(b"".join(data[p+s:p+16:2] for p in range(0,len(data),16) for s in (0,1)))


def read_zero(reader, depth):
    """A nonzero is one plane byte. Zero consumes a count, bounded by the tile."""
    require(depth in (2,3,4), "Unsupported zero tile depth")
    raw = bytearray()
    while len(raw)<8*depth:
        value = reader.byte()
        if value:
            raw.append(value)
        else:
            n = reader.byte()
            require(0 < n <= 8*depth-len(raw), "Zero run crosses tile boundary")
            raw.extend(bytes(n))
    return bytes(raw)


def zero_pack(raw):
    out = bytearray()
    for b, values in groupby(raw):
        if b:
            out.extend(values)
        else:
            out.extend((0, len(list(values))))
    return bytes(out)
