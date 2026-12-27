"""C3 typography, button dispatch and post-battle order selection."""
from .cartridge import require

LAYOUTS = {
    "ArmyLockMessages": (0x39784, 8, 0x39777, 0xBF, 0, "outcome messages"),
    "ArmyMetricInputs": (0x35957, 24, 0x359BA, 0xBF, 1, "army metric inputs"),
    "ArmyPanelStyles": (0x309C0, 5, 0x30962, 0xBF, 0, "speaker, fixed color"),
    "ArmyPackedLayout": (0x312C2, 18, 0x30721, 0xBF, 0, "packed glyphs"),
    "ArmyGridLayout": (0x31352, 16, 0x30711, 0xBF, 0, "aligned glyphs"),
    "ArmyButtonPriority": (0x315D3, 12, 0x315AA, 0xBF, 0, "pulse and vector offsets"),
    "ArmyBonusOffsets": (0x345F5, 3, 0x345D3, 0xBF, 0, "class bonus offsets"),
    "ArmyBonusChecks": (0x345FB, 3, 0x345DA, 0xBF, 0, "class bonus checks"),
    "ArmyButtonVectors": (0x34868, 36, 0x34852, 0xBF, -6, "indexed button calls"),
    "ArmySelectionRows": (0x34862, 3, 0x34852, 0xBF, 0, "button rows"),
    "ArmyStartCaptions": (0x34B4A, 8, 0x34B3D, 0xBF, 0, "scenario caption"),
}


def stride(name):
    if name == "ArmyMetricInputs":
        return 4
    if name in ("ArmyPackedLayout", "ArmyGridLayout", "ArmyLockMessages"):
        return 8
    return 1 if name == "ArmyStartCaptions" else 2


def field(name, offset, token, size):
    if name == "ArmyMetricInputs":
        return token == ".db" and size == 4
    if name == "ArmyBonusChecks":
        return (token, size) == {0: (".db", 1), 1: (".dw", 4), 5: (".db", 1),
                                 6: (".dw", 4), 10: (".db", 1), 11: (".dw", 2)}.get(offset)
    if name == "ArmyStartCaptions":
        return token == ".db" and size == 8
    if name in ("ArmyPackedLayout", "ArmyGridLayout", "ArmyLockMessages"):
        return token == ".dw" and size == 8
    return token == ".dw" and size % 2 == 0


def slots(name):
    if name == "ArmyBonusChecks":
        return (1, 3, 6, 8, 11)
    return range(0, 72, 2) if name == "ArmyButtonVectors" else ()


def layout(raw, packed):
    rows = []
    for index in range(18 if packed else 16):
        address = index*(14 if packed else 16)
        offset, phase = divmod(address, 16)
        right = phase
        mask = (65535 << max(right, 2)) & 65535
        expected = (32*offset, mask, right, 16-right, int(phase == 2), int(phase == 0))
        row = raw[8*index:8*index+8]
        require(len(row) == 8 and (int.from_bytes(row[:2], "little"),
                int.from_bytes(row[2:4], "little"), *row[4:]) == expected, "Glyph packing record")
        rows.append(dict(byte_offset=32*offset, mask=mask, right=right, left=16-right,
                         hold=bool(row[6]), aligned=bool(row[7])))
    return rows


def inspect(name, image, instructions, raw):
    def reader(pc, target):
        require(instructions.get(pc) == 4 and image[pc] == 191 and
                int.from_bytes(image[pc+1:pc+4], "little") == target, "Army table reference")
    if name == "ArmyLockMessages":
        ids = [int.from_bytes(raw[i:i+2], "little") for i in range(0, len(raw), 2)]
        require(ids[3::4] == [0]*8 and ids[20:23] == [65535]*3 and
                all(v == 65535 or 0 <= v < 256 for v in ids), "Order message layout")
        return [dict(order=k+34, failure=ids[4*k], success=ids[4*k+1], expiry=ids[4*k+2])
                for k in range(8)]
    if name == "ArmyMetricInputs":
        for addr, k in ((0x359C4, 0), (0x359DD, 1), (0x359F4, 2), (0x359FC, 0), (0x35A02, 3), (0x35A17, 3)):
            reader(addr, 0xC35957+k)
        rows = [tuple(raw[i:i+4]) for i in range(0, len(raw), 4)]
        normal = [(side, 0, metric, n) for side in (0, 1) for n in (1, 0)
                  for metric in (24, 26, 28, 30, 0)]
        require(rows == normal+[(0, 128, 2, 0), (0, 128, 3, 0), (0, 129, 0, 1), (1, 129, 0, 1)],
                "Metric side, group, property or extent")
        return rows
    if name == "ArmyPanelStyles":
        for pc in (0x30962, 0x30983, 0x309A4):
            reader(pc, 0xC309C0)
            reader(pc+7, 0xC309C1)
        require(all(x <= 2 for x in raw[::2]) and set(raw[1::2]) == {48, 159, 223}, "Army panel style")
        return list(zip(raw[::2], raw[1::2]))
    if name in ("ArmyPackedLayout", "ArmyGridLayout"):
        packed = name == "ArmyPackedLayout"
        if packed:
            for pc, k in zip((0x31217, 0x3121C, 0x31224, 0x3122C), (0, 2, 4, 5)):
                reader(pc, 0xC312C2+k)
        for pc in ((0x30727, 0x30869) if packed else (0x30717, 0x30861)):
            reader(pc, 0xC312C8 if packed else 0xC31358)
        return layout(raw, packed)
    if name == "ArmyButtonPriority":
        reader(0x315BE, 0xC315D4)
        require(sorted(raw[::2]) == list(range(0, 36, 3)) and raw[1::2] == bytes(range(0, 24, 2)),
                "Button priority permutation")
        return [dict(pulse=x, slot=y//2) for x, y in zip(raw[::2], raw[1::2])]
    if name == "ArmyStartCaptions":
        require(max(raw) <= 54 and raw[0] == raw[7], "Army presentation choices")
        return list(raw)
    words = [int.from_bytes(raw[i:i+2], "little") for i in range(0, len(raw), 2)]
    if name == "ArmyBonusOffsets":
        require(words == [0, 5, 10], "Army bonus offsets")
        return words
    if name == "ArmySelectionRows":
        require(words == [0x4868 + i*24 for i in range(3)], "Army button row bases")
        return words
    if name == "ArmyBonusChecks":
        require(instructions.get(0x345E1) == 3 and image[0x345E1:0x345E4] == bytes.fromhex("FCFB45")
                and [raw[i] for i in (0, 5, 10)] == [2, 2, 1], "Army bonus call extent")
    else:
        require(name == "ArmyButtonVectors" and instructions.get(0x315CD) == 3 and
                image[0x315CD:0x315D0] == bytes.fromhex("FC0000"), "Indexed button callback")
    targets = [int.from_bytes(raw[i:i+2], "little") for i in slots(name)]
    require(all(0x30000+v in instructions for v in targets), "Army dispatch needs reviewed targets")
    return targets
