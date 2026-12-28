"""Compare projections. Index agreement is a diagnostic, never a match rule."""
from collections import Counter, defaultdict
import re
import sqlite3

from tools.resources import actions, encounters, enemies, gear, maps, party, skills
from tools.events import event_rebuild
from . import PRIVATE, checked, require, write
from . import floors, managed


def stock(image):
    groups = defaultdict(dict)
    for reader in (maps.extract, party.views, party.extract, enemies.extract, encounters.extract,
                   gear.views, gear.extract, skills.extract, actions.extract):
        for unit in reader(image):
            groups[unit.family][unit.slot] = unit.fields
    return groups


def label(keys):
    return ("unmatched", "unique", "ambiguous")[min(len(keys), 2)]


def count(values):
    return dict(sorted(Counter(values).items()))


def names(db):
    """Re-match across *all* rows, independent of the old slot alignment."""
    pool = defaultdict(lambda: defaultdict(list))
    strings = defaultdict(dict)
    for cat, i, jp, en in db.execute("SELECT * FROM strings ORDER BY category,id"):
        pool[cat][jp].append(i)
        strings[cat][i-1] = (jp, en)
    rows = defaultdict(dict)
    for cat, slot, jp, state in db.execute("SELECT category,slot,decoded,status FROM slots"):
        candidates = pool[cat].get(jp, []) if jp else []
        rows[cat][slot] = dict(status=label(candidates), ids=candidates,
                              aligned=slot+1 in candidates, prior=state)
    return rows, strings


def signature(room, remaster):
    actors, events, chests, exits = [], [], [], []
    if remaster:
        for a in room["actors"]:
            actors.append((a.get("x", 0), a.get("y", 0), a.get("picture", 0)))
        events = [tuple(e) for e in room["events"]]
        exits = [(x, y) for _, _, x, y in room["exits"]]
        chests = [(c["x"], c["y"], c["flag"]) for c in room["chests"]]
    else:
        m = room["map"]
        template = {}
        for row in m.get("actors", []):
            a = dict(template, **row)
            if a["mask"] & 1:
                template = a
            actors.append((a.get("x", 0), a.get("y", 0), a.get("kind", 0)))
        events = [(e["command"], e["argument"]) for e in m["actions"]]
        exits = [(e["x"], e["y"]) for e in room["exits"]]
        chests = [(c["x"], c["y"], c["tag"]) for c in m.get("chests", [])]
    return tuple(map(tuple, (actors, events, exits, chests)))


def correspond(s, rooms):
    by_sig = defaultdict(list)
    aliases = {}
    for k, room in s["Maps"].items():
        by_sig[signature(room, False)].append(k)
        aliases.update({i: k for i in room["ids"]})
    found = {}
    for name, room in rooms.items():
        if "actors" not in room:
            found[name] = dict(status="unparsed")
            continue
        sig = signature(room, True)
        candidates = by_sig.get(sig, []) if any(sig) else []
        found[name] = dict(status=label(candidates), candidates=candidates,
                           features=list(map(len, sig)), id=room["id"])
    unique = {r["id"]: r["candidates"][0] for r in found.values() if r["status"] == "unique"}
    for name, row in found.items():
        if row["status"] != "unique":
            continue
        old = s["Maps"][row["candidates"][0]]
        row["same_slot"] = row["id"] in old["ids"]
        row["targets"] = [
            "unknown" if (e[0] & 1023) not in unique else
            "consistent" if unique[e[0] & 1023] == aliases[a["destination"]] else "different"
            for a, e in zip(old["exits"], rooms[name]["exits"])]
    return found


def treasure(s, rooms):
    # Keep duplicate flag assignments and distinguish scripted awards from items.
    a = [(r["index"], r["tag"], r.get("content"), r["x"], r["y"])
         for v in s["Maps"].values() for r in v["map"].get("chests", [])]
    b = [(r["index"], r["flag"], None if r["flag"] & 12 == 8 else r["value"], r["x"], r["y"])
         for v in rooms.values() for r in v.get("chests", [])]
    return a, b


def deltas(before, after):
    require(before.keys() == after.keys(), "Field mismatch")
    return {k: [v, after[k]] for k, v in before.items() if v != after[k]}


def grants(events):
    """Adjacent literal -> bag grant only. Skip unknown scratch provenance."""
    for row in events:
        ops = row.get("ops", [])
        for (code, args, _), (cmd, dest, _) in zip(ops, ops[1:]):
            if code in (0x40, 0x41) and cmd == 0x42 and args[0] == dest[0]:
                yield args[1] & 255, row["id"]


