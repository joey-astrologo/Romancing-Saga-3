"""Assisted special modes. Replay each image against measured inputs, then compare outcomes."""
import json

from . import routes, tables
from .cartridge import require, sha
from .route_coverage import Coverage, samples


def events(rows, kind, pc=None):
    return [r for r in rows if r[1] == kind and (pc is None or r[2] == pc)]


def one(rows, kind, pc):
    found = events(rows, kind, pc)
    require(len(found) == 1, f"Expected one {kind} at {pc:06X}")
    return found[0]


def requests(rows):
    return [r[3] for r in events(rows, "request")]


def path(rows, kind, *pcs):
    it = iter(r[2] for r in events(rows, kind))
    for pc in pcs:
        require(pc in it, f"Missing or out of sequence {kind} at {pc:06X}")


def levy(approval, industry, rate):
    """VM truncates the first product before multiplying by the selected rate."""
    require(0 <= approval <= 255 and 0 <= industry <= 255 and rate in (10, 20, 40), "Levy inputs")
    return ((approval*industry >> 8)*rate << 8), approval*(255-5*rate) >> 8


def government(case, rows, image):
    start = one(rows, "throne", 1)
    approval = 0 if case == "poor" else 100
    require(start[5:10] == (0, approval, 80, 0, 0), "Court fixture")
    ids = requests(rows)
    rate = {"tax": 10, "average": 20, "heavy": 40}.get(case, 0)
    amount = 0
    calc = {r[4]: r for r in events(rows, "throne", 0xC01BC6)}
    if rate:
        require(ids[:4] == [0x910, 0x914, 0x90E, 0x90F] and 0x95B in ids, "Levy script")
        before, after = calc[0xFC5AB2], calc[0xFC5AEE]
        require(before[6:10] == start[6:10] and before[12].to_bytes(32, "big")[16:19]
                == bytes([rate, approval, 80]), "Levy setup")
        amount, new = levy(approval, 80, rate)
        ram = after[12].to_bytes(32, "big")
        require(int.from_bytes(ram[19:21], "little") == approval*80 and ram[21:26]
                == bytes([5, rate*5, 0, 255, 255-5*rate]) and ram[27] == new
                and after[6:10] == (new, 80, amount & 65535, amount >> 16), "Levy arithmetic")
        approval = new
        require((0x961 in ids) == (amount >= 100000), "Proposal gate")
    else:
        expected = [0x910] if case == "quit" else [0x910, 0x914, 0x915, 0x910]
        require(ids == expected and 0xFC5AB2 not in calc, "Unexpected levy")
    final = amount-(100000 if case == "heavy" else 0)
    end = {"heavy": 0xFC6E55, "average": 0xFC6E5F}.get(case, 0xFC5976)
    require(events(rows, "throne")[-1][4:10] == (end, 0, approval, 80, final & 65535, final >> 16),
            "Treasury or approval after exit")
    return dict(income=amount, approval=approval, reserve=final, spent=amount-final, end=end)


def training(case, rows, image):
    if case == "start":
        scenario = one(rows, "scenario", 0xC30000)
        require(requests(rows) == [0xAAE, 0xAAF] and scenario[3:] == (128, 2) and
                one(rows, "training", 0xC30000)[3:9] == (0xAAF, 0xFCA74B, 1, 0x804, 0, 0x35),
                "Training battle request")
        require(0xC3431B in samples(rows), "Training battle entry")
        return dict(scenario=2, entry=0xC3431B)
    prep = case == "prep"
    end = {"prep": 0xFCA7EA, "standby": 0xFCA686, "guide": 0xFCA700}[case]
    state = events(rows, "training")
    require(requests(rows) == ([0xAAE, 0xAB0] if prep else [0xAAE])
            and not events(rows, "training", 0xC30000) and state[-1][4:9] == (end, 0, 0x804, 0, 5*prep),
            "Training exit or scenario flag")
    require(any(r[4:7] == (0xFCA67C, 1, 0x804) for r in state), "Training menu")
    if prep:
        require(one(rows, "training", 0xC50003)[9] == 10, "Training screen")
    else:
        require(not events(rows, "training", 0xC50003), "Unexpected preparation")
    if case == "guide":
        it = iter(r[4] for r in state)
        require(all(pc in it for pc in (0xFCA6B4, 0xFCA6E9, 0xFCA6FF, 0xFCA700)), "Guide pages")
    return dict(end=end, scenario=state[-1][8])


