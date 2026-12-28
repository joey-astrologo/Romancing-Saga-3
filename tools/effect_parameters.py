"""C1 native animation parameters and the instructions that establish their layout."""
from struct import iter_unpack

from .cartridge import require

# Physical C1 offset, number of records, format, consumer PCs. LDX inputs
# select a local array, BF and 7F instructions read from it directly.
ROWS = {
    "EnvironmentHorizontal": (0x0818, 32, "B", 0x0756),
    "EnvironmentPairs": (0x0838, 32, "B", 0x076F),
    "EnvironmentVertical": (0x0858, 32, "B", 0x0788),
    "BackdropLargeWave": (0x0A13, 32, "B", 0x0953),
    "BackdropSmallWave": (0x0A33, 32, "B", 0x095D),
    "BackdropLevelBands": (0x0A53, 32, "B", 0x0971),
    "BackdropFineWave": (0x0A73, 32, "B", 0x0967),
    "BackdropLayers": (0x0E74, 53, "BBBB", 0x08AB),
    "BackdropSubstitutes": (0x0F48, 4, "BB", 0x0909),
    "BackdropVariants": (0x0F50, 7, "BB", 0x08CB),
    "DissolveMasks": (0x25A0, 16, "8B", 0x2529),
    "PictureTransitions": (0x2620, 11, "HBB", 0x214D),
    "WeaponAnimations": (0x32EA, 32, "B", 0x32E4),
    "PartyAngles": (0x6A70, 5, "5B", 0x6A56),
    "EnemyAngles": (0x6A89, 5, "5B", 0x6A5C),
    "SingleWindowA": (0x6C5B, 4, "BHhh", 0x6B33),
    "SingleWindowB": (0x6C78, 4, "BHhh", 0x6B3C),
    "PairWindowA": (0x6C95, 4, "BHhh", 0x6B74),
    "PairWindowB": (0x6CB2, 4, "BHhh", 0x6B7D),
    "TripleWindowA": (0x6CCF, 4, "BHhh", 0x6C47),
    "TripleWindowB": (0x6CEC, 4, "BHhh", 0x6C50),
    "ActorLineRows": (0x70D1, 5, "B", 0x70B2),
    "TargetPoints": (0x7253, 25, "BB", 0x723C),
    "BandIncrements": (0x7843, 14, "H", 0x782E),
    "ColumnWaveCycle": (0x805C, 24, "B", 0x7FD0),
    "PerspectiveSequence": (0x84E1, 10, "HHHBBH", 0x8423),
    "OrbitChildren": (0x85C4, 14, "BHB", 0x854F),
    "TrianglePointOffsets": (0xA54F, 4, "HHH", 0xA4E9),
    "FourFrameIcon": (0xBCAB, 4, "B", 0xBD97),
    "ThreeFrameIcon": (0xBCAF, 3, "B", 0xBDC2),
    "FiveFrameIcon": (0xBCB2, 5, "B", 0xBDEB),
    "EightFrameIcon": (0xBCB7, 8, "B", 0xBE69),
    "EffectObjTiles": (0xC2EB, 64, "B", 0xC28E),
    "BackdropDrift": (0xCDE0, 128, "bb", 0xCB15),
}
EXTRA = {
    "BackdropLayers": [(0x0AB9, 0), (0x0AD2, 0), (0x0AF2, 0)],
    "BackdropSubstitutes": [(0x0917, 1)], "BackdropVariants": [(0x08D4, 1)],
    "PictureTransitions": [(0x2177, 2)], "TargetPoints": [(0x7243, 1)],
    "TripleWindowA": [(0x6AF4, 0)], "TripleWindowB": [(0x6AFD, 0)],
    "PerspectiveSequence": [(0x842A, 2), (0x8431, 4), (0x843B, 8), (0x8444, 6)],
    "OrbitChildren": [(0x8564, 1), (0x8585, 3), (0x85AA, 1)],
    "ThreeFrameIcon": [(0xBE40, 0), (0xBE92, 0)], "FiveFrameIcon": [(0xBE17, 0)],
    "EffectObjTiles": [(0xC35D, 0)], "BackdropDrift": [(0xCB23, 1)],
}


def opcode(pc):
    return 0xA2 if pc < 0x800 or 0x950 <= pc <= 0x980 or 0x6AF4 <= pc <= 0x6C50 else (
        0x7F if pc in (0x8585, 0x85AA) else 0xBF)


LAYOUTS = {name: (0x10000+p, count, 0x10000+pc, opcode(pc), 0, "presentation parameters")
           for name, (p, count, fmt, pc) in ROWS.items()}


def stride(name):
    from struct import calcsize
    return calcsize("<"+ROWS[name][2])


def extent(name):
    return stride(name)*ROWS[name][1] + int(ROWS[name][2] == "BHhh")


