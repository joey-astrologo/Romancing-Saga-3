"""Bid grid draw records, navigation positions and nonempty option tests."""
from struct import unpack

from .cartridge import require

LAYOUTS = {
    "TradeFirmCells": (0x46446, 12, 0x45C6B, 0xBF, 0, "trade grid cells"),
    "TradeCashCells": (0x464A6, 4, 0x45A23, 0xBF, 0, "trade cash rows"),
    "TradeGridCursor": (0x467E8, 2, 0x46568, 0xBF, 0, "trade cursor"),
    "TradeOptionCounts": (0x4683D, 5, 0x4681B, 0xBF, 0, "trade option counts"),
}
SIZES = dict(TradeFirmCells=8, TradeCashCells=24, TradeGridCursor=3, TradeOptionCounts=2)


def field(name, offset, token, n):
    if name == "TradeGridCursor":
        return token == ".db" and n == 3
    if name == "TradeCashCells":
        return token == ".dw" and n == (8 if offset % 24 == 0 else 16)
    return token == ".dw" and n == SIZES[name]


def cells(payload, cash):
    size = 24 if cash else 8
    require(len(payload) == 96, "Grid size")
    result = []
    for i in range(0, 96, size):
        x, y, plane, attr = unpack("<4H", payload[i:i+8])
        row, col = divmod(i//size, 2 if cash else 4)
        require((x, y) == (col*(256 if cash else 128), 32+row*16), "Trade cell position")
        index = i//size * (2 if cash else 1)
        require(plane == 2048+index*256 and attr == index//3*64 + index%3*20
                and not any(payload[i+8:i+size]), "Trade plane offset, attributes or padding")
        result.append(dict(x=x, y=y, plane=plane, attributes=attr))
    return result


def inspect(name, image, ins, payload):
    if name == "TradeOptionCounts":
        offsets = unpack("<5H", payload)
        require(offsets == (0xB1D, 0xB1E, 0xB1F, 0xA140, 0xA00), "Bid availability fields")
        return offsets
    if name == "TradeGridCursor":
        require(payload == bytes((24, 104, 184, 160, 176, 192)), "Bid cursor geometry")
        checks = {0x46570: 3, 0x46618: 0, 0x46621: 3}
    elif name == "TradeCashCells":
        checks = {0x45A0C: 4, 0x45A12: 5, 0x45A29: 2, 0x45A2F: 4}
    else:
        checks = {}
        for base in (0x45C54, 0x45ED8, 0x460EE, 0x462D6):
            checks.update({base+k: off for k, off in ((0, 4), (6, 5), (23, 0), (29, 2), (35, 4))})
        checks.update(dict.fromkeys((0x45C90, 0x45F14, 0x4612A, 0x46337), 6))
    for pc, offset in checks.items():
        ref = 0xC00000+LAYOUTS[name][0]+offset
        require(ins.get(pc) == 4 and image[pc] == 0xBF and
                int.from_bytes(image[pc+1:pc+4], "little") == ref, "Grid consumer mismatch")
    if name == "TradeGridCursor":
        return dict(columns=list(payload[:3]), rows=list(payload[3:]))
    return cells(payload, name == "TradeCashCells")
