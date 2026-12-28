"""FE combat records. Each starts at an audited operand or immediate pointer."""
from .cartridge import require


# Address, reader, instruction, number of rows, bytes per row, final marker size.
ROWS = {
    "BattleEquipmentProperties": (0x9D4E, 0xE0EC, 0xA2, 32, 4, 0),
    "BattleDemoRoster": (0x9F2E, 0xC3D3, 0xBF, 4, 21, 0),
    "BattleClearByte": (0xBEBA, 0xBE85, 0xA9, 1, 1, 0),
    "BattleOppositeFacings": (0xC667, 0xC65F, 0xBF, 4, 1, 0),
    "BattleSavedFields": (0xCD0A, 0xCCF1, 0xBF, 19, 1, 1),
    "BattleRoundMasks": (0xD37A, 0xD35C, 0x3F, 11, 1, 0),
    "BattleStatusEffects": (0xDB35, 0xDAD4, 0xBF, 3, 4, 0),
    "BattleFieldBonuses": (0xDC56, 0xDC2F, 0xBF, 6, 1, 0),
    "BattleEndModes": (0xDDEB, 0xDDCE, 0xBF, 7, 1, 1),
    "BattleImmunityMasks": (0xDF42, 0xDF16, 0xBF, 5, 2, 0),
    "BattleClassMasks": (0xDFE0, 0xDFCF, 0xBF, 6, 1, 0),
    "BattleActorFields": (0xE971, 0xE966, 0xBF, 8, 1, 0),
    "BattleEnemyLevels": (0xEB41, 0xEB1E, 0xBF, 2, 3, 0),
    "BattleResultExceptions": (0xEDD2, 0xEDA5, 0xBF, 6, 3, 2),
    "BattleEndEffects": (0xEE32, 0xEDF8, 0xBF, 9, 4, 2),
}
LAYOUTS = {k: (0x3E0000+a, n, 0x3E0000+p, op, 0, "battle rule")
           for k, (a, p, op, n, _, _) in ROWS.items()}


def extent(name):
    n, size, end = ROWS[name][3:]
    return n*size+end


def field(name, at, token, n):
    count, size, end = ROWS[name][3:]
    if end and at == count*size:
        return n == end and token == (".db" if end == 1 else ".dw")
    if size == 1:
        return not at and token == ".db" and n == count
    if name == "BattleDemoRoster":
        return token == ".db" and ((at % size, n) in ((0, 3), (3, 6), (9, 6), (15, 6)))
    if name in ("BattleResultExceptions", "BattleEndEffects", "BattleStatusEffects"):
        return (at % size, token, n) in ((0, ".dw", 2), (2, ".db", size-2))
    if name == "BattleEquipmentProperties":
        return (at % 4, token, n) in ((0, ".db", 1), (1, ".dw", 2), (3, ".db", 1))
    return token == ".db" and n == size and at % size == 0


def parse(name, data):
    count, size, end = ROWS[name][3:]
    require(len(data) == extent(name) and data[count*size:] == bytes([255])*end,
            "Battle record size or terminator")
    body = data[:count*size]
    rows = [list(body[i:i+size]) for i in range(0, len(body), size)]
    if name == "BattleDemoRoster":
        roster = []
        for i, row in enumerate(rows):
            require(row[0] == 240+i and row[2] == 6 and sorted(row[3:9]) == list(range(6))
                    and sorted(row[9:15]) == list(range(6)) and max(row[15:]) <= 31, "Demo party")
            roster.append(dict(encounter=row[0], formation=row[1], count=row[2], placement=row[3:9],
                               sprites=row[9:15], flags=row[15:]))
        return roster
    if name == "BattleEquipmentProperties":
        active = [r[0] for r in rows if r[0] != 255]
        require(len(set(active)) == len(active) and
                all(not (hi & 248 or mask & 192) and (item != 255 or not (lo or hi or mask))
                    for item, lo, hi, mask in rows), "Equipment masks")
        return [dict(item=item, flags=lo+256*hi, schools=mask) for item, lo, hi, mask in rows]
    if name == "BattleClearByte":
        require(body == bytes(1), "Workspace fill")
    if name == "BattleOppositeFacings":
        require(all(b == i ^ 1 for i, b in enumerate(body)), "Opposite headings")
    if name == "BattleSavedFields":
        require(list(body) == [*range(30, 37), *range(71, 75), *range(91, 99)], "Actor snapshot")
    if name == "BattleRoundMasks":
        require(not body[0] & 48 and body[0] & 192 == 192 and body[7] == 255, "Round flag retention")
    if name == "BattleFieldBonuses":
        require(list(body) == [8, 16, 24, 32, 1, 2], "Field categories")
    if name == "BattleActorFields":
        require(list(body) == [0, 8, 16, 24, 32, 1, 2, 3], "Actor affinity")
    if name == "BattleEnemyLevels":
        require(max(body) < 32, "Enemy low bits")
    if name == "BattleEndModes":
        require(list(body) == [10, 11, 12, 14, 15, 16, 19], "Scenario modes")
    if name == "BattleClassMasks":
        require(all(v == 1 << i for i, v in enumerate(body)), "Class bits")
    if name == "BattleImmunityMasks":
        require(all(not (a & (a-1) or b & (b-1)) and a and b for a, b in rows), "Immunity bit pairs")
    if name in ("BattleResultExceptions", "BattleEndEffects", "BattleStatusEffects"):
        out = []
        for low, high, *payload in rows:
            mask = low+256*high
            require(mask and mask & (mask-1) == 0, "Single trigger bit")
            if name == "BattleResultExceptions":
                require(payload[0] & 127 < 5, "Exception actor")
            elif name == "BattleEndEffects":
                require(payload[0] <= 2 and payload[1] <= 6, "Scenario outcome")
            else:
                require(payload[1] == 255, "Status record pad")
            out.append(dict(mask=mask, parameters=payload))
        return out
    return list(body) if size == 1 else rows


