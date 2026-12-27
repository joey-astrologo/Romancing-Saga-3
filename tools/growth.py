"""Independent reconstruction of award order, probabilities and HP growth."""
from math import isqrt

from .cartridge import require
from .members import hp, points


def roll(image, pos, low, high):
    require(0 <= pos < 1024 and 0 <= low <= 255 and 0 <= high <= 255, "Battle RNG bounds")
    if high <= low:
        return pos, 0
    return (pos+1) & 1023, low+image[0x17E63C+pos] % (high-low+1)


def chance(image, current, target):
    return image[0x3E31AA+min(20, max(0, 10+current-target))]


def thresholds(image, actor, rank):
    require(actor[0] < 48, "Growth actor ID")
    start = 0x3E31BF+16*actor[0]
    affinity = image[start:start+16]
    actions = hp(actor, 52)
    bonus = actor[122]*image[0x3E317E] >> 8
    result = [0]*16
    for i in range(11):
        if actions & (0x8000 >> i) and affinity[i] != 255:
            result[i] = chance(image, actor[37+i], (affinity[i]+rank+bonus) & 255)
    for i, mask, levels in ((13, 0xF800, actor[37:42]), (14, 0x07E0, actor[42:48])):
        if actions & mask and affinity[i] != 255:
            result[i] = chance(image, actor[27+2*(i-13)], points(levels))
    factor, divider = image[0x3E3170:0x3E3172]
    if affinity[15] != 255:
        score = (hp(actor, 22)*factor & 65535)//divider & 255
        result[15] = chance(image, score, (affinity[15]+rank) & 255)
    return result, isqrt(sum(actor[37:49]))//2


def award(image, rows):
    require(rows[0][1] == "growth" and rows[0][2] == 0xC2DBE6, "Award start")
    _, _, _, address, data, packed, _, _, _, _, _, _, rank = rows[0]
    actor = bytearray(data.to_bytes(128, "big"))
    values, penalty = thresholds(image, actor, rank)
    raw = packed.to_bytes(17, "big")
    # 0B/0C retain scratch values. They are skipped by the selector loop.
    require(raw[:11] == bytes(values[:11]) and raw[13:] == bytes(values[13:]+[penalty]),
            "Growth thresholds or penalty")
    base = 0x3E34BF+16*actor[50]
    require(actor[50] < 8, "Growth order selector")
    order = image[base:base+16]
    cursors = [i for i, r in enumerate(rows) if r[1:3] == ("growth", 0xC2DC07)]
    require([rows[i][8] for i in cursors] == list(range(0xC00000+base, 0xC00000+base+16)),
            "Award cursor sequence")
    draws, gains = [], []
    for selector, a, b in zip(order, cursors, cursors[1:]+[len(rows)]):
        trace = rows[a:b]
        samples = [r for r in trace if r[1] == "roll"]
        if selector in (11, 12):
            require(not samples, "Skipped selector drew a random number")
            continue
        offset = {13: 27, 14: 29, 15: 22}.get(selector, 37+selector)
        amount = hp(actor, 22) if selector == 15 else actor[offset]
        cap = 999 if selector == 15 else 250 if selector >= 13 else 50
        if values[selector] == 0 or amount >= cap:
            require(not samples, "Inactive award drew a random number")
            continue
        require(len(samples) in (2, 4), "Missing growth draw")
        for j in range(0, len(samples), 2):
            begin, end = samples[j:j+2]
            low, high = (1, actor[33]//4) if j else (0, 255)
            pos, number = roll(image, begin[3], low, high)
            require(begin[2] == 0xC2032E and begin[4:] == (low, high, high if j else values[selector])
                    and end[2:6] == (0xC20378, pos, number, high), "Growth RNG state")
            draws.append(dict(index=begin[3], value=number, selector=selector, low=low, high=high))
        success = samples[1][4]+1 < values[selector]
        require(len(samples) == (4 if selector == 15 and success else 2), "Unexpected HP die")
        if success:
            gain = 2+actor[33]//4+samples[3][4] if selector == 15 else 1
            new = min(cap, amount+gain)
            gains.append(dict(offset=offset, old=amount, new=new))
            actor[offset] = new & 255
            if selector == 15:
                actor[23] = new >> 8
            values = [max(0, v-penalty) for v in values]
    actor[122] = 0 if gains else min(255, actor[122]+1)
    last = rows[-1]
    require(last[1:4] == ("growth", 0xC2DC52, address) and
            actor == last[4].to_bytes(128, "big"), "Battle record after growth")
    return dict(id=actor[0], address=address, hp=hp(actor, 22), rank=rank, draws=draws,
                order=actor[50], gains=gains, penalty=penalty, dry=actor[122])


def check(rows, image):
    parties = [r for r in rows if r[1] == "party"]
    require(len(parties) == 2 and all(r[3] == 6 for r in parties), "Forest team")
    before, after = [r[2].to_bytes(768, "big") for r in parties]
    require(list(before[::128]) == list(after[::128]) == [0, 1, 2, 3, 4, 6], "Party identity")
    events = [r for r in rows if r[1] in ("growth", "roll")]
    starts = [i for i, r in enumerate(events) if r[2] == 0xC2DBE6]
    stops = [i for i, r in enumerate(events) if r[2] == 0xC2DC52]
    require(len(starts) == len(stops) == 5, "Growth actor count")
    results = [award(image, events[a:b+1]) for a, b in zip(starts, stops)]
    require([r["id"] for r in results] == [4, 0, 1, 2, 3], "Battle order")
    expected = {r["id"]: r["hp"] for r in results}
    require(expected == {4: 170, 0: 81, 1: 85, 2: 78, 3: 75} and
            sum(len(r["draws"]) for r in results) == 17, "Growth results")
    for i in range(0, 768, 128):
        value = expected.get(after[i], hp(before, i+22))
        require(hp(after, i+20) == hp(after, i+22) == value, "Field HP after victory")
    return results
