"""Compare field membership services and equipment transactions with independent models."""
import json
from collections import Counter
from dataclasses import fields

from . import growth, routes
from .cartridge import require
from .members import Party, hp
from .route_coverage import Coverage, samples

COUNTS = dict(party=6, boundaries=16, growth=5, allocation=5, reserve=3, packing=3, relay=12)
EQUIP = {"wear": 0x90, "takeoff": 255, "cancel": 0xA9, "limit": 0xA9}
ROOM = (7800, "room", 7, 0, 0x25F, 0x128, 0x70, 100)


def recruit(case, rows, rom):
    require(rows[0] == ROOM and rows[-1][1:3] == ("finish", COUNTS[case]), "Party fixture")
    results = []
    state, command = None, None
    for frame, kind, *args in rows:
        if kind not in ("before", "command", "service", "after"):
            continue
        index, *data = args
        require(index == 1+len(results), "Member command order")
        if kind == "before":
            require(state is None, "Overlapping commands")
            state = Party.sample(data)
            state_before = state.count
            services = []
        elif kind == "command":
            require(state and not command, "Missing starting party")
            command = data
            expected = state.apply(command, rom)
        elif kind == "service":
            require(command and data[1] == state_before, "Service count")
            services.append(data[0] & 255)
        else:
            require(command and services == expected, "Reserve service order")
            observed = Party.sample(data)
            for key in fields(Party):
                require(getattr(observed, key.name) == getattr(state, key.name),
                        f"{case} step {index} differs in {key.name}")
            active = state.slots[:state.count]
            results.append(dict(frame=frame, command=command, services=services,
                                ids=[s[0] for s in active], reserve=state.reserve_count,
                                last_hp=[hp(active[-1], i) for i in (20, 22)],
                                last_levels=list(active[-1][37:49]), progress=state.progress))
            state, command = None, None
    require(state is None and len(results) == COUNTS[case], "Missing membership results")
    if case == "growth":
        require([r["last_hp"] for r in results[::2]] == [[75, 75], [75, 135], [135, 180]],
                "Growth thresholds")
    if case == "packing":
        require(results[-1]["last_levels"][:11] == [36, 43, 21, 58, 33, 0, 0, 39, 0, 0, 17],
                "Six-bit level packing")
    if case == "reserve":
        require([r["ids"] for r in results] == [[7, 1], [7, 1], [7]], "Full reserve")
    if case == "relay":
        # The seven other protagonists already occupy the room save's reserve.
        require([r["reserve"] for r in results]==[6,5,4,5,6,7,6,5,4,4,5,4] and
                results[-1]["ids"]==[7,2,3,1,40] and
                all(results[i]["services"]==[3,4] for i in (0,1,2,6,7,8,11)),
                "Reserve compaction or alias restore")
    if case == "boundaries":
        require(results[9]["ids"] == results[10]["ids"] == results[11]["ids"] == [7, 1, 2, 3, 4, 5]
                and results[-1]["ids"] == [1, 3, 4], "Membership guards")
    return results