def strength(party, enemy, omitted_party, omitted_enemy):
    require(0 <= omitted_party <= party <= 255 and 0 <= omitted_enemy <= enemy <= 255, "Army counts")
    a, b = party-omitted_party, enemy-omitted_enemy
    return int(b == 0) | (2 if not a else 0) | (64 if b > a else 128 if b == a else 0)


def army(case, rows, image):
    win = case == "army_win"
    result, target = (128, 0xEFBFE8) if win else (8, 0xEFBFF1)
    require(requests(rows) == [0x800, 0x85B, 0xB40], "Army route")
    path(rows, "event", 0xC0B92C, 0xC30000, 0xC3431B, 0xC3436A, 0xC34398,
         0xC35EBB, 1, 0xC35F9C, 0xC3441F, 0xC34448, 0xC3006F)
    start = one(rows, "event", 0xC3436A)
    require(start[8:10] == (0, 128) and start[13:15] == (0x1414, 0x2828)
            and start[15] & 255 == start[16] & 255 == 2, "Army initialization")
    before, adjusted = one(rows, "event", 0xC35EBB), one(rows, "event", 1)
    expected = list(before)
    expected[2] = 1
    slot = 14 if win else 13
    expected[slot] = (before[slot] & 0xFF00) | before[22 if win else 21]
    require(adjusted == tuple(expected) and before[slot] != adjusted[slot] and before[23] == 0
            and before[12] == 0xEFBF7B, "Army precondition")
    mask = strength(adjusted[13] & 255, adjusted[14] & 255, *adjusted[21:23])
    branch = one(rows, "event", 0xC35F9C)
    require(branch[23] == mask and branch[8] == 0 and branch[12] == target, "Army branch")
    ops = {}
    for _, _, at, x, arg in events(rows, "op"):
        p = at-0xC00000
        require(at not in ops and 0xEF0000 <= at < 0xEFFFFF and x < 192 and
                (x, arg) == (2*image[p], image[p+1]), "Army bytecode or operand")
        ops[at] = x//2
    require(ops[0xEFBD73] == 0x22 and [ops[0xEFBF7B+i] for i in range(7)] == list(range(43, 50))
            and ops[target] == 0x38 and image[target-0xC00000+1] == result, "Army dispatch")
    for pc in (0xC3441F, 0xC34448, 0xC3006F):
        row = one(rows, "event", pc)
        require(row[8] == result and row[23] == mask, "Army handoff")
    final = events(rows, "event")[-1]
    if win:
        require(any(r[6] == 0x24E for r in events(rows, "event")) and
                final[3:7] == (0xB40, 0xFC08EF, 0, 0x262) and final[8] == 128, "Post-win field")
    else:
        require(final[3:9] == (0, 0, 0, 0, 0, 0x16), "Loss restart")
    return dict(result=result, mask=mask, branch=target, map=final[6], history=final[20])


def gauge(position, step):
    require(0 <= position <= 65535 and 0 <= step <= 65535, "Trade gauge input")
    total = position + (step if step < 32768 else step-65536)
    return min(65535, max(0, total)), (255 if total < 0 else int(total > 65535))


def ranking(r):
    n, position, value, packed, count = r[3:]
    require(1 <= n <= 256 and n & 255 == count and 1 <= position <= n, "Ranking extent")
    records = packed.to_bytes(n*8, "big")
    ids = records[::8]
    values = [int.from_bytes(records[i+2:i+8], "little") for i in range(0, n*8, 8)]
    require(ids.count(0) == 1 and ids[position-1] == 0 and values == sorted(values, reverse=True)
            and values[position-1] == int.from_bytes(value.to_bytes(6, "big"), "little"),
            "Company rank or valuation")
    return dict(rank=position, competitors=n, value=values[position-1])