def items(s, t, db, links, boxes, policy, events):
    slots = defaultdict(lambda: defaultdict(list))
    for item, event in grants(events):
        slots[item]["sfc_grant"].append(event)
    for k, a in s["ShopStock"].items():
        for x in a["offers"]:
            if x["item"] != 255:
                slots[x["item"]]["shop"].append(k)
    for k, a in s["MemberTemplates"].items():
        for group in ["weapons", "armor"]:
            for x in a[group]:
                if x["id"] != 255:
                    slots[x["id"]]["initial"].append(k)
    for k, r in s["Rewards"].items():
        for key in ["first", "second", "third", "fourth"]:
            if r[key] < 253:
                slots[r[key]]["direct_drop"].append(k)
    for k, a in s["Enemies"].items():
        r = s["Rewards"][a["drop"]]
        for j, side in [(253, "weapon_a"), (254, "weapon_b")]:
            if j in [r[q] for q in ("first", "second", "third", "fourth")] and a[side] != 255:
                slots[a[side]]["gear_drop"].append(k)
    for k, a in s["Recipes"].items():
        if a["product"] != 255:
            slots[a["product"]]["recipe"].append(k)
    for flag, tag, value, _, _ in boxes:
        if tag & 12 == 0:
            slots[value]["chest"].append(flag)
    for line, cmd in db.execute("SELECT line,command FROM events WHERE command LIKE 'set2Byte %'"):
        m = re.fullmatch(r"set2Byte\s+\$00#([a-f0-9]{2})01", cmd.split(";")[0].strip(), re.I)
        if m and db.execute("SELECT 1 FROM events WHERE line=? AND command LIKE 'getItem %'",
                            (line+1,)).fetchone():
            slots[int(m[1], 16)]["script_pair_remaster"].append(line)
    projection = {}
    for family, name, fields, cols in [
        ("Weapons", "weapon", "power technique_a technique_b", [3, 4, 5]),
        ("Guards", "shield", "parameter rate", [3, 5]),
        ("Armor", "armor", "physical magic locked weight", [3, 4, 2, 40])]:
        for row in t["item_"+name+"_data"]:
            i = row[0]
            if i not in s[family]:
                projection[i] = {"added_class_row": name}
                continue
            data = s[family][i]
            keys = fields.split()
            source = {k: data[k]["base"] if k in ("physical", "magic") else data[k] for k in keys}
            target = {k: (row[j]-1) % 256 if k.startswith("technique") else row[j]
                      for k, j in zip(keys, cols)}
            projection[i] = deltas(source, target)
    shops = db.execute("SELECT content FROM assets WHERE name='breath_shop_item'").fetchone()[0]
    offers = [[int(i)-1 for i in row.split(",")[2:22:2] if i and int(i)]
              for row in shops.splitlines()[1:]]
    stocks = [[o["item"] for o in r["offers"] if o["item"] != 255] for r in s["ShopStock"].values()]
    shop_links = {i: [j for j, a in enumerate(offers, 1) if row and row == a]
                  for i, row in enumerate(stocks)}
    rows = {i: dict(sources=slots[i], name=links["items"][i], delta=projection.get(i),
                    prices=[s["ShopPrices"][i]["price"], t["item_basic_data"][i][1]],
                    filtered=i in policy["items"]) for i in range(256)}
    return rows, shop_links, sum(a == b for a, b in zip(stocks, offers))


