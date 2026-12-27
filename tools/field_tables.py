"""Typed FF field records, checked using their C0 and FF consumers."""
import struct

from .cartridge import BASE, require

# Keep the variable sequences and the two parallel arrays together.
LAYOUTS = {
    "SmallFramePeriods": (0x3F1EF5, 15, 0x3F1C78, 0xBF, 0, "stamp animations"),
    "LayerScrollPairs": (0x3F2A98, 4, 0x414D, 0xBF, 0, "layer motion"),
    "ReservedScrollPairs": (0x3F2AA8, 4, 0x4205, 0xBF, 0, "layer motion"),
    "SceneSpeedPairs": (0x3F2AB8, 9, 0x511D, 0xBF, 0, "layer motion"),
    "SpriteSlotOffsets": (0x3F65A3, 16, 0x7303, 0xBF, 0, "sprite slots"),
    "StepAxisMasks": (0x3F65E8, 4, 0x630C, 0xBF, 0, "movement masks"),
    "PaceDeltas": (0x3F65F0, 64, 0x6323, 0xBF, 0, "signed pace vectors"),
    "FacingDeltas": (0x3F6700, 16, 0x597F, 0xBF, 0, "signed probe vectors"),
    "ArcDelta": (0x3F6780, 16, 0x6C7E, 0xFF, 0, "vertical step"),
    "ArcHeight": (0x3F67A0, 17, 0xB293, 0xBF, 0, "vertical displacement"),
    "TurningFacings": (0x3F6802, 4, 0x6B14, 0xBF, 0, "turn order"),
}


def stride(name):
    if name in ("SmallFramePeriods", "TurningFacings"):
        return 1
    return 4 if name.endswith(("Deltas", "Pairs")) else 2


def field(name, offset, token, length):
    if name == "SmallFramePeriods":
        if offset < 15:
            return token == ".db" and length == 15
        if offset < 45:
            return token == ".dw" and length == 10
        return token == ".db" and 2 <= length <= 16
    if name == "TurningFacings":
        return token == ".db" and length == 4
    return token == ".dw" and length in ((16,) if name.endswith("Deltas") else
                                         (4,) if name.endswith("Pairs") else (2, 8, 16))


def sequences(offsets, stream):
    """Resolve shared starts relative to the first frame and require a full partition."""
    require(offsets and min(offsets) == 0 and max(offsets) < len(stream), "Animation range")
    starts = sorted(set(offsets))
    programs = {}
    for i, j in zip(starts, starts[1:]+[len(stream)]):
        require(j-i >= 2 and stream[j-1] == 128 and max(stream[i:j-1]) <= 11,
                "Animation boundary or frame offset")
        programs[i] = list(stream[i:j-1])
    return [programs[p] for p in offsets]


def arcs(heights, deltas):
    require(len(heights) == len(deltas)+1 and heights[0] == heights[-1] == 0
            and list(heights) == list(heights)[::-1]
            and list(deltas) == [b-a for a, b in zip(heights, heights[1:])], "Arc displacement")


def vectors(probe):
    """One probe group per heading quartet or one actor group per pace."""
    return ((8, 8), (8, 8), (8, 4), (8, 2)) if probe else ((1, 1), (1, 1), (2, 2), (4, 4))


def inspect(name, image, instructions, data):
    start, count, reader, opcode, bias, kind = LAYOUTS[name]

    def check_read(pc, offset, op=0xBF):
        require(instructions.get(pc) == 4 and image[pc] == op and
                image[pc+1:pc+4] == (BASE+start+offset).to_bytes(3, "little"),
                f"Field table reader {pc+BASE:06X}")

    if name == "SmallFramePeriods":
        check_read(0x3F1CA0, 0)
        check_read(0x3F16E1, 15)
        offsets = [p-0x1F22 for p in struct.unpack_from("<15H", data, 15)]
        frames = sequences(offsets, data[45:])
        require(len(set(offsets)) == 11 and all(x & 127 for x in data[:15]), "Animation periods")
        return [dict(period=x & 127, extra_phase=bool(x & 128), offset=o, frames=f)
                for x, o, f in zip(data, offsets, frames)]
    if name == "TurningFacings":
        require(list(data) == [2, 1, 3, 0], "Turning walk order")
        return list(data)
    if kind == "layer motion":
        check_read({"LayerScrollPairs": 0x415C, "ReservedScrollPairs": 0x4214,
                    "SceneSpeedPairs": 0x512C}[name], 2)
        rows = list(struct.iter_unpack("<HH", data))
        require(all(step <= 2 and bool(mask) == bool(step) for mask, step in rows), "Layer rate")
        return [dict(mask=m, step=s) for m, s in rows]
    if name.endswith("Deltas"):
        check_read(0x632A if name == "PaceDeltas" else 0x59E2, 2)
        rows = list(struct.iter_unpack("<hh", data))
        expected = []
        for i, (x, y) in enumerate(vectors(name == "FacingDeltas")):
            if name == "PaceDeltas" or i == 0:
                expected.extend([(0, -y), (0, y), (-x, 0), (x, 0)])
            if name == "PaceDeltas" or i > 0:
                expected.extend([(-x, -y), (-x, y), (x, y), (x, -y)] * (3 if name == "PaceDeltas" else 1))
        require(rows == expected, "Heading or step scale")
        return rows
    if name.startswith("Arc"):
        heights = struct.unpack_from("<17h", image, 0x3F67A0)
        deltas = struct.unpack_from("<16h", image, 0x3F6780)
        arcs(heights, deltas)
        if name == "ArcHeight":
            check_read(0x6C86, 2, 0x7F)
        return list(heights if name == "ArcHeight" else deltas)
    rows = list(struct.unpack(f"<{count}H", data))
    if name == "SpriteSlotOffsets":
        require(rows == [1024*(i//2)+128*(i%2) for i in range(16)], "Sprite slot layout")
    else:
        require(rows == [65535, 65535, 0xAAFF, 0x88FF], "XY step masks")
    return rows