def field(name, offset, op, n):
    fmt = ROWS[name][2]
    if fmt == "B":
        return op == ".db" and n == min(8, extent(name)-offset) and offset % 8 == 0
    if fmt == "BHhh":
        if offset == 0:
            return op == ".db" and n == 1
        offset -= 1
    layout = {"HBB": [(0, ".dw", 2), (2, ".db", 2)], "BHhh": [(0, ".db", 1), (1, ".dw", 6)],
              "HHHBBH": [(0, ".dw", 6), (6, ".db", 2), (8, ".dw", 2)],
              "BHB": [(0, ".db", 1), (1, ".dw", 2), (3, ".db", 1)]}
    expected = [(0, ".dw" if fmt.startswith("H") else ".db", stride(name))]
    return (offset % stride(name), op, n) in layout.get(fmt, expected)


def parse(name, raw):
    _, count, fmt, _ = ROWS[name]
    require(len(raw) == extent(name), "Presentation parameter size")
    if fmt == "BHhh":
        require(raw[0] == count, "Window point count")
        raw = raw[1:]
    rows = list(iter_unpack("<"+fmt, raw))
    if name == "BackdropLayers":
        require(all((m & 15) <= 12 and m & 112 <= 96 for m, _, _, _ in rows), "Backdrop mode")
        return [dict(mode=m & 127, layers=[a, b, c], third_pool="F9" if m & 128 else "E2")
                for m, a, b, c in rows]
    if name in ("BackdropSubstitutes", "BackdropVariants"):
        require(all(i < 53 for _, i in rows), "Backdrop substitution")
        return [dict(mode=m, index=i) for m, i in rows]
    if name == "DissolveMasks":
        require(all(a & b == a for a, b in zip(raw, raw[8:])) and rows[-1] == (255,)*8 and
                all(sum(bin(b).count("1") for b in row) == (i+1)*4 for i, row in enumerate(rows)),
                "Picture mask progression")
    elif name == "PictureTransitions":
        require(all(i < 320 and mode < 5 and not reserved for i, mode, reserved in rows), "Picture transition")
        return [dict(image=i, mode=m, reserved=z) for i, m, z in rows]
    elif fmt == "BHhh":
        require(all(r and phase < 1024 and max(abs(x), abs(y)) <= 24 for r, phase, x, y in rows),
                "Window point attributes")
        return [dict(radius=r, phase=a, dx=x, dy=y) for r, a, x, y in rows]
    elif name in ("PartyAngles", "EnemyAngles"):
        require(all(not any(row[i+1:]) for i, row in enumerate(rows)), "Angle tail")
    elif name == "TrianglePointOffsets":
        require({tuple(sorted(row)) for row in rows} == {(0, 2, 4), (0, 4, 6), (0, 2, 6), (2, 4, 6)},
                "Triangle vertex offsets")
    elif name == "EffectObjTiles":
        require(list(raw) == [32*(i//8)+2*(i % 8) for i in range(64)], "OBJ tile pattern")
    elif name == "BackdropDrift":
        require(all(abs(x-u) <= 1 and abs(y-v) <= 1 for (x, y), (u, v) in zip(rows, rows[1:]+rows[:1])),
                "Discontinuous backdrop cycle")
    elif name == "PerspectiveSequence":
        require(all(a < 1024 and not z for x, y, a, r, z, step in rows), "Perspective phase")
        return [dict(x=x, y=y, phase=a, radius=r, reserved=z, step=s) for x, y, a, r, z, s in rows]
    elif name == "OrbitChildren":
        require(all(phase < 1024 and delta in (1, 2, 3) for _, phase, delta in rows), "Child phase")
    elif name == "ColumnWaveCycle":
        require(all(y == (x | 0x80 if x else 0) for x, y in zip(raw, raw[12:])), "Column wave signs")
    elif name == "BandIncrements":
        require(all(1 <= n <= 5 for n, in rows), "Band displacement")
    elif name.endswith("Icon"):
        require(all(v < 48 and v % 2 == 0 for v in raw), "Icon tile number")
    elif name == "WeaponAnimations":
        require(max(raw) <= 12, "Weapon animation class")
    elif name == "ActorLineRows":
        require(sorted(raw) == list(range(48, 177, 32)), "Actor row spacing")
    elif name == "TargetPoints":
        require(all(y <= 224 for _, y in rows), "Target point")
    elif fmt == "B":
        require(max(raw) < 32, "HDMA sample range")
    return rows


def inspect(name, image, refs, raw):
    for pc, delta in EXTRA.get(name, ()):
        op = opcode(pc)
        n = 3 if op == 0xA2 else 4
        p = 0x10000+pc
        value = (0 if n == 3 else 0xC10000)+ROWS[name][0]+delta
        require(refs.get(p) == n and image[p] == op and int.from_bytes(image[p+1:p+n], "little") == value,
                "Alternate presentation reader changed")
    return parse(name, raw)