def combat(s, t, links):
    tables = defaultdict(dict)
    leads = defaultdict(list)
    for group, data in s["LeadGroups"].items():
        for rank, slot in enumerate(data["ranks"], 1):
            leads[slot["enemy"]].append((group, rank))
    for i, row in enumerate(t["formation_base_data"]):
        through = [r["through"] for r in s["FormationEffects"][i]["targets"]]
        rates = [b-a for a,b in zip([-1]+through, through)]
        tentative = row[2:15:3]
        # Compare weights on a common scale. Some rows use negative sentinels.
        tables["formation"][i] = dict(stock=rates, candidate=tentative,
            close=all(abs(a*1000-b*256) <= 512 for a,b in zip(rates,tentative)))
    for i, r in s["Rewards"].items():
        values = [r[k] for k in ("first", "second", "third", "fourth")]
        # FindBattleDrop and BattleScene.got_items (4007) use equipment
        # indirection in the last two selectors before FF.
        sentinels = {253: -1, 254: -2, 255: 0}
        normalized = [sentinels.get(x, x+1) for x in values] + [r["prize"]]
        tables["drop_rules"][i] = normalized == t["monster_drop_item_data"][i]
    ai = defaultdict(list)
    for k, row in enumerate(t["monster_act_ai_data"]):
        ai[row[0]].append((k, row[1:]))
    for i, r in s["ActionPages"].items():
        seq = [v["action"] for v in r["slots"]]
        tables["ai"][i] = dict(candidates=[k for k, v in ai[i] if v == seq],
                               keys=[k for k, v in ai[i]])
    core = ("hp strength dexterity speed endurance intelligence will charm weapon_level "
            "spell_level growth_level spark_level").split()
    for i, row in enumerate(t["monster_base_data"]):
        fields = core + "primary secondary weapon_a weapon_b guard armor_a armor_b drop".split()
        v = row[7:19] + row[20:22] + [row[j] % 256 for j in (25, 27, 29, 30, 31)] + row[32:33]
        # BattleUnit.setup_enemy (5087) subtracts one from a present shield.
        if row[29] != -1:
            v[16] -= 1
        a = s["Enemies"][i]
        delta = deltas({k: a[k] for k in fields}, dict(zip(fields, v)))
        profile = [j for j, other in s["Enemies"].items()
                   if all(other[k] == x for k, x in zip(core, v))]
        tables["enemies"][i] = dict(profile=profile, name=links["enemies"][i], delta=delta,
                                    ranked_leads=leads[i], hp=a["hp"], spark=a["spark_level"])
    for family, key, skip in [("PlayerAttacks", "skill_player", 1), ("EnemyAttacks", "skill_enemy", 0)]:
        for i, row in enumerate(t[key]):
            a = s[family][i]
            r = row[skip:]
            v = r[:4] + [max(0, r[35], r[36])]
            fields = ["accuracy", "power", "attempts", "scale", "cost"]
            tables[key][i] = deltas({k: a[k] for k in fields}, dict(zip(fields, v)))
    for i, a in s["Encounters"].items():
        row = t["sp_battle_data"][i]
        old = [x["enemy"]["id"] for x in a["roster"]] if "roster" in a else (
            [a["enemy"]["id"]] if "enemy" in a else [])
        fixed = t["orders"].get(row[0])
        new = list(fixed["enemies"].values()) if fixed else [v for v in row[23:29] if v >= 0]
        tables["encounters"][i] = dict(script=row[0], old=old, new=new, override=bool(fixed),
                                       same=old == new if old and new else None)
    return tables


def people(s, t):
    rows = {}
    for i, a in enumerate(t["PlayerWorkDefault"]):
        base = [a[15], a[16]] + [x % 256 for x in a[57:73:2]]
        candidates = []
        for j, b in s["MemberTemplates"].items():
            old = [b["hp"], b["lp"]] + [v["id"] for k in ["weapons", "armor"] for v in b[k]]
            if old == base:
                candidates.append(j)
        b = s["GrowthAffinities"][i]
        scores = [b["hp"], b["wp"], b["jp"], b["threshold"]]
        scores += [x["value"] for k in ["weapon", "school"] for x in b[k]]
        rows[i] = dict(base=candidates, growth=scores == t["player_grow_correction_data"][i])
    return rows


def narrative(db):
    links = defaultdict(set)
    for line, eid in db.execute("SELECT line,event_id FROM event_matches"):
        links[line].add(eid)
    messages = {}
    for line, end, name, state, jp, en in db.execute(
            "SELECT line,last_line,label,status,ja,en FROM messages"):
        messages[line] = dict(end=end, label=name, status=state, candidates=sorted(links[line]),
                              jp=len(jp or ""), en=len(en or ""))
    edges = []
    for line, name, cmd in db.execute("SELECT line,label,command FROM events ORDER BY line"):
        cmd = (cmd or "").split(";")[0].strip()
        if re.match(r"(?:mapJump|eventBattle|checkFlag|setFlag|setBit|addFlag|getItem|sendWareHouse|"
                    r"checkBit|setRecordFlag|addMember|delMember|checkMember|join|party|checkParty)", cmd, re.I):
            edges.append((line, name, cmd))
    return messages, edges