def trade(case, rows, image):
    path(rows, "trade", 0xC0BC29, 0xC40000, 0xC4BF50, 0xC4C04E, 0xC4C42F, 0xC4C466, 0xC0BC53)
    require(requests(rows) == [0xACB, 0xAE2, 0xAE1], "Business route")
    board = [ranking(r) for r in events(rows, "rank")]
    require(board[0] == dict(rank=40, competitors=94, value=1954000)
            and len(board) == (1 if case == "cancel" else 3), "Trade ranking passes")
    start = events(rows, "trade", 0xC4C04E)[0]
    last = one(rows, "trade", 0xC4C466)
    old, new = [r[18].to_bytes(96, "big") for r in (start, last)]
    cash = lambda b: int.from_bytes(b[66:72], "little")
    require(start[14:18] == (21, 40, 1, 1) and cash(old) == 100000 and old[32] == 64
            and not old[11] & 2, "Trade initialization")
    win = case == "buy"
    result = 0
    if case == "cancel":
        require(not events(rows, "gauge") and not events(rows, "trade", 0xC468A0)
                and new == old and start[14:18] == last[14:18], "Canceled trade changed state")
    else:
        before, staged, limit, clamped = events(rows, "gauge")
        require(before[2] == 0xC471D6 and before[5] == 0 and staged[2:] ==
                ((1, 2, 65534, 0) if win else (1, 65534, 1, 0)), "Gauge precondition")
        pos, result = gauge(staged[4], staged[3])
        require(limit[2:] == (0xC471EF if win else 0xC471E0, *staged[3:], 0 if win else 65535)
                and clamped[2:] == (0xC471F8, 0, staged[4], result, pos), "Gauge crossing")
        path(rows, "trade", 0xC468A0, 0xC474A0, 0xC4758D if win else 0xC47533,
             0xC4761F, 0xC4C5BE, 0xC42293, 0xC4C04E, 0xC4C42F)
        require(one(rows, "trade", 0xC474A0)[7:11] == (result, 0, 89, 21), "Trade target")
        interim = one(rows, "trade", 0xC4761F)[18].to_bytes(96, "big")
        require(cash(interim) == 79600 and interim[32] == (65 if win else 63), "Settlement")
        if win:
            path(rows, "trade", 0xC4762B, 0xC47745, 0xC4761F)
        else:
            require(not events(rows, "trade", 0xC4762B), "Unexpected acquisition")
        require(last[14:18] == (21+128*win, board[-1]["rank"], 1, 2) and new[32] == interim[32]
                and cash(new) == (510812 if win else 391408), "Trade period")
    holdings = bytearray(old[:32])
    if win:
        holdings[89//8] |= 1 << (89 % 8)
    require(new[:32] == holdings and last[7:9] == (result, result), "Trade holdings or result")
    end = events(rows, "trade")[-1]
    require(end[3:7] == (0xAE1, 0xFCAD4D, 0, 0x10A) and end[17:] == (last[17], last[18], 0x25F),
            "Trade field restore")
    return dict(result=result, period=last[17], cash=cash(new), rating=new[32],
                holdings=sha(new[:32]), owner=last[14], map=end[19])


def commander(case, rows, image):
    path(rows, "orders", 0xC20BCF, 1, 0xC21E08, 0xC2271D, 0xC2289A, 0xC2326C,
         0xC21E3B, 0xC2004F, 0xC0B013)
    before, after = one(rows, "orders", 0xC20BCF), one(rows, "orders", 1)
    require(before[3] == 1 and after[3] == 0 and before[4:] == after[4:], "Commander fixture")
    end = one(rows, "orders", 0xC21E3B)
    require(end[3:6] == (0, 1, 1) and end[12] == 0 and end[15:] == (0x14ED, 0)
            and end[14].to_bytes(15, "big")[7:9] == bytes([3, 10]), "Commander action")
    if case == "items":
        path(rows, "orders", 0xC22B64, 0xC21E3B)
        require(0xC22B89 in samples(rows), "Missing empty list rejection")
    elif case == "back":
        path(rows, "orders", 0xC22C6F, 0xC22CD9, 0xC2289A, 0xC21E3B)
    escape = case == "escape"
    if escape:
        path(rows, "orders", 0xC22BB3, 0xC22BDA, 0xC21E3B)
        require(not events(rows, "orders", 0xC260CA) and end[6] == 3, "Commander escape")
    else:
        turn = one(rows, "orders", 0xC260CA)
        require(turn[10].to_bytes(15, "big")[5:9] == bytes([128, 255, 0, 1]), "Party command")
    result = one(rows, "orders", 0xC2004F)
    field = one(rows, "field", 0xC0B013)
    require(result[5:10] == (8, 3 if escape else 512, 0, 74 if escape else 0, 75)
            and field[3:] == (0, 0x250, 0x9500, 0), "Commander return")
    return dict(outcome=result[6], command=end[14], map=field[4], enemy_hp=result[8])


def draw_teams(image, rolls):
    """Reproduce the two rejection loops. Check the candidate and cursor at each roll."""
    draws = iter(rolls)

    def take(pc, team, x=None):
        r = next(draws, None)
        require(r and r[2] == pc and r[5] == team and (x is None or x == r[4]), "Tournament RNG consumer")
        return r[3]

    groups = [2] + [0]*14 + [1]
    for kind, remaining, first, stop, mask, pc in ((2, 3, 10, 15, 3, 0xC5C2BF),
                                                  (1, 7, 0, 13, 7, 0xC5C2E2)):
        i = first
        while remaining:
            if not groups[i] and not take(pc, i) & mask:
                groups[i] = kind
                remaining -= 1
            i = i+1 if i+1 < stop else first
    roster = [None]*12
    for kind, slots, pc in ((1, image[0x5C256:0x5C25E], 0xC5C337),
                            (2, image[0x5C25E:0x5C262], 0xC5C383)):
        for team, group in enumerate(groups):
            if group != kind:
                continue
            require(any(roster[p] is None for p in slots), "Tournament draw overflow")
            i = 0
            while roster[slots[i]] is not None or take(pc, team, i) & 3:
                i = (i+1) % len(slots)
            roster[slots[i]] = team
    require(next(draws, None) is None and len(set(roster)) == 12 and 15 in roster, "Tournament roster")
    return roster


def resolve_pair(ids, slots, player_won, roll):
    if 15 in ids:
        require(roll is None, "Player pair must use battle result")
        return slots[ids.index(15) ^ int(player_won)]
    if (ids[0] < 10) != (ids[1] < 10):
        require(roll is None, "Unequal classes must use priority")
        return slots[int(ids[0] >= 10)]
    require(roll is not None and 0 <= roll <= 255, "Missing tournament tie-break")
    return slots[(roll >> 2) & 1]


def verify_eliminations(rows, roster, image, simulate):
    bracket = tables.tournament_pairs(image[0x5C51B:0x5C55E])
    history = bytearray(8)
    alive = set(range(12))
    it = iter(r for r in rows if r[1] in ("match", "pairs") or r[1:3] == ("roll", 0xC5C656))

    def mask():
        return sum(128 >> (i % 8) << (8*(i//8)) for i in alive)

    for n, pairs in enumerate(bracket[:4 if simulate else 1]):
        prior = mask()
        history[2*n:2*n+2] = prior.to_bytes(2, "little")
        for sides in pairs:
            start = next(it, None)
            require(start and start[1:] == ("pairs", 0xC5C601, n+1, prior, 0 if simulate else 2,
                                            int.from_bytes(history, "big")), "Round history")
            slots = []
            for group in sides:
                candidates = alive.intersection(group)
                require(len(candidates) == 1, "Tournament side has no unique survivor")
                slots.append(candidates.pop())
            ids = [roster[i] for i in slots]
            end, roll = next(it, None), None
            if end and end[1] == "roll":
                roll = end[3]
                end = next(it, None)
            alive.remove(resolve_pair(ids, slots, not simulate, roll))
            history[2*n:2*n+2] = mask().to_bytes(2, "little")
            require(end and end[1:] == ("match", 0xC5C665, n+1, *ids, *slots,
                                        int.from_bytes(history, "big")), "Tournament elimination")
    require(next(it, None) is None and (roster.index(15) in alive) != simulate,
            "Unexpected tournament pair or player result")
    return mask()


def tournament(case, rows, image):
    rolls = events(rows, "roll")
    roster = draw_teams(image, [r for r in rolls if r[2] != 0xC5C656])
    boards = events(rows, "draw", 0xC5CA21)
    require(requests(rows)[:3] == [0x800, 0x5CC, 0xB3A] and boards[0][9:11] == (0xF0FF, 0),
            "Tournament draw entry")
    for b in boards:
        require(list(b[8].to_bytes(12, "big")) == roster, "Draw/roster disagreement")
    teams = events(rows, "team")
    expected = [(i, t, i % 4*512, 0x600, 0x7E) for i, t in enumerate(roster)]
    require([r[3:] for r in teams] == expected*len(boards), "Team render lanes")
    path(rows, "draw", 0xC5CA21, 0xC5C150, 0xC5C197, 0xC5C1B7, 0xC20000)
    first = events(rows, "draw", 0xC5C1B7)[0]
    if case in ("win", "final"):
        require(first[7:11] == (int(case == "win"), boards[0][8], 0x4000 if case == "win" else 0xF0FF, 4)
                and one(rows, "draw", 1)[7:11] == first[7:11], "Staged round four")
        require(0xC5C245 in samples(rows) and not events(rows, "match"), "Final display exit")
        return dict(display=case, round=4, teams=len(teams))
    require(first[7] == 0 and first[9:11] == (0xF0FF, 0) and
            events(rows, "draw", 0xC20000)[0][20] == 4, "Tournament formation entry")
    fights = events(rows, "draw", 0xC2004F)
    if case == "draw":
        require(not events(rows, "sides") and len(fights) == 1, "Unassisted fight")
    else:
        starts, changes = events(rows, "sides"), events(rows, "empty")
        require(len(starts) == len(changes) == 5, "First team size")
        for before, after in zip(starts, changes):
            unit = bytearray(before[3].to_bytes(24, "big"))
            require(any(unit[20:22]), "Empty opponent")
            unit[20:22] = bytes(2)
            require(after[3] == int.from_bytes(unit, "big"), "Only enemy HP may change")
        require(fights[0][7] == 2 and fights[0][15] == 512, "Tournament victory")
        simulate = case == "simulate"
        if simulate:
            require(one(rows, "draw", 0xC5C0D2)[7] == 2 and one(rows, "draw", 2)[7] == 0,
                    "Simulated elimination precondition")
        live = verify_eliminations(rows, roster, image, simulate)
        require(len(boards) == 2 and boards[1][9:11] == (live, 4 if simulate else 1),
                "Updated bracket")
        if simulate:
            return dict(display=case, round=4, teams=len(teams), survivors=1, matches=11)
        require(len(fights) == 2, "Second tournament fight")
    final = events(rows, "draw")[-1]
    require(fights[-1][7] == 32 and fights[-1][15] == 2 and final[3:8] == (0xB44, 0xFB9A3C, 0, 0xC1, 32),
            "Tournament loss or field exit")
    return dict(display=case, teams=len(teams), victories=len(fights)-1, map=final[6], result=final[7])


def instruction(case, rows, image):
    begin = one(rows, "lesson", 1)
    end = one(rows, "lesson", 0)
    require(begin[5:7] == (1, 0x24B) and end[5] == 0, "Special event lifetime")
    if case in ("zweig", "forest"):
        field, event, attack, leave, map_id, location = {
            "zweig": (0x5B4, 0xFB8F38, 0xFB8F4B, 0xFB8F53, 0xDA, 0xC1),
            "forest": (0x5B5, 0xFB8F55, 0xFB8F68, 0xFB8F6E, 0x28, 0x1EE),
        }[case]
        encounter = 0x7A+(case == "forest")
        require(begin[3:5] == (field, event) and begin[10] == 19 and
                requests(rows) == [0x5B6, 0xB42, 0xB43, 0xB44], "Tank entrance")
        path(rows, "lesson", 1, 0xC01BC6, 0xC20000, 0xC2004F, 0xC01BC6, 0)
        for r, pc, op in zip(events(rows, "lesson", 0xC01BC6), (attack, leave),
                             ((25, encounter), (17, map_id))):
            require(r[4] == pc and image[pc-0xC00000:pc-0xC00000+2] == bytes(op), "Tank command")
        require(one(rows, "lesson", 0xC20000)[12] == encounter and
                one(rows, "lesson", 0xC2004F)[11:13] == (48, encounter)
                and end[6] == location and end[10:13] == (19, 48, encounter), "Tank departure")
        return dict(encounter=encounter, outcome=48, map=location, operand=map_id)

    choice = {"galaxy": 0, "flare": 1, "wall": 2, "tempest": 3}.get(case)
    scrolls = {"none": 0, "missing": 2}.get(case, 15)
    require(begin[3:5] == (0x984, 0xFC73C3) and begin[7:10] == (scrolls, 192, 0), "Fusion setup")
    commands = events(rows, "lesson", 0xC01BC6)
    require(commands[0][4] == 0xFC744E and commands[0][13:15] == (3, 6), "Lesson topic")
    ids = [0x985, 0x98C]
    if case != "none":
        ids.extend([0x98D, 0x990+(choice or 0)])
        require(commands[1][4] == 0xFC7789 and commands[1][13:15] == (choice or 0, 4),
                "Spell choice")
    if case == "missing":
        ids.append(0x98E)
    learned = 0
    if choice is None:
        require(not events(rows, "lesson", 0xC0CDDC), "Unexpected diagram")
    else:
        learned = 32 >> choice
        path(rows, "lesson", 0xC0CDDC, 0xC01AD7, 0xC01B19, 0xC0CDC5)
        require(all(r[8] == 192+learned for r in commands[2:]), "Learned flag at diagram")
    require(requests(rows) == ids and end[3] == ids[-1] and
            end[6:10] == (0x24B, scrolls, 192+learned, 0), "Lesson outcome")
    return dict(scrolls=scrolls, learned=learned, script=ids[-1])


RUNS = (
    ("court", "tax average heavy poor quit", 10500, government, routes.room_state),
    ("orders", "start standby guide prep", 9300, training, routes.room_state),
    ("strategy", "army_win army_loss", 4400, army, None),
    ("commerce", "buy fail cancel", 11173, trade, routes.room_state),
    ("commander", "command back items escape", 12700, commander, routes.forest_state),
    ("lessons", "none missing galaxy flare wall tempest zweig forest", 2200, instruction, None),
    ("bracket", "draw advance simulate final win", 3000, tournament, None),
)
LENGTHS = {"zweig": 2400, "forest": 2400, "draw": 5400, "advance": 9900, "simulate": 7000, "cancel": 8773}


def check(root, output, image, spans):
    folder = output/"special"
    folder.mkdir(exist_ok=True)
    report = folder/"report.json"
    report.unlink(missing_ok=True)
    coverage = Coverage(output, spans, image)
    results = {}
    rebuilt = (output/"rs3.sfc").read_bytes()
    for probe, names, default, inspect, checkpoint in RUNS:
        for side, rom in (("original", image), ("rebuilt", rebuilt)):
            seed = checkpoint(root, output, rom, side) if checkpoint else None
            for case in names.split():
                length = LENGTHS.get(case, default)
                trace = routes.replay(root, output, rom, side, probe, case, seed=seed, fixture=True)
                rows, pictures = routes.read(trace, case, length, hires=probe == "bracket")
                result = inspect(case, rows, rom)
                if probe == "bracket":
                    result["screen"] = sha(pictures["bracket"])
                key = probe+"/"+case
                entry = results.setdefault(key, dict(frames=length, fixture=True, outcome=result))
                require(entry["outcome"] == result, f"Special route outcome changed for {key}")
                obs = samples(rows)
                entry[side] = dict(coverage=coverage.record(key+"/"+side, rows),
                                   requests=requests(rows), rolls=len(events(rows, "roll")),
                                   ops=len(events(rows, "op")), trace=sha(trace.encode()))
                if probe == "commerce":
                    entry[side]["rankings"] = [ranking(r) for r in events(rows, "rank")]
                if probe == "bracket":
                    entry[side]["masks"] = [r[9] for r in events(rows, "draw", 0xC5CA21)]
                if side == "original":
                    entry["_starts"] = set(obs)
                else:
                    original = entry.pop("_starts")
                    entry["original_only"] = sorted(original-obs.keys())
                    entry["rebuilt_only"] = sorted(obs.keys()-original)
    displays = [results["bracket/"+c]["outcome"]["screen"] for c in ("draw", "win", "final")]
    require(len(set(displays)) == 3, "Indistinguishable tournament panels")
    totals = coverage.save(folder)
    report.write_text(json.dumps(dict(routes=results, totals=totals), indent=2, sort_keys=True)+"\n")
    print(f"PASS {len(results)} paired special modes", totals)
