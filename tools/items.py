"""Exercise the field item menu without modifying the cartridge."""
from .cartridge import require
from .tables import item_effect


def steps(pairs, effect):
    """Predict post-update bytes directly from a capped linear ramp."""
    require(len(pairs) == 6, "Expected three value and limit pairs")
    for t in range(1, 33):
        result = bytearray(pairs)
        for offset in effect["fields"]:
            i = offset - 24
            current, cap = pairs[i:i+2]
            require(current <= cap, "Invalid resource fixture")
            amount = effect["amount"]
            gain = min(cap-current, 255 if amount == "full" else amount)
            result[i] += t*gain//32
        yield bytes(result)


def validate(case, rows, rom):
    require(rows[0][1:] == ("room", 7, 0, 0x25F, 0x128, 0x70, 100), "Item seed")
    fixture, = [r for r in rows if r[1] == "fixture"]
    item = 233 if case == "group" else 224
    raw = 0x3E9738+2*(item-224)
    effect = item_effect(int.from_bytes(rom[raw:raw+2], "little"))
    start = bytes([40]*6 if case == "atcap" else [1, 40, 2, 40, 3, 40])
    stacks = bytes([item, 2, 3, 2, 5, 2])
    require(fixture[4] == 1 and fixture[5].to_bytes(6, "big") == start and
            fixture[6].to_bytes(8, "big")[:6] == stacks and fixture[7:] == (0, 0), "Bad fixture")
    visits = [r for r in rows if r[1] == "item"]
    path = [r[2] & 65535 for r in visits]
    require(path[0] == 0x7206 and path[-1] == 0x3854, "Item entry/exit")
    expected = []
    bag = stacks + bytes([255, 0])
    if case == "move":
        require(path.index(0x7501) < path.index(0x79FE), "Expected swap then store")
        before = next(r for r in visits if r[2] == 0xC579FE)
        require(before[3] == 8 and before[5].to_bytes(8, "big") == bytes([3, 2, item, 2, 5, 2, 255, 0]),
                "Wrong storage source")
        bag = bytes([item, 2, 5, 2, 255, 0, 255, 0])
    elif case == "atcap":
        require(0x76DB in path and 0x74BC not in path, "Consumed at capacity")
    else:
        require((0x745F if effect["single"] else 0x74A5) in path and path.count(0x74BC) == 1,
                "Item target or consumption")
        expected = list(steps(start, effect))
        bag = bytes([item, 1])+bag[2:]
    actual = [r[4].to_bytes(6, "big") for r in visits if r[2] == 0xC57789]
    require(actual == expected, "Effect ramp mismatch")
    last = rows[-1]
    require(last[1] == "end" and last[4] == 1 and last[5].to_bytes(6, "big") ==
            (expected[-1] if expected else start) and last[6].to_bytes(8, "big") == bag and
            last[7:] == (0, 2 if case == "move" else 0), "Incorrect item result")
    return dict(item=item, updates=len(actual), final=last[5].to_bytes(6, "big").hex(),
                storage_delta=last[8], path=[f"{n:04X}" for n in path])