def report(s, t, policy, db, rooms, records, events):
    links, strings = names(db)
    features = correspond(s, rooms)
    boxes, other = treasure(s, rooms)
    gear_rows, shops, aligned = items(s, t, db, links, boxes, policy, events)
    fighters = people(s, t)
    combat_rows = combat(s, t, links)
    messages, edges = narrative(db)
    maze = {k: r for k, r in rooms.items() if k.startswith("d40")}
    known = {a["event"] for r in maze.values() for a in r["actors"] if a["event"] >= 6400}
    fixed = {i for i, x in t["orders"].items() if x["method"] == 3870}
    require(known == fixed and len(maze) == 27, "Maze actors and orders disagree")
    calls = {}
    for line, _, cmd in edges:
        if 19469 <= line <= 23394 and cmd.startswith("eventBattle "):
            battle = int(cmd.split()[1])
            require(1 <= battle <= len(t["sp_battle_data"]), "Invalid battle")
            key = t["sp_battle_data"][battle-1][0]
            require(key not in calls and key not in known, "Ambiguous boss order")
            calls[key] = line
    require(len(calls) == 6 and calls.keys() | known == t["orders"].keys(), "Unaccounted boss order")
    creatures = {i for x in t["orders"].values() for i in x["enemies"].values()}
    for key, entry in t["orders"].items():
        entry["line"] = calls.get(key)
        entry["floors"] = [k for k, v in maze.items() if any(a["event"] == key for a in v["actors"])]
        entry["labels"] = [strings["enemies"].get(v) for v in entry["enemies"].values()]
    for name, data in (("rooms", rooms), ("records", records), ("map-links", features),
                       ("names", links), ("gear", gear_rows), ("shops", shops), ("people", fighters),
                       ("combat", combat_rows), ("messages", messages), ("commands", edges),
                       ("inheritance", policy), ("maze", t["orders"])):
        write(name, data)
    report = dict(
        names={k: count(x["status"] for x in rows.values()) for k, rows in links.items()},
        tables={k: len(v) for k, v in t.items()},
        maps=dict(registry=len(rooms), parsed=sum("actors" in v for v in records.values()),
                  records=len(records), links=count(x["status"] for x in features.values()),
                  edges=count(z for x in features.values() for z in x.get("targets", [])),
                  chest=[len(boxes), len(other), sum((Counter(boxes) & Counter(other)).values())]),
        people=count(label(v["base"]) for v in fighters.values()),
        growth=sum(v["growth"] for v in fighters.values()),
        gear=count(k for v in gear_rows.values() for k in v["delta"] or {}),
        shops=dict(aligned=aligned, full=count(label(v) for v in shops.values())),
        drops=sum(combat_rows["drop_rules"].values()),
        weights=sum(v["close"] for v in combat_rows["formation"].values()),
        grant_pairs=sum(len(v["sources"].get("sfc_grant", ())) for v in gear_rows.values()),
        no_stock_source=sum(not (v["sources"].keys()-{"script_pair_remaster"}) for v in gear_rows.values()),
        missing_source=sum(not v["sources"] for v in gear_rows.values()),
        ai=sum(bool(v["candidates"]) for v in combat_rows["ai"].values()),
        enemies=count(label(v["profile"]) for v in combat_rows["enemies"].values()),
        enemy_delta=count(k for v in combat_rows["enemies"].values() for k in v["delta"]),
        encounters=count(str(v["same"]) for v in combat_rows["encounters"].values()),
        attacks={k: sum(not v for v in combat_rows[k].values()) for k in ("skill_player", "skill_enemy")},
        messages=count(v["status"] for v in messages.values()), command_sites=len(edges),
        maze=dict(fixed=len(fixed), enemies=len(creatures), bosses=len(calls),
                  backgrounds=sum(v["bg"] for v in maze.values()),
                  attributes=sum(v["atr"] for v in maze.values()),
                  actors=sum(len(v["actors"]) for v in maze.values()),
                  exits=sum(len(v["exits"]) for v in maze.values()),
                  cells=sum(v["size"][0]*v["size"][1] for v in maze.values()),
                  messages=count(v["status"] for n, v in messages.items() if 19469 <= n <= 27374)))
    write("comparison", report)
    return report


def main():
    image = checked("build/rs3.sfc").read_bytes()
    s = stock(image)
    events = event_rebuild.extract(image, extended=True)
    t, policy = managed.extract()
    rooms, records = floors.maps()
    path = checked(PRIVATE / "reference/work/rs3.sqlite")
    db = sqlite3.connect(path.resolve().as_uri()+"?mode=ro&immutable=1", uri=True)
    try:
        print(report(s, t, policy, db, rooms, records, events))
    finally:
        db.close()


if __name__ == "__main__":
    main()
