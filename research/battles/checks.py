"""Assertions on observed events, not simulations of the battle engine."""
from collections import defaultdict, namedtuple
from research import require
from .native import CASES, WORMHOLE

Packet = namedtuple("Packet", "command move target flags fp hp enemy wp jp deferred status effects ally")


def trace(lines, name, frames=None):
    # routes.lua emits decimal frame numbers, hex payloads and one final route ID.
    if frames is None:
        frames = CASES[name].get("frames", 2400)
    require(lines and lines[-1] == f"DONE {frames} {name}",
            f"{name} incomplete")
    events = defaultdict(list)
    previous = 0
    last = int(lines[-1].split()[1])
    for line in lines[:-1]:
        tag, frame, *args = line.split()
        require(previous <= int(frame) <= last and tag != "DONE", "Out of order capture")
        previous = int(frame)
        events[tag].append(tuple(int(x, 16) for x in args))
    return events


def check(name, lines, *, mage_ring=False, route=None):
    cfg = CASES[name]
    e = trace(lines, route or name, cfg.get("frames",2400))

    def expect(test, detail):
        require(test, f"{name} • {detail}")

    def one(key):
        expect(len(e[key]) == 1, f"Expected one {key}, saw {len(e[key])}")
        return e[key][0]

    def packets(key):
        return [Packet(*row) for row in e[key]]

    expect((cfg.get("wipe") or e["menu"]) and one("last")[0] == 769, "Missing initial position or menu")
    if "delta" in cfg:
        menu = 0x011a if name == "reverse" else 0x021a4b
        expect(e["menu"] == [(menu, 1)] and not e["accepted"], "Open Delta list")
        return dict(menu=f"{menu:X}", learned_bit=cfg["delta"])
    if name == "empty":
        expect(e["menu"] == [(0x0304515f, 0)] and not e["accepted"] and not e["ordered"],
               "Zero FP selection")
        return dict(fp=0, accepted=False)
    if name in ("escape", "ko", "loss"):
        result = one("result")
        expect(result == {"escape": (3, 0, 10, 10), "ko": (2, 0, 1, 1),
                          "loss": (1, 0, 0, 0)}[name], "Outcome or LP")
        if name != "escape":
            expect(one("poison")[:3] == (2, 0, 1), "Two active members")
            expect(e["life"] == [(a, result[2], 128 if name == "loss" else 0)
                                 for a in (0x2280, 0x2300)], "Both poison results")
        expect(e["leader"] == ([(0x2280,)] if name == "loss" else []), "Leader loss")
        return dict(outcome=result[0], lp=result[2:])

    end = Packet(*one("endturn"))
    paid, charge = packets("paid"), packets("charge")
    expect(paid and len(paid) == len(charge), "Unpaired payment observations")
    if name in WORMHOLE:
        fp = cfg.get("fp", 1)
        expect(e["menu"][0] == (0x0304515f, fp), "Commander list")
        expect(Packet(*one("accepted")).move == 0x51, "Wormhole selection")
        prepare = Packet(*one("prepared"))
        expect(prepare[:5] == (0x1588, 0x51, 0x8b, 4, fp), "Waiting command")
        first = packets("action")[0]
        expect(first.move == cfg["enemy"] and first.hp == 930 and first.enemy == 10000,
               "Initial attack")
        off, bypass = cfg.get("unarm"), cfg.get("bypass")
        expect(first.flags == (0 if off else 4), "Arming")
        count = 2 if name == "twice" else 1
        if not off:
            data = 0xfe1d00 + 16 * first.move
            targets = 5 if name in ("sun", "freeze", "thunder") else count
            expected = [(data, 4, 11 if bypass and i else 0x8b, i) for i in range(targets)]
            expect(e["gate"][:targets] == expected, "Wrong gate, waiting state or target")
        else:
            expect(not e["gate"], "Inactive gate")
        if name == "twice":
            expect(one("pair") == (128, 128), "Both attacks should come from the same enemy")
        hits = [p for p in paid if p.move == 0x51 and p.command == 0x1588]
        if bypass:
            expect(e["bypass"] == [(data,)] * count and len(e["roll"]) == count
                   and len(e["returnhit"]) == count, "Diagnostic counter path")
            expect([(p.target, p.fp) for p in hits] ==
                   [(0x80 + cfg.get("group", 0), fp-i-1) for i in range(count)], "Counter costs")
            expect((end.hp, end.ally, end.fp) == (930, 930, fp-count), "Hit cancellation")
            expect(end.enemy == (10000 if name == "second" else 10000-30*count), "Response damage")
        else:
            expect(not (hits or e["bypass"] or e["roll"]) and end.fp == fp, "Unexpected response")
            expect(e["decision"] and e["decision"][0][1] == 2, "Rejected counter")
            if not off:
                expect(e["decision"][:targets] == [(data, 2, 0x8b)] * targets, "Counter rejection")
            if name == "round":
                expect(packets("after")[0].hp < 930, "First incoming hit")
                expect(any(p[:3] == (0x1588, 0x51, 0x8b) for p in packets("after"))
                       and len(paid) > 1, "Unabridged round must reach the waiting order")
            else:
                expect(end.hp < 930 and end.enemy == 10000 and not e["returnhit"], "Incoming hit")
            if name in ("bolt", "disabled"):
                expect(end.hp == 597, "Matched Shadow Bolt control")
        if "group" in cfg:
            expect(one("group")[:2] == (128, 129), "Two different enemies")
            expect(one("targets") == (end.enemy, 9970 if name == "second" else 10000),
                   "Wrong counter recipient")
        expect(one("reset") == (0, end.fp+1, 0, 255), "Round cleanup")
        return dict(hp=end.hp, enemy=one("targets") if "group" in cfg else [end.enemy],
                    fp=[fp, end.fp, one("reset")[1]], counters=len(hits),
                    diagnostic=bool(bypass), checks=len(e["gate"]))

    if name in ("gap8", "gap9", "next", "clear", "shield", "guarder"):
        expect(e["evasion"] and e["difficulty"][0] == (12, cfg["level"], cfg["roll"]),
               "Skull Splitter level and draw")
        learn = e["learn"][0]
        expect(learn == (cfg["level"]-2, int(name == "next"), 0 if name == "gap8" else 255),
               "First evasion roll")
        if name == "gap8":
            actor, skill, slots = one("installed")
            expect(actor == 0x2280 and skill == 0xf8 and skill in slots.to_bytes(8, "big"),
                   "Evasion was not equipped")
        else:
            expect(not e["installed"], "Unexpected evasion learned")
        if "guard" not in cfg:
            return dict(level=cfg["level"], threshold=learn[0], draw=learn[1], learned=learn[2] == 0)
        expect(bool(e["guard"]) == (name != "clear"), "Shield activation")
        expect((end.hp, end.status) == {"clear": (269, 17), "shield": (436, 0),
                                       "guarder": (930, 0)}[name], "Damage and status")
        expect(e["allow"] == {"clear": [(0, 2)], "shield": [(4096, 0)], "guarder": []}[name]
               and e["extra"] == ([(149,), (149,)] if name == "clear" else []), "Secondary effect")
        return dict(hp=end.hp, status=end.status, checks=len(e["extra"]))

    if cfg.get("finish"):
        slot = cfg.get("slot", 0)
        if cfg.get("spark"):
            expect(one("sword") == (1, 19, slot) and one("spark") == (37, 27, 40, 19)
                   and charge[0].move == 37, "Actual weapon spark")
        previous = 0xff13ffff if cfg.get("spark") else (cfg["item"] << 24) | 0xff1105
        weapon = 0x4e if name == "cane" else 0x4c
        expect(one("weapon") == (slot, weapon, previous), "Weapon and input history")
        slots = bytearray(previous.to_bytes(4, "big"))
        slots[slot] = weapon
        replaced = int.from_bytes(slots, "big")
        restored = replaced if name in ("stale", "mismatch") else previous
        expect(one("replace") == (replaced,) and one("restore") == (replaced, previous)
               and one("restored") == (restored,) and one("result")[0] == 2, "Restore path")
        return dict(slots=[f"{n:08X}" for n in (previous, replaced, restored)])
    if cfg.get("wall"):
        expect(Packet(*one("accepted")).move == 0x54 and
               one("threshold") == (0x2500, cfg["proficiency"], 21), "Light Wall threshold")
    attr, before, after = {"slam": ("wp", 50, 41), "fire": ("jp", 50, 43)}.get(name, ("fp", 4, 2))
    if mage_ring:
        expect(name=="fire","Unexpected equipment exception")
        after = 47  # Enhanced F7 halves the fixed cost of seven, rounded down.
    repeats = 1 if name == "wall20" else 2
    expect(len(charge) == repeats and all(p.move == cfg.get("player", 0x54) for p in charge+paid),
           "Expected dispatch count")
    expect([p.flags & 1 for p in charge] == list(range(repeats)), "Deferred marker")
    balances = [getattr(p, attr) for p in charge + [end]]
    expect(balances == [before] + [after]*repeats and all(getattr(p, attr) == after for p in paid),
           "Point deductions")
    # The target can resist Fire Wall. Follow entry to damage resolution
    # independently of final HP, which can even be unchanged on a hit.
    expect([p.flags & 1 for p in packets("damage")] == ([1] if repeats == 2 else []),
           "Delayed damage resolution")
    return {attr: balances, "actions": repeats}