def summary(rom, armor, stat):
    """C5:6714. Accumulations are byte operations before the caps."""
    defense = [0, 0]
    weight = 0
    for item in armor:
        if item == 255:
            continue
        require(0x60 <= item < 0xE0, "Non-armor item")
        p = 0x3E0180+9*(item-0x60)
        row = rom[p:p+9]
        if row[7] & 32:
            stat = (stat+1+(row[7] & 1)) & 255
        weight = (weight+(row[8] & 63)) & 255
        for i in range(2):
            defense[i] = min(99, (defense[i]+row[2*i]) & 255)
    return bytes(defense+[(max(0, stat-weight//2)*2) & 255])


def gear(case, rows, rom):
    require(rows[0] == ROOM, "Gear room")
    details = [r for r in rows if r[1] == "detail"]
    frames = {r[0]: r for r in rows if r[1] == "gear"}
    before = frames[8460][5].to_bytes(128, "big")
    after = frames[9000][5].to_bytes(128, "big")
    bag = frames[8460][6].to_bytes(64, "big")
    final = frames[9000][6].to_bytes(64, "big")
    expected = EQUIP[case]
    require(before[75] == 0xA9 and after == before[:75]+bytes([expected])+before[76:],
            "Member outside gear edit")
    want = bytearray(bag)
    if case == "limit":
        require(all(n == 1 for n in bag[1::2]) and 0xA9 not in bag[::2], "Capacity fixture")
    else:
        require(bag == bytes([0x90, 1, 0xC0, 1])+bytes([255, 0])*30, "Initial bag")
    if expected != 0xA9:
        want[4:6] = bytes([0xA9, 1])
        if case == "wear":
            want[:2] = bytes([255, 0])
    require(final == want, "Equipment inventory")
    sites = Counter(r[2] for r in details)
    require(sites[0xC55B94] == int(case != "cancel") and
            sites[0xC55BC7] == sites[0xC55BD4] == int(expected != 0xA9), "Gear commit")
    base = summary(rom, before[75:79], before[32])
    end = summary(rom, after[75:79], after[32])
    require(frames[8460][4].to_bytes(10, "big")[2:5] == base and
            frames[9000][4].to_bytes(10, "big")[2:5] == end, "Derived totals")
    previews = []
    for i, row in enumerate(details):
        if row[2] != 0xC56873:
            continue
        calc, restore = details[i+1:i+3]
        require((calc[2], restore[2]) == (0xC56714, 0xC56977), "Preview extent")
        trial = row[9]
        temp = before[71:75]+bytes([trial])+before[76:79]
        require(calc[6].to_bytes(8, "big") == temp and row[6] == restore[6] ==
                int.from_bytes(before[71:79], "big") and row[8] == calc[8] == restore[8],
                "Preview write or rollback")
        proposed = summary(rom, temp[4:], before[32])
        require(restore[7].to_bytes(3, "big") == base[:2]+proposed[2:], "Preview lifetime")
        previews.append(trial)
    require(previews == {"limit": [255, 255], "wear": [144]}.get(case, [144, 255]), "Gear previews")
    return dict(previews=previews, equipped=expected, before=list(base), after=list(end))


def check(root, output, image, spans):
    folder = output/"characters"
    folder.mkdir(exist_ok=True)
    report = folder/"report.json"
    report.unlink(missing_ok=True)
    coverage = Coverage(output, spans, image)
    results = {}
    for side, rom in (("original", image), ("rebuilt", (output/"rs3.sfc").read_bytes())):
        seed = routes.room_state(root, output, rom, side)
        for case in [*COUNTS, *EQUIP]:
            party = case in COUNTS
            trace = routes.replay(root, output, rom, side, "recruit" if party else "gear", case,
                                  seed=seed, fixture=party or case == "limit")
            rows, _ = routes.read(trace, case, 7910 if party else 9000)
            result = (recruit if party else gear)(case, rows, rom)
            contexts = {pc: (s[0].opcode, s[0].state) for pc, s in samples(rows).items()}
            signature = contexts, [r for r in rows if r[1] != "cpu"]
            if side == "original":
                results[case] = dict(signature=signature, coverage=coverage.record(case, rows))
            else:
                require(signature == results[case].pop("signature"), f"Character replay differs in {case}")
            results[case][side] = result
        seed = routes.forest_state(root, output, rom, side)
        trace = routes.replay(root, output, rom, side, "growth", "award", seed=seed)
        rows, _ = routes.read(trace, "award", 12700)
        if side == "original":
            results["award"] = dict(signature=rows, coverage=coverage.record("award", rows))
        else:
            require(rows == results["award"].pop("signature"), "Growth replay differs")
        results["award"][side] = growth.check(rows, rom)
    totals = coverage.save(folder)
    report.write_text(json.dumps(dict(routes=results, totals=totals), sort_keys=True, indent=2)+"\n")
    print("PASS membership, reserve, growth and equipment", totals)
