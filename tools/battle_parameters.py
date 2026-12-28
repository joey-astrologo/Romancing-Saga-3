"""Local C2 parameters. Counts and field types come from their individual consumers."""
from struct import iter_unpack

from .cartridge import require

# Offset, count, stride, first reader, opcode, terminator.
ROWS = {
    "BattleBitMasks": (0x0417, 8, 1, 0x02F6, 0x1F, 0),
    "CombinationRoles": (0x0FF5, 5, 9, 0x0FC6, 0xBF, 0),
    "ArmorClassPriority": (0x120E, 6, 1, 0x11BE, 0xBF, 0),
    "ForcedOrderRows": (0x1EC2, 2, 1, 0x1EA8, 0xBF, 0),
    "CasterSchoolLevels": (0x312D, 4, 2, 0x30E5, 0xBF, 0),
    "ParticipantBits": (0x3318, 5, 1, 0x3308, 0xBF, 0),
    "PreferredSchools": (0x4C5A, 6, 1, 0x4C38, 0xBF, 0),
    "AutomaticEffectBits": (0x4DF7, 7, 1, 0x4DE2, 0xA2, 0),
    "EnemyRoundBits": (0x5465, 3, 1, 0x53FF, 0xBF, 0),
    "EnemyPageThresholds": (0x5A38, 4, 1, 0x5A27, 0xBF, 0),
    "DelayedEffectPairs": (0x7AC8, 4, 2, 0x7A8C, 0xBF, 0),
    "StrikeAnimations": (0x7D51, 5, 1, 0x7D3C, 0xBF, 0),
    "StageFieldPairs": (0x806B, 4, 2, 0x804F, 0xBF, 0),
    "ConditionChoices": (0xA167, 4, 1, 0xA160, 0xBF, 0),
    "AreaRequirements": (0xA6E2, 2, 2, 0xA6C0, 0xBF, 1),
    "DeferredActions": (0xA904, 1, 1, 0xA8CD, 0xBF, 1),
    "FormReactions": (0xAC35, 6, 1, 0xAC2B, 0xBF, 0),
    "StageSelectionBits": (0xB329, 4, 1, 0xB2FB, 0xBF, 0),
    "PartnerStatModifiers": (0xB931, 4, 2, 0xB8E1, 0xBF, 1),
    "SpecialSceneMessage": (0xCAC7, 1, 1, 0xCA4E, 0xA2, 0),
    "BattleCompletionMessage": (0xCE71, 1, 1, 0xCE54, 0xA2, 0),
    "StageFiveMessages": (0xD932, 2, 1, 0xD919, 0xA2, 0),
    "DropRollMaxima": (0xE0D4, 4, 1, 0xE0B2, 0xBF, 0),
    "DuelChangeMessage": (0xF345, 1, 1, 0xF333, 0xA2, 0),
    "StageCompletionBits": (0xFB43, 4, 1, 0xFB15, 0xBF, 0),
}
LAYOUTS = {k: (0x20000+a, count, 0x20000+reader, opcode, 0, "battle parameter")
           for k, (a, count, _, reader, opcode, _) in ROWS.items()}


def extent(name):
    _, count, stride, _, _, tail = ROWS[name]
    return count*stride+tail


def field(name, index, token, size):
    _, count, stride, _, _, tail = ROWS[name]
    if index == count*stride:
        return tail and token == ".db" and size == 1
    if stride == 9:
        return (index % stride, token, size) in ((0, ".db", 3), (3, ".dw", 6))
    if stride == 2 or name == "StageFiveMessages":
        return token == ".db" and index % stride == 0 and size == stride
    return token == ".db" and index == 0 and size == count


