"""Battle glyph phases, text descriptors and the paired VBlank strips."""
import struct

from .cartridge import require


SHIFT_TABLES = {"BattleInkShifts": 0xB155, "BattleSpillShifts": 0xB3AB}
LAYOUTS = {
    "BattleMapStrips": (0x3EA1F3, 4, 0x3EA1CC, 0xBF, 0, "battle map strips"),
    "BattlePixelStrips": (0x3EA259, 4, 0x3EA232, 0xBF, 0, "battle graphics strips"),
    "BattleWideTokens": (0x3EB5ED, 6, 0x3EB5CF, 0xBF, 0, "two-byte tokens"),
    "BattleDigitStarts": (0x3EB691, 5, 0x3EB66E, 0xBF, 0, "digit thresholds"),
    "BattleColumnOffsets": (0x17E5E3, 18, 0x3EC208, 0xBF, 0, "text positions"),
    "BattleColumnSteps": (0x17E607, 17, 0x3EC362, 0xBF, 0, "text advances"),
    "BattleShifts": (0x17E620, 4, 0x3EC32E, 0xBF, -8, "shift quartets"),
    "BattleShiftPairs": (0x17E618, 4, 0x3EC32E, 0xBF, 0, "D7 shift pair pointers"),
}


def stride(name):
    if name in ("BattleWideTokens", "BattleColumnSteps"):
        return 1
    if name in ("BattleDigitStarts", "BattleShifts"):
        return 4
    return 6 if name.endswith("Strips") else 2


def field(name, at, token, n):
    if name.endswith("Strips"):
        return token == ".dw" and n == 8 and not at % 8
    if name == "BattleShifts":
        return token == ".db" and n == 4 and not at % 4
    if stride(name) == 1:
        return token == ".db" and n == LAYOUTS[name][1] and not at
    return token == ".dw" and n == (4 if name == "BattleDigitStarts" else 2)


def shifts(words, origin):
    require(len(words) == 7 and all(word == (65535 if i & 1 else origin-48*i)
                                    for i, word in enumerate(words)), "Invalid battle shift vector")
    return words[::2]


def phases(data):
    require(len(data) == 16, "Truncated battle phases")
    pairs = list(zip(data[::2], data[1::2]))
    for a, b in pairs:
        require((a, b) in ((0, 255), (255, 0), (2, 255)) or a in (2, 4, 6) and b == 8-a,
                "Invalid shift or missing tile")
    require({x for pair in pairs for x in pair} == {0, 2, 4, 6, 255}, "Incomplete shift set")
    return pairs


def strips(data, base, vram, length):
    words = struct.unpack("<12H", data)
    rows = list(zip(words[:4], words[4:8], words[8:]))
    require(all(row == (length, vram+i*(length//2), base+i*length) for i, row in enumerate(rows)),
            "Invalid battle upload stride")
    return [dict(size=size, vram=address, source=source) for size, address, source in rows]


def inspect(name, image, starts, data):
    base, count, pc, *_ = LAYOUTS[name]
    if name.endswith("Strips"):
        for step in (8, 16):
            p = pc+step
            require(starts.get(p) == 4 and image[p] == 0xBF and
                    int.from_bytes(image[p+1:p+4], "little") == 0xC00000+base+step,
                    "Missing parallel strip reader")
        if name == "BattleMapStrips":
            return strips(data, 0xC200, 0x1800, 448)
        return strips(data, 0x8200, 0x2000, 3584)
    if name == "BattleWideTokens":
        require(list(data) == [32, 33, 34, 35, 37, 255], "Battle token lengths")
        return list(data[:-1])
    if name == "BattleDigitStarts":
        rows = list(struct.iter_unpack("<HH", data))
        require(rows == [(10**(4-i), 0x9D4+i) for i in range(5)] and starts.get(0x3EB681) == 4
                and image[0x3EB681:0x3EB685] == image[pc:pc+4], "Digit range positions")
        return rows
    if name == "BattleShifts":
        return phases(data)
    if name == "BattleShiftPairs":
        offsets = struct.unpack("<4H", data)
        require(list(offsets) == list(range(0xE620, 0xE630, 4)), "Battle shift pointers")
        return list(offsets)
    if name == "BattleColumnSteps":
        require(set(data) == {16, 32}, "Battle column pitch")
        return list(data)
    words = struct.unpack("<18H", data)
    require(words[0] == 0 and words[-1] == 480 and
            bytes(b-a for a, b in zip(words, words[1:])) == image[0x17E607:0x17E618] and
            starts.get(0x3EC220) == 4 and image[pc:pc+4] == image[0x3EC220:0x3EC224],
            "Battle column offsets")
    return list(words)
