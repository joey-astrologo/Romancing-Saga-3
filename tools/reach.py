"""Extended scenarios for sparsely sampled banks, indexed transfers and WRAM execution."""
import json

from . import combat, routes, special, story
from .cartridge import physical, require, sha
from .route_coverage import Coverage, samples
from .survey import capture


RUNS = (("strategy", "army_win", 4400), ("combat", "normal", 13320), ("ending", "pair", 47000),
        ("commerce", "buy", 11173), ("region", "link", 9300), ("region", "cancel", 9300),
        ("extra_menus", "arts", 9600), ("extra_menus", "options", 9600),
        ("extra_menus", "vault", 9600), ("extra_menus", "atlas", 8500),
        ("extra_menus", "auto_atlas", 8500))


def check_points(records, flags, ram):
    require(len(ram) % 11 == 0 and len(flags) == 32, "Region record size")
    for i in range(len(ram)//11):
        raw = records[i*12:i*12+12]
        point = ram[i*11:i*11+11]
        require(len(raw) == 12 and raw[0] != 255, "Truncated region points")
        active = int(bool(flags[raw[0]//8] & (128 >> (raw[0] % 8))))
        expected = bytes([raw[6], raw[7], (raw[4] & 15)*8, (raw[4] >> 4)*8,
                          active, raw[1], raw[2], raw[3]])
        # Disabled slots keep the previous OAM attributes in their last three bytes.
        if active:
            expected += bytes([raw[11], 32+2*((raw[5] >> 4) & 7), raw[5]])
        require(point.startswith(expected), "Region point differs from F9 definition")
    end = 12*(len(ram)//11)
    require(records[end:end+1] == b"\xff", "Region terminator")


def region(case, rows, image):
    special.path(rows, "region", 0xC0B013, 0xC0B9B5, 0xC30000, 0xC3337D,
                 0xC339E7, 0xC333CC, 0xC3006F, 0)
    points = special.events(rows, "points")
    pages = [(r[2], r[3]) for r in points]
    link = case == "link"
    require(pages == ([(0, 8), (1, 12), (0, 8)] if link else [(0, 8)]), "Region path")
    for _, _, page, count, packed, flags in points:
        directory = 0x390040+2*page
        start = 0x390000+int.from_bytes(image[directory:directory+2], "little")+1
        check_points(image[start:start+12*count+1], flags.to_bytes(32, "big"),
                     packed.to_bytes(11*count, "big"))
    cursor = [r for r in special.events(rows, "region", 0xC333CC) if r[0] in (8102, 8415)]
    require([r[11:14] for r in cursor] == ([(3, 54, 193), (3, 102, 0)] if link else
            [(255, 54, 202), (255, 102, 202)]), "Region cursor")
    if link:
        require(special.one(rows, "region", 0xC334F1)[11] == 3, "Expected point three")
    else:
        require(not special.events(rows, "region", 0xC334F1), "Unexpected point selection")
    edges = [r[6:9] for r in special.events(rows, "region", 0xC33CE6)]
    require(edges == ([(2, 8, 0), (0, 3, 1)] if link else []), "Region scroll directions")
    end = special.one(rows, "region", 0)
    require(end[3:6] == (64, 3, 0) and end[14:18] == (0, 0x25F, 0xB3A, 0),
            "Return to field after cancelling map")
    return dict(pages=pages, edges=edges, field=end[15], event=end[16])


def panel(case, rows):
    def at(pc):
        return special.one(rows, "panel", pc)

    def path(*pcs):
        special.path(rows, "panel", 1, *pcs, 0)

    keys = {r[0]: r for r in special.events(rows, "panel", 2)}
    require(at(1)[16:19] == (0x25F, 0, 0xFF00B1), "Room seed")
    if case in ("atlas", "auto_atlas"):
        auto = case == "auto_atlas"
        back = 0xC0B8D7 if auto else 0xC0B874
        path(0xC0B013, 0xC50000, 0xC5078D if auto else 0xC50C64, 0xC50C88, 0xC50CA2, back)
        require(at(0xC50000)[3:5] == (int(auto),)*2 and at(0xC50C88)[18] == 0xC51D85
                and at(0xC50CA2)[18] == at(back)[18] == 0xFF00B1, "Atlas service and NMI")
        result = at(back)[21:24]
        if auto:
            require(at(0xC5078D)[24:27] == (0, 0x56A0, 4) and at(back)[26] == 3
                    and result == (0, 22, 0) and at(0)[16] == 0x25F, "Timed atlas return")
            return dict(result=result, counter=at(back)[26])
        cursor = [keys[f][27:29] for f in (7980, 8070, 8160)]
        require(cursor == [(44, 24), (44, 16), (52, 16)] and result == (128, 0x1716, 0),
                "Atlas input and cancel")
        return dict(result=result, cursor=cursor)

    require(at(0)[16:19] == at(1)[16:19] and at(0)[3] == 0, "Menu exit")
    if case == "vault":
        path(0xC53000, 0xC59DE8, 0xC5A06D, 0xC5A195, 0xC5A25A, 0xC53854)
        states = [r[12:15] for r in (at(0xC53000), at(0xC5A06D), keys[8250],
                                     at(0xC5A195), at(0xC5A25A), at(0))]
        require(at(0xC53000)[3] == 7 and states == [(17, 3, 0), (17, 3, 1), (17, 2, 1),
                (17, 3, 1), (17, 3, 0), (17, 3, 0)], "Warehouse transfer order")
        return dict(stacks=states)
    if case == "options":
        path(0xC53000, 0xC57CBC, 0xC57E65, 0xC53854)
        prefs = [keys[f][10:12] for f in (8250, 8340, 8430, 8610, 8700)]
        require(at(0xC57CBC)[5] == 6 and prefs == [(0, 0), (0, 1), (0, 0), (1, 0), (0, 0)]
                and at(0)[10:12] == at(1)[10:12], "Sound and repeat changes")
        return dict(preferences=prefs)
    path(0xC53000, 0xC53D5C, 0xC549B7, 0xC57A42, 0xC57B41, 0xC57BB7, 0xC53854)
    panels = [keys[f][5:7] for f in (8250, 8880, 9330)]
    require(case == "arts" and panels == [(1, 3), (2, 4), (4, 4)]
            and at(0xC57BB7)[8] == 1, "Technique, spell and journal panels")
    return dict(panels=panels, entries=1)


def portrait(rows, image):
    require(special.one(rows, "moves", 0xC4C466)[3] == 146, "Portrait move count")
    first = []
    for _, _, bank, x, y, code, data in special.events(rows, "move"):
        p = physical(bank << 16 | x)
        require(code == (0x547E006B | bank << 8) and x <= 65504 and
                image[p:p+32] == data.to_bytes(32, "big"), "Generated MVN packet")
        first.append((bank, x, y, code))
    require([v[:3] for v in first] == [(0xDF, 0xB1A0, 0x4000), (0xDE, 0xCC00, 0x4080)],
            "Portrait sources")
    return dict(calls=146, entry=0x7E0A0A, caller=0xC43F2B, first=first)


def observe(rows, rom):
    cpu, work, indexed = [], [], []
    for frame, kind, *args in rows:
        if kind == "reach":
            if args[0] >> 16 in (0x7E, 0x7F, 0x00, 0x80):
                work.append([frame]+args)
            else:
                cpu.append((frame, "cpu", *args))
        if kind == "index":
            pc, x = args
            if pc >> 16 in (0x7E, 0x7F, 0x00, 0x80):
                continue
            p = physical(pc)
            require(rom[p] in (0xFC, 0x7C) and 0 <= x < 65536, "Unexpected indexed transfer")
            word = int.from_bytes(rom[p+1:p+3], "little")
            bank = pc & 0xFF0000
            slot = bank | ((word+x) & 65535)
            target = bank | rom[physical(slot)] | (rom[physical(bank | ((slot+1) & 65535))] << 8)
            indexed.append([pc, x, slot, target])
    starts = samples(cpu)
    for pc, x, slot, target in indexed:
        require(pc in starts and target in starts, f"Unobserved indexed target {target:06X}")
    return cpu, work, indexed


def check(root, output, image, spans):
    src = root/"tests/mesen"
    output_dir = output/"reach"
    output_dir.mkdir(exist_ok=True)
    report = output_dir/"report.json"
    report.unlink(missing_ok=True)
    coverage = Coverage(output, spans, image)
    results = {}
    for probe, case, limit in RUNS:
        if probe not in ("region", "extra_menus"):
            folder = output_dir/case
            folder.mkdir(exist_ok=True)
            script = (folder/"probe.lua").resolve()
            observer = "ram_move" if case == "buy" else "reach"
            content = b"\n".join((src/f"{name}.lua").read_bytes() for name in ("routes", observer, probe))
            if not script.exists() or script.read_bytes() != content:
                script.write_bytes(content)
        fixture = case not in ("normal", "arts", "options")
        entry = results[case] = dict(probe=probe, frames=limit, fixture=fixture)
        for side, rom in (("original", image), ("rebuilt", (output/"rs3.sfc").read_bytes())):
            seed = None if case != "normal" else routes.forest_state(root, output, rom, side)
            if case == "buy" or probe in ("region", "extra_menus"):
                seed = routes.room_state(root, output, rom, side)
            if probe in ("region", "extra_menus"):
                trace = routes.replay(root, output, rom, side, probe, case, seed=seed, fixture=fixture)
            else:
                trace = capture(rom, script, folder/side, scenario=case, fixture=fixture, seed=seed, timeout=600)
            rows, _ = routes.read(trace, case, limit)
            if probe == "strategy":
                outcome = special.army(case, rows, rom)
            elif probe == "ending":
                outcome = story.ending(case, rows, rom)
            elif probe == "extra_menus":
                outcome = panel(case, rows)
            elif probe == "commerce":
                outcome = dict(special.trade(case, rows, rom), generated=portrait(rows, rom))
            elif probe == "region":
                outcome = region(case, rows, rom)
            else:
                outcome = combat.roster(case, rows)
            require(entry.setdefault("outcome", outcome) == outcome, "Extended probe outcome changed")
            if probe in ("commerce", "region", "extra_menus"):
                cpu, work, indexed = rows, [], []
            else:
                cpu, work, indexed = observe(rows, rom)
            entry[side] = dict(coverage=coverage.record(case+"/"+side, cpu), wram=work,
                               indexed=indexed, trace=sha(trace.encode()))
            observed = set(samples(cpu))
            if side == "original":
                original = observed
            else:
                entry["original_only"] = sorted(original-observed)
                entry["rebuilt_only"] = sorted(observed-original)
    totals = coverage.save(output_dir)
    report.write_text(json.dumps(dict(routes=results, totals=totals), indent=2, sort_keys=True)+"\n")
    print("PASS extended bank probes", totals)