def parse(name, raw):
    _, count, stride, _, _, tail = ROWS[name]
    require(len(raw) == extent(name), "Battle parameter extent")
    if tail:
        require(raw[-1] == 255 and 255 not in raw[:-1:stride], "Battle parameter terminator")
        raw = raw[:-1]
    if name == "CombinationRoles":
        rows = []
        for n, row in enumerate(iter_unpack("<BBBHHH", raw), 1):
            indices, pointers = row[:3], row[3:]
            expected = (0, 255, 255) if n == 1 else (0, n-2 if n > 2 else 1, n-1 if n > 2 else 0)
            require(indices == expected and all(p == (65535 if i == 255 else 0x2280+128*i)
                                               for i, p in zip(indices, pointers)), "Party roles")
            rows.append(dict(size=n, indices=indices, addresses=pointers))
        return rows
    if name in ("BattleBitMasks", "PreferredSchools", "EnemyRoundBits"):
        require(list(raw) == [128 >> i for i in range(count)], "Descending battle bits")
    elif name in ("ParticipantBits", "ConditionChoices", "StageSelectionBits", "StageCompletionBits"):
        require(list(raw) == [1 << i for i in range(count)], "Ascending battle bits")
    elif name == "ArmorClassPriority":
        require(list(raw) == [32, 1, 2, 4, 8, 16], "Armor priority")
    elif name == "ForcedOrderRows":
        require(list(raw) == [3, 0], "Forced rows")
    elif name == "EnemyPageThresholds":
        require(all(v <= 8 for v in raw) and all(a > b for a, b in zip(raw, raw[1:])), "Page thresholds")
    elif name == "DropRollMaxima":
        require(list(raw) == [0, 15, 31, 63], "Drop odds")
    elif name == "AutomaticEffectBits":
        require(raw[-1] & 15 == 0, "Unused effect bits")
        return [i for i in range(52) if raw[i//8] & (128 >> (i % 8))]
    elif name == "StrikeAnimations":
        require(list(raw) == list(range(210, 215)), "Strike animation sequence")
    elif name.endswith(("Message", "Messages")):
        require(255 not in raw, "Missing packed message")
        return [dict(height=2*(v >> 6), message=21 if v & 63 == 21 else 50+(v & 63)) for v in raw]
    elif stride == 2:
        rows = list(iter_unpack("<BB", raw))
        require(len(set(raw[::2])) == count, "Repeated battle key")
        if name == "CasterSchoolLevels":
            require(rows == [(128 >> i, 42+i) for i in range(4)], "School level")
        if name == "PartnerStatModifiers":
            require([v for _, v in rows] == [14, 15, 16, 17] and set(raw[::2]) == {30, 32, 33, 34},
                    "Partner stat modifiers")
        if name == "StageFieldPairs":
            require(rows == [(4+i, 8*(i+1)) for i in range(4)], "Stage field")
        if name == "AreaRequirements":
            require(all(v == 20 for _, v in rows), "Area proficiency")
        return rows
    else:
        require(255 not in raw and len(set(raw)) == count, "Empty or repeated action")
    return list(raw)


def inspect(name, image, starts, raw):
    extra = {
        "BattleBitMasks": [(0x0323, 0), (0x5FB3, 0), (0x6004, 0)],
        "CombinationRoles": [(0x0FCD, 1), (0x0FD4, 2), (0x0FDD, 3), (0x0FE4, 5), (0x0FEB, 7)],
        "CasterSchoolLevels": [(0x30F5, 0)], "DelayedEffectPairs": [(0x7A99, 0)],
        "StageFieldPairs": [(0x805C, 1)], "AreaRequirements": [(0xA6D1, 0)],
        "PartnerStatModifiers": [(0xB8F5, 0)], "StageFiveMessages": [(0xD925, 1)],
    }
    for pc, delta in extra.get(name, []):
        p = pc+0x20000
        size, opcode = (3, 162) if name == "StageFiveMessages" else (4, 191)
        require(starts.get(p) == size and image[p] == opcode
                and image[p+1:p+size] == (0xC20000+ROWS[name][0]+delta).to_bytes(3, "little")[:size-1],
                "Additional battle parameter reader")
    if name == "DelayedEffectPairs":
        for action, base, width in zip(raw[::2], (0x3E0F00, 0x3E1D00, 0x3E6EAB, 0x3E6EAB), (14, 16, 14, 14)):
            require(image[base+action*width+10] == 30, "Delayed effect correspondence")
    return parse(name, raw)
