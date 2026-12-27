"""FF presentation records and transfer boundaries."""
import struct

from .cartridge import require

LAYOUTS = {
    "LegendObjectLayouts": (0x3F36F9, 14, 0x3F3647, 0xBF, 0, "legend object layouts"),
    "LegendBurst": (0x3F4463, 5, 0x3F4490, 0xAF, 0, "five centered objects"),
    "LegendWaveY": (0x3F482B, 30, 0x3F47EF, 0x7F, 0, "rotated scroll wave"),
    "LegendSpread": (0x3F50E1, 5, 0x3F50B7, 0xBF, 0, "five moving objects"),
    "LegendOrbit": (0x3F5393, 13, 0x3F5575, 0xBF, 0, "elliptical motion"),
    "TitleExtraRows": (0x3F650B, 2, 0x3F6553, 0xA9, 0, "two title rows"),
    "LegendOverlayLayouts": (0x3F8609, 8, 0x3F8564, 0xBF, 0, "legend overlay layouts"),
}


def stride(name):
    return {"LegendBurst": 8, "LegendSpread": 8, "LegendOrbit": 14, "TitleExtraRows": 22}.get(name, 2)


def rows(first, second, size, values):
    require(second == first+22 and size == 22 and len(values) == size and
            all(v == 0x960+i for i, v in enumerate(values)), "Title row pointers, count or tile order")
    return [list(values[:11]), list(values[11:])]


def inspect(name, image, instructions, data):
    start, count, reader, _, _, _ = LAYOUTS[name]
    values = struct.unpack(f"<{len(data)//2}H", data)
    if name == "TitleExtraRows":
        def immediate(p):
            require(instructions.get(p) == 3 and image[p] == 0xA9, "Expected immediate title operand")
            return int.from_bytes(image[p+1:p+3], "little")
        require(immediate(0x3F654E) == immediate(0x3F6549)+32, "Title destination pitch")
        return rows(immediate(reader), immediate(0x3F6558), immediate(0x3F655D), values)
    if name.endswith("Layouts"):
        end = 0x38E5 if name == "LegendObjectLayouts" else 0x8863
        cursor = start % 65536+count*2
        result = []
        for address in values:
            require(address == cursor and address < end, "Layout directory order")
            pos = 0x3F0000 + address
            w, h = image[pos:pos+2]
            require(0 < w <= 16 and 0 < h <= 16, "Layout dimensions")
            cursor += 2+2*w*h
            result.append(dict(address=address, width=w, height=h))
        require(cursor == end, "Last sprite layout boundary")
        return result
    if name == "LegendWaveY":
        require(values[:15] == values[15:] and sum(values[:15]) == 10 and max(values) == 1,
                "Doubled scanline waveform")
        return list(values)
    orbit = name == "LegendOrbit"
    result = []
    for i, (x, y, flags, layout, *rest) in enumerate(struct.iter_unpack("<hhHH"+("hhH" if orbit else ""), data)):
        entry = dict(x=x, y=y, flags=flags, layout=layout)
        if orbit:
            dx, dy, angle = rest
            require(layout == i and 0 <= angle < 360 and -48 <= min(dx, dy) <= max(dx, dy) <= 0,
                    "Orbit anchor or angle")
            entry.update(dx=dx, dy=dy, angle=angle)
        else:
            require(x == y and flags == 0x3000 and layout == i+3, "Overlay layout order")
            if name == "LegendBurst":
                for field in range(4):
                    pointer = (0xFF4463+i*8+field*2).to_bytes(3, "little")
                    require(sum(instructions.get(pc) == 4 and image[pc:pc+4] == b"\xAF"+pointer
                                for pc in range(0x3F448B, 0x3F4710)) == 2, "Overlay field reader")
        result.append(entry)
    return result
