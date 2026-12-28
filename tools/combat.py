"""Replay the forest encounter and verify the C2 calculations against Mesen."""
from collections import Counter
import json
from struct import unpack

from . import routes
from .cartridge import require
from .growth import roll
from .members import hp
from .route_coverage import Coverage, samples

CASES = dict(escape=10780, victory=12450, normal=13320, skill=13190, spell=12810, defeat=11680)
ROUND = (0x1DF4, 0x1E08, 0x44EF, 0x52BC, 0x60CA)
COMBATANTS = (0x2000, 0x2080, 0x2280, 0x2300, 0x2380, 0x2400, 0x2480)
COMMANDS = (0x153D, 0x154C, 0x155B, 0x156A, 0x1579, 0x1597, 0x15A6)


def accuracy(image, pc, params, actor):
    """Effective evasion and the three normal attack curves at the percent roll."""
    base, _, _, _, a, b, _, _, level, _, _, weapon = params
    threshold = 4*(image[0x3E0000+4*weapon] & 7)
    evade = min(99, (actor[32]+actor[17]) & 255)
    if pc == 0x8AF6:
        return max(0, base+b+level+max(0, a-threshold)-2*evade)
    if pc == 0x8B8B:
        return max(0, base+level//2+4*max(0, a-threshold)-2*evade)
    require(pc == 0x8C40, "Accuracy variant")
    return max(0, base+level+4*(max(0, b-threshold)+max(0, a-18))-3*evade)


def power(image, spell, params, hits, die):
    """Mirror the low-word products and truncation points of C2:8F22/93E7."""
    _, p, _, scale, a, _, _, defense, _, multiplier, _, weapon = params
    bonus = max(0, a-19)//2
    if spell:
        term = ((a+4)*(multiplier+bonus+1)) & 65535
        return (4*p+((term*scale & 65535) >> 2)+die) & 65535
    term = ((50-multiplier+8*a)*multiplier & 65535) >> 5
    strength = image[0x3E0001+4*weapon] & 127
    contribution = max(0, strength-defense//2)*(multiplier+bonus+scale) & 65535
    return (4*p*hits+term*scale+contribution//2+die) & 65535


def damage(image, base, defense, actor):
    if actor[5] & 64 or defense & 128:
        return 0
    factor = max(0, 128-defense-actor[33]//2)
    return max(0, (base*factor//128 & 65535)-defense*image[0x3E3174])


def draws(image, rows):
    events = [r for r in rows if r[1] == "rand"]
    require(events and len(events) % 2 == 0, "Unpaired combat RNG")
    result = []
    for start, end in zip(events[::2], events[1::2]):
        _, _, pc, pos, lo, hi, ret = start
        addr = ret-2
        require(pc == 0xC2032E and image[0x20000+addr:0x20003+addr] == bytes.fromhex("202E03"),
                "Bad RNG call site")
        after, value = roll(image, pos, lo, hi)
        require(end[2:] == (0xC20378, after, value, hi), "Combat range draw")
        result.append(dict(frame=start[0], caller=f"C2{addr:04X}", index=pos, low=lo, high=hi,
                           value=value, after=after))
    return result


def turn_order(scores):
    require(len(scores) == 7 and 255 not in scores, "Unexpected forest roster")
    return [COMMANDS[i] for i in sorted(range(7), key=lambda i: -scores[i]) if scores[i]]


def command(row):
    pos = row[4]-0x153D
    require(row[4] in COMMANDS, "Command overlay")
    return row[5].to_bytes(150, "big")[pos:pos+15]


def turns(image, rows):
    rounds, choices = [], []
    pending = []
    for r in rows:
        if r[1] != "order":
            continue
        pc = r[2] & 65535
        if pc == 0x5B16:
            page, limit, slot = r[8:11]
            actions = r[13].to_bytes(18, "big")
            require(page in (0, 8) and slot <= limit <= 7 and command(r)[8] == actions[page+slot]
                    and command(r)[10] == actions[16+page//8], "Enemy action table")
            choices.append(dict(actor=r[3], page=page, limit=limit, slot=slot, action=command(r)[8]))
        if pc == 0xBC72:
            table = 0x3E68CB+11*(r[11] & 127)
            target = next((i for i in range(5) if image[table+i] >= r[10]), 5)
            require(target == r[8], "Formation roll")
            choices[-1].update(target=target, roll=r[10])
        if pc == 0x5305 and command(r)[5] != 13:
            require(choices[-1]["actor"] == r[3] and choices[-1]["target"] == command(r)[5],
                    "AI target assignment")
        if pc == 0x6141:
            require(not pending, "Unconsumed first round")
            scores = list(r[6].to_bytes(12, "big")[:7])
            pending = turn_order(scores)
            rounds.append(dict(scores=scores, order=pending.copy(), executed=[]))
        if pc == 0x6206:
            slots = unpack("<13H", r[7].to_bytes(26, "big"))
            require(list(slots[:len(pending)+1]) == pending+[65535] and not any(r[6].to_bytes(12, "big")[:7]),
                    "Battle sort or sentinel")
        if pc == 0x6231:
            require(pending and pending.pop(0) == r[4], "Battle execution order")
            c = command(r)
            rounds[-1]["executed"].append(dict(pointer=r[4], actor=c[0], target=c[5], bank=c[7],
                                                action=c[8], item=c[10]))
    require(len(choices) == sum(1 for r in rows if r[1:3] == ("order", 0xC25AE6)), "AI completion")
    return rounds, choices


def fixture(before, target):
    require(target in COMBATANTS[2:], "Defeat needs an enemy hit on the party")
    buf = bytearray(before)
    for base in COMBATANTS[2:]:
        p = base-8192
        buf[p+20:p+22] = bytes([int(base == target), 0])
        if base != target:
            buf[p+5:p+8] = bytes([128, 0, buf[p+7] & 132])
    return buf


def roster(case, rows):
    """Reconcile every change of +04..07 and +14..1D between phase snapshots."""
    cur, fixture_target, writes = None, None, []
    phases = []
    for r in rows:
        if r[1:3] == ("effect", 0xC29A53):
            fixture_target = r[4]
        if r[1] == "phase":
            raw = r[9].to_bytes(1280, "big")
            if r[2] == 1:
                require(case == "defeat" and phases[-1][2] == 0 and
                        fixture(cur, fixture_target) == raw and phases[-1][3:9] == r[3:9]
                        and phases[-1][10:] == r[10:], "Defeat fixture altered other state")
            elif cur is not None:
                require(all(x == y for i, (x, y) in enumerate(zip(cur, raw))
                            if i % 128 in (4, 5, 6, 7) or 20 <= i % 128 <= 29), "Missing actor write")
            cur = bytearray(raw)
            phases.append(r)
        if r[1] != "actor":
            continue
        _, _, pc, address, old, new = r[:6]
        i = address-8192
        require(0 <= i < 1280 and cur[i] == old, "Actor write ordering")
        cur[i] = new
        if old == new:
            continue
        expected = {
            0x2647: old | 32, 0x9FBC: old | 1, 0x9D06: old & 248, 0x9B85: old & 132,
            0x9BB8: old | 1, 0x9B75: 128, 0x9CCF: 128, 0x9CD6: 0, 0x5303: old | 1,
            0x9AF0: 0, 0x9ADB: 0, 0x9B65: old-1, 0xDD39: old+1,
            0xE92E: old & 252, 0xE940: old & 159,
        }
        if pc & 65535 in expected:
            require(new == expected[pc & 65535], "Condition or resource transition")
        elif pc == 0xC29FC5:
            require((old, new) in ((0, 2), (1, 33)), "Primary condition")
        else:
            require(pc in (0xC29BC5, 0xC2A44C, 0xC2B74E, 0xC2DCE8), "Unmodeled combat write")
        writes.append(dict(frame=r[0], pc=f"{pc:06X}", address=f"{address:04X}", old=old, new=new))
    ordinary = [r for r in phases if r[2] > 1]
    stages = list(ROUND[:2] if case == "escape" else ROUND)
    if case in ("normal", "skill"):
        stages += [0xD1FF, *ROUND]
    stages += [0xDA2E, 0xE280, 0x0837]
    require([r[2]-0xC20000 for r in ordinary] == stages and
            len(phases)-len(ordinary) == 2*(case == "defeat"), "Encounter phases")
    selectors = dict(zip(ROUND, (0, 1, 3, 2, 4)))
    selectors.update({0xD1FF: 5, 0xDA2E: 3 if case == "escape" else 5, 0xE280: 6, 0x0837: 7})
    require(all(r[3] == selectors[p] for p, r in zip(stages, ordinary)), "Phase selector")
    outcome = {"escape": (3, 0), "defeat": (2, 0)}.get(case, (0, 2))
    require(all(r[4] & 1 and r[5:7] == outcome for r in ordinary[-3:]), "Battle outcome")
    actors = ordinary[0][9].to_bytes(1280, "big")
    require(ordinary[0][8] == 5 and [hp(actors, a-8192+20) for a in COMBATANTS] ==
            [74, 88, 170, 75, 85, 70, 75], "Forest formation")
    end = ordinary[-3][9].to_bytes(1280, "big")
    standing = [not (end[i+5] & 192 or end[i+7] & (128 if i < 640 else 132))
                for i in (a-8192 for a in COMBATANTS)]
    require(any(standing[:2]) == (case in ("escape", "defeat")) and
            any(standing[2:]) == (case != "defeat"), "Surviving sides")
    entry, field = [r for r in rows if r[1] in ("enter", "field")]
    require(entry[2:7] == (0xC20000, 6, 592, 96, 464) and field[2] == 0xC0B013
            and entry[3:7] == field[3:7] and field[0] > ordinary[-1][0], "Forest handoff")
    before, after = (r[8].to_bytes(768, "big") for r in (entry, field))
    post = ordinary[-2][9].to_bytes(1280, "big")
    change = []
    for p in range(640, 1280, 128):
        actor = post[p:p+128]
        k = actor[0]*128
        require(k < 768 and hp(after, k+20) == hp(actor, 22), "Field HP refill")
        for offset in (*range(22, 30), *range(37, 48), 122):
            require(after[k+offset] == actor[offset], "Field participant copy")
            if before[k+offset] != actor[offset]:
                change.append((actor[0], offset, before[k+offset], actor[offset]))
    require(bool(change) == (case != "escape") and field[7] == (8 if case == "skill" else 0),
            "Forest progression")
    return dict(writes=writes, changes=change, outcome=outcome, field_frame=field[0],
                phases=[(r[0], r[3]) for r in ordinary])


def effects(image, rows, case):
    last = None
    result, checks, costs, recovery = [], [], [], []
    threshold = None
    for i, r in enumerate(rows):
        if r[1:3] == ("order", 0xC26231):
            action = command(r)
        if r[1:3] == ("rand", 0xC20378):
            last = r
        if r[1] != "effect":
            continue
        frame, _, site, source, dest, pointer, _, amount, base, flags = r[:10]
        pc = site & 65535
        actor, params, status = (r[j].to_bytes(n, "big") for j, n in ((10, 36), (11, 12), (19, 14)))
        if pc in (0x8AF6, 0x8B8B, 0x8C40):
            threshold = accuracy(image, pc, params, actor)
            require(threshold == r[14], "Strike accuracy")
        if pc in (0xA377, 0xA392) and threshold is not None:
            require(last[4:] == (r[15], 100) and (last[4] <= threshold) == (pc == 0xA377),
                    "Strike comparison")
            checks.append(dict(target=dest, threshold=threshold, die=last[4], hit=pc == 0xA377))
            threshold = None
        if pc == 0xA376:
            require(status[5] == r[13] == r[16] and bool(status[11] & 128) == (r[13] == 0)
                    and bool(status[6] == 3) == (r[13] == 0), "Miss flags")
        if pc == 0xB74E:
            address = source+r[17]
            write = rows[i+1]
            require(r[17] in (26, 28) and write[1:4] == ("actor", site, address) and
                    write[5] == r[16] == max(0, write[4]-r[18]), "Point deduction")
            if r[18]:
                costs.append((source, action[7], action[8], r[17], write[4], write[5]))
        if pc in (0x8F22, 0x93E7):
            spell = pc == 0x93E7
            require(source in COMBATANTS and dest in COMBATANTS and r[13] > 0, "Power arguments")
        if pc == 0x99D5:
            require(last[3:] == (r[21], r[15], 3*params[8]) and
                    power(image, spell, params, r[13], r[15]) == base, "Battle power")
            expected = damage(image, base, params[7], actor)
        if pc in (0x9A50, 0x9A53, 0x9A81, 0x9BBB, 0x9AD3, 0x9A9B):
            require(amount == expected and not flags & 16, "Adjusted battle damage")
        if pc == 0x9A81:
            old = hp(actor, 20)
            require(old and amount == hp(status, 12), "Damage result word")
        if pc in (0x9BBB, 0x9AD3):
            require((old <= amount) == (pc == 0x9AD3), "Lethal branch")
        if pc == 0x9A9B:
            new = max(0, old-amount)
            require(hp(actor, 20) == new and status[11] & 1, "Target HP")
            result.append(dict(frame=frame, source=source, target=dest, command=pointer,
                               spell=spell, power=base, damage=amount, before=old, after=new))
        if pc == 0xA44C:
            healed = min(hp(actor, 22), hp(actor, 20)+amount)
            require(rows[i+1][1:4] == ("actor", site, dest+20) and rows[i+1][5] == healed == r[16],
                    "Round recovery")
            recovery.append((dest, hp(actor, 20), healed))
    require(costs == {"spell": [(0x2480, 1, 0xBF, 28, 6, 5)],
                      "skill": [(0x2380, 0, 0x38, 26, 10, 9)]}.get(case, []), "Paid actions")
    require(len(result) == dict(normal=5, victory=5, skill=6, spell=5, defeat=1, escape=0)[case],
            "Damage count")
    if case == "spell":
        require([hit["damage"] for hit in result if hit["spell"]] == [61, 41], "Spell targets")
    if case == "victory":
        require(any(not r["hit"] for r in checks) and any(r["damage"] == 0 for r in result),
                "Separate miss and zero")
    if case == "skill":
        require(recovery == [(0x2080, 7, 11)], "Enemy recovery")
    return dict(effects=result, checks=checks, costs=costs, recovery=recovery)


def check(root, output, image, spans):
    folder = output/"combat"
    folder.mkdir(exist_ok=True)
    report = folder/"report.json"
    report.unlink(missing_ok=True)
    coverage = Coverage(output, spans, image)
    results, signatures = {}, {}
    callers = Counter()
    for side, rom in (("original", image), ("rebuilt", (output/"rs3.sfc").read_bytes())):
        seed = routes.forest_state(root, output, rom, side)
        for case, end in CASES.items():
            trace = routes.replay(root, output, rom, side, "combat", case,
                                  seed=seed, fixture=case == "defeat")
            rows, _ = routes.read(trace, case, end)
            signature = ({pc: (s[0].opcode, s[0].state) for pc, s in samples(rows).items()},
                         [r for r in rows if r[1] != "cpu"])
            if side == "rebuilt":
                require(signature == signatures.pop(case), f"Combat replay differs in {case}")
                continue
            signatures[case] = signature
            rng = draws(rom, rows)
            callers.update(r["caller"] for r in rng)
            rounds, choices = turns(rom, rows)
            from .resources.combat_checks import forest
            initial = next(r for r in rows if r[1]=="phase" and r[2]>1)
            forest(rom,initial[9].to_bytes(1280,"big"))
            results[case] = dict(coverage=coverage.record(case, rows), fixture=case == "defeat",
                                 rng=rng, rounds=rounds, choices=choices,
                                 **roster(case, rows), **effects(rom, rows, case))
    totals = coverage.save(folder)
    report.write_text(json.dumps(dict(routes=results, totals=totals, callers=callers,
                                      paired=True), indent=2, sort_keys=True)+"\n")
    print("PASS encounter, AI, commands, effects, outcomes and return", totals)