def inspect(name, image, starts, data):
    for pc, delta, opcode in {
        "BattleDemoRoster": [(0xC3E8+i*7, i+1, 191) for i in range(8)]+[(0xC428, 9, 191), (0xC431, 15, 191)],
        "BattleStatusEffects": [(0xDADC, 2, 191)],
        "BattleImmunityMasks": [(0xDF1E, 1, 191)],
        "BattleResultExceptions": [(0xEDB9, 2, 223)],
        "BattleEndEffects": [(0xEE07, 2, 191), (0xEE0F, 3, 191)],
    }.get(name, []):
        p = 0x3E0000+pc
        require(starts.get(p) == 4 and image[p] == opcode
                and int.from_bytes(image[p+1:p+4], "little") == 0xFE0000+ROWS[name][0]+delta,
                "Additional battle record reader")
    return parse(name, data)


def action_fields(data, width):
    """Alternate action tables only. A byte ID selects a candidate record."""
    require(width in (14, 16) and len(data) == 256*width, "Alternate action extent")
    fields = set()
    suspect = []
    for i in range(256):
        effect, category = data[i*width+11:i*width+13]
        low, high = effect & 7, (effect >> 3) & 7
        require(low <= 3 and high <= 4, "Environment outside the selected subtable")
        fields.add(effect & 127)
        if category & 15 > 10:
            suspect.append(i)
    return dict(environment=sorted(fields), category_above_ten=suspect)


def alternate_actions(image):
    """Independent domain checks for PlayerAttacks and EnemyAttacks."""
    reports = {}
    for a, width in ((0x3E0F00, 14), (0x3E1D00, 16)):
        reports[f"{0xC00000+a:06X}"] = action_fields(image[a:a+256*width], width)
    return reports


# The guarded setup paths use a sentinel. The target effect table has no blanks.
UNUSED = {"EffectStatHandlers": (5, 11, 23, 31, 39),
          "CombinationHandlers": (10, 11, 17, 18, 19, 31)}


def live_slot(name, index, word):
    empty = index in UNUSED[name]
    require((word == 65535) == empty, "Incorrect battle dispatch placeholder")
    return not empty


def dispatch(name, words, image, starts):
    """Check C2 consumers, including the D7 words that are dispatched through WRAM."""
    more = {
        "EffectStatHandlers": {0x6A96: "BFDF69C2", 0x6D37: "BFDF69C2",
                               0x6D42: "7CDF69", 0x7E46: "FCDF69"},
        "CombinationHandlers": {0x6DEA: "8D000A", 0x6DED: "C9FFFF",
                                0x6DF2: "F003", 0x6DF4: "6C000A"},
    }
    for pc, raw in more[name].items():
        p, code = 0x20000+pc, bytes.fromhex(raw)
        require(starts.get(p) == len(code) and image[p:p+len(code)] == code, "Battle dispatch reader")
    live = [v for i, v in enumerate(words) if live_slot(name, i, v)]
    expected = 47 if name == "EffectStatHandlers" else 7
    require(len(set(live)) == expected and all(0x20000+v in starts for v in live),
            "Unresolved effect or combination")
    return live


def weapon_defaults(classes, records):
    """Check the player action domain feeding the unguarded setup call at C2:7E46."""
    require(len(classes) == 32*3 and len(records) == 256*14, "Weapon group extent")
    result = []
    for i, action in enumerate(classes[::3]):
        if action == 255:
            action = 0
        effect, field = records[14*action+10:14*action+13:2]
        require(effect < 52 and effect not in UNUSED["EffectStatHandlers"], "Invalid default effect")
        result.append(dict(group=i*8, action=action, effect=effect, category=field & 15))
    unexpected = {r["action"] for r in result if r["category"] > 10}
    require(unexpected == set(action_fields(records, 14)["category_above_ten"]),
            "High categories outside weapon defaults")
    return result
