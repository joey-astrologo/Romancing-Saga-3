"""Trade report scroll rings, cursor grids and sprite initialization."""
from struct import pack, unpack

from .cartridge import require

# First plane address, text address, callers, count, initial offset and stride.
RINGS = {
    "Holding": (0x82DD, 0x82EB, 0x80F5, 0x8105, 7, 0x800, 768),
    "Group": (0x8817, 0x8831, 0x8669, 0x8678, 13, 0x1100, 256),
    "Ranking": (0x8F8A, 0x8F98, 0x8CFB, 0x8D0B, 7, 0xB00, 768),
    "Area": (0x93FB, 0x9409, 0x9259, 0x9269, 7, 0x800, 768),
    "Product": (0x9738, 0x9746, 0x9651, 0x9661, 7, 0x800, 768),
    "Target": (0xA7F0, 0xA80A, 0xA3E7, 0xA3F6, 13, 0x1300, 256),
    "Participant": (0xB334, 0xB35A, 0xB261, 0xB270, 19, 0xB00, 256),
    "Qualified": (0xB7D5, 0xB7FB, 0xB6FF, 0xB70E, 19, 0xB00, 256),
}
CURSORS = {
    "Group": (0x884B, 0x8434, 0x843A, 3, 104),
    "Tactic": (0x89CE, 0x88CA, 0x88D0, 6, 112),
    "Target": (0xA824, 0xA16C, 0xA172, 3, 104),
    "Participant": (0xB380, 0xB067, 0xB06D, 5, 128),
    "Qualified": (0xB821, 0xB505, 0xB50B, 5, 128),
}
SPRITES = {
    "DashboardSprites": (0x7D64, 11, 0x1804, (0x7D27,)),
    "LossSprites": (0xC81F, 18, 0x1840, (0x575A,)),
    "ReportSprites": (0xC867, 34, 0x1830, (0x7D33, 0x7E28, 0x9437)),
    "RankingSprites": (0xC8EF, 34, 0x1830, (0x8A51,)),
}
LAYOUTS = {}
FIELDS = {}


def add(name, start, count, reader, meaning, width=2, group=1, opcode=0xBF):
    LAYOUTS[name] = (0x40000+start, count, 0x40000+reader, opcode, 0, meaning)
    FIELDS[name] = (width, group)


for key, (plane, text, load, fetch, n, _, _) in RINGS.items():
    add(key+"Planes", plane, n, load, "ring plane offsets")
    add(key+"TextBases", text, n, fetch, "ring text offsets")
for key, (p, x, y, h, _) in CURSORS.items():
    add(key+"ColumnX", p, 3*h, x, "three columns", 1, 3)
    add(key+"RowY", p+3*h, 3*h, y, "cursor baselines", 1, 3)
for key, (p, n, _, readers) in SPRITES.items():
    add(key, p, n, readers[0], "sprite X Y tile flags", 4, 1, 0xA2)
add("TradeHoldingMask", 0x8119, 5, 0x812E, "two-bit marker mask", 1, 5)
add("RankingMapOffsets", 0x8FA6, 6, 0x8D8C, "standings map rows")
add("RankingTileWords", 0x8FB2, 6, 0x8D91, "standings tile rows")
add("ReportCounts", 0x98F6, 6, 0x98E9, "availability bytes")
add("ReportMaps", 0x9932, 6, 0x990C, "map offset and banks", 4)
add("ReportTabPositions", 0x9A0B, 6, 0x97AC, "report tab positions")
add("VentureTabPositions", 0xBBCD, 6, 0xBB10, "venture tab positions")
add("TradeBitMasks", 0xC728, 8, 0x002C, "low bit first", 1, 8)
add("TradeReverseBits", 0xCE57, 256, 0x3F7D, "horizontal flip", 1, 16)


def field(name, token, size):
    width, group = FIELDS[name]
    return token == (".db" if width == 1 or name in SPRITES else ".dw") and size == width*group


def sprites(name, data, image, ins):
    p, n, dest, readers = SPRITES[name]
    for r in readers:
        pc = 0x40000+r
        code = pack("<BHBHBHBBB", 0xA9, 4*n-1, 0xA2, p, 0xA0, dest, 0x54, 126, 196)
        require(image[pc-3:pc+9] == code and all(ins.get(pc+j) == 3 for j in (-3, 0, 3, 6)),
                "Sprite move extent")
    items = [dict(x=x, y=y, tile=t, flags=f) for x, y, t, f in zip(*(data[i::4] for i in range(4)))]
    require(len(items) == n, "Sprite count")
    if name == "LossSprites":
        for i, s in enumerate(items):
            require(s == dict(x=32+80*(i//2%3)+16*(i%2), y=160+16*(i//6),
                              tile=196+2*(i%2), flags=54), "Loss marker pair")
    if n == 34:
        for i, s in enumerate(items[4:]):
            row = i//4 if i < 24 else i-24
            if name == "RankingSprites" and i < 24 and i % 4 >= 2:
                require(not any(s.values()), "Expected blank rank sprite")
            else:
                require(s["y"] == 128+16*row and s["flags"] == 48, "Scroll baseline")
        require(image[0x4358B:0x4358F] == bytes.fromhex("bf78c8c4") and ins.get(0x4358B) == 4,
                "Shared scroll reader must use the first report template")
    return items


def inspect(name, image, ins, data):
    start, n, _, _, _, _ = LAYOUTS[name]
    require(len(data) == FIELDS[name][0]*n, "Panel size")
    if name in SPRITES:
        return sprites(name, data, image, ins)
    if name == "ReportMaps":
        values = unpack("<12H", data)
        require(values[1::2] == (0x7EED,)*6 and all(a < b for a, b in zip(values[::2], values[2::2]))
                and ins.get(0x49911) == 4 and image[0x49911:0x49915] == bytes.fromhex("bf3499c4"),
                "Trade map sources or banks")
        return [dict(source=f"ED:{v:04X}", bank="7E") for v in values[::2]]
    rows = list(data) if FIELDS[name][0] == 1 else list(unpack(f"<{n}H", data))
    expected = expected_rows(name, n)
    require(rows == expected, "Trade panel mismatch "+name)
    return rows


def expected_rows(name, n):
    for key, (_, _, _, _, _, base, step) in RINGS.items():
        if name in (key+"Planes", key+"TextBases"):
            divisor = 2 if name.endswith("TextBases") else 1
            return [(base+i*step)//divisor for i in range(n)]
    for key, (_, _, _, h, y) in CURSORS.items():
        if name == key+"ColumnX":
            return [24, 104, 184]*h
        if name == key+"RowY":
            return [y+16*(i//3) for i in range(n)]
    if name == "TradeReverseBits":
        return [int(f"{i:08b}"[::-1], 2) for i in range(256)]
    if name == "TradeBitMasks":
        return [1 << i for i in range(8)]
    if name == "TradeHoldingMask":
        return [(85 << (2*i)) & 255 for i in range(5)]
    if name == "ReportCounts":
        return [0xB1D, 0xB1E, 0xB1F, 0xCDCD, 0xCDCE, 0xCDCF]
    if name in ("RankingMapOffsets", "RankingTileWords"):
        return [(0x208+64*i if name == "RankingMapOffsets" else 0x2160+96*i) for i in range(n)]
    tabs = [0x69, 0x6E, 0x73, 0x89, 0x8E, 0x93]
    require(name in ("VentureTabPositions", "ReportTabPositions"), "Unknown panel")
    return tabs if name == "ReportTabPositions" else tabs[3:]+tabs[:3]
