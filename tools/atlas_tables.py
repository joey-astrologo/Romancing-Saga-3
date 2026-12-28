"""Atlas row and selection formats shared by the C5 readers."""
from .cartridge import require


LAYOUTS = {
    "AtlasWaveX": (0x50D41, 16, 0x50DA8, 0xBF, 0, "BG2 horizontal offsets"),
    "AtlasWaveY": (0x50D51, 16, 0x50DE9, 0xBF, 0, "BG2 vertical magnitudes"),
    "AtlasStars": (0x51F16, 12, 0x5181C, 0xBF, 0, "star triples"),
    "AtlasSky": (0x51F3A, 14, 0x518D4, 0xA2, 0, "packed sky rows"),
    "AtlasShort": (0x390180, 15, 0x50665, 0xA2, 0, "short atlas list"),
    "AtlasExtended": (0x390201, 19, 0x5066D, 0xA2, 0, "extended atlas list"),
}
LISTS = {"AtlasShort": 0x51359, "AtlasExtended": 0x51361}


def stride(name):
    if name in LISTS or name == "AtlasSky":
        return 8
    return 3 if name == "AtlasStars" else 1


def regions(data):
    require(len(data) >= 9 and len(data) % 8 == 1 and data[-1] == 255, "Atlas end")
    result = []
    for i in range(0, len(data)-1, 8):
        x, y, left, top, right, bottom, op, param = data[i:i+8]
        require(op == 0x16, "Atlas event prefix")
        if x == 254:
            require(y == left == top == right == bottom == 254, "Partial placeholder")
            result.append(dict(placeholder=True, parameter=param))
        else:
            require(left <= x <= right < 240 and top <= y <= bottom < 120, "Atlas bounds")
            result.append(dict(x=x, y=y, bounds=[left, top, right, bottom], parameter=param))
    return result


def inspect(name, image, starts, data):
    base, count, pc, *_ = LAYOUTS[name]
    if name in LISTS:
        other = LISTS[name]
        require(starts.get(other) == 3 and image[pc:pc+3] == image[other:other+3],
                "Atlas placement and selection must share lists")
        return regions(data)
    if name == "AtlasStars":
        require(starts.get(0x5182C) == 4 and image[pc:pc+4] == image[0x5182C:0x51830],
                "Atlas star tile read")
        rows = [dict(x=x, y=y, variant=t) for x, y, t in zip(data[::3], data[1::3], data[2::3])]
        require(len(rows) == count and all(r["y"] < 224 and r["variant"] <= 1 for r in rows),
                "Atlas star records")
        return rows
    if name == "AtlasSky":
        cells = [n for b in data for n in (b >> 4, b & 15)]
        require(max(cells) <= 4 and sum(bool(x) for x in cells) <= 48, "Atlas sky OAM overflow")
        return [cells[i:i+16] for i in range(0, len(cells), 16)]
    require(max(data) <= (1 if name == "AtlasWaveX" else 3), "Atlas wave amplitude")
    return list(data)


def field(name, at, token, size):
    if name in LISTS:
        if at == LAYOUTS[name][1]*8:
            return token == ".db" and size == 1
        return (at % 8, token, size) in ((0, ".db", 6), (6, ".dw", 2))
    n = 16 if name.startswith("AtlasWave") else stride(name)
    return token == ".db" and size == n and at % n == 0
