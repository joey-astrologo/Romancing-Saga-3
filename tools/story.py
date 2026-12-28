"""Paired JP story probes. Report controller runs separately from assisted endings."""
import json
from itertools import groupby

from . import credits, routes
from .cartridge import require, sha
from .route_coverage import Coverage, samples
from .special import events, one, path, requests


HEROES = ("julian", "thomas", "mikhail", "khalid", "sarah", "ellen", "monika", "katarina")
MEMBERS = (0, 3, 5, 4, 2, 1, 6, 7)
VILLAGE = [0x800, 0x846, 0x848, 0x849, 0x84A]
CASTLE = [0x800, 0x840, 0x841, 0x401, 0x842]
FOREST = [0x84C, 0xB4B, 0xB49]
INTRO = {
    "mikhail": ([0x800, 0x844, 0x848, 0x849, 0x845, 0x852], [0x24D, 0x24C, 0x249, 0x252, 0x24E], 1),
    "khalid": ([0x800, 0x847, 0x84A]+FOREST, [0x24A, 0x251, 0x24A, 0x250], 6),
    "monika": (CASTLE+[0x843, 0x848, 0x849, 0x84A], [0x255, 0x258, 0x255, 0x256, 0x25F, 0x249, 0x24A], 6),
    "katarina": (CASTLE+[0xB48, 0xB3A], [0x255, 0x258, 0x255, 0x256, 0x25F], 1),
}
FOLLOW = {
    "mikhail": ([0x858, 0x85A, 0xB39, 0xB3A, 0xB3B], [0x24F, 0x24E, 0x262], 2),
    "monika": ([0x84C, 0xB4B, 0x84D, 0xB49], [0x250], 6),
}


def transitions(rows, kind):
    return [m for m, _ in groupby(r[6] for r in events(rows, kind) if r[2] <= 1)]


def hero(case, rows, image):
    slot = HEROES.index(case)
    base = 0x3E961B+4*slot
    sprite, member, label, title = image[base:base+4]
    template = 0x3E0600+48*member
    star, specialty = image[template+40], image[template+42]
    require(member == MEMBERS[slot], "Grid ID")
    for pc, x in ((0xC58A57, 34*slot), (0xC58A85, 4*slot), (0xC58B59, 8*member),
                  (0xC592A4, 48*member), (0xC594E2, 48*member), (0xC59651, 2*specialty)):
        require(one(rows, "cpu", pc)[8] == x, f"Grid and defaults at {pc:06X}")
    state = one(rows, "scene", 0xC00156)
    record = state[11].to_bytes(24, "big")
    hp = int.from_bytes(record[20:22], "little")
    require(state[8] == member and tuple(record[:2]) == (member, sprite) and hp and
            record[20:22] == record[22:24], "Initial member record")
    fork = [0x84B] if case in ("thomas", "sarah") else []
    ids, maps, count = INTRO.get(case, (VILLAGE+fork+FOREST, [0x24B, 0x249, 0x24A, 0x250], 6))
    require(requests(rows) == ids and transitions(rows, "scene") == maps, f"{case} opening")
    end = one(rows, "scene", 0)
    require(end[3] == ids[-1] and end[5:9] == (int(case in FOLLOW), maps[-1], count, member),
            f"{case} cutoff")
    if case == "monika":
        old = one(rows, "scene", 2)
        require(old[0] == 9800 and old[3] == end[3] and old[5:] == end[5:] and
                len(events(rows, "step", 0xFC1943)) == 1 and events(rows, "step")[-1][2] == 0xFC1950, "Monika wait boundary")
    return dict(slot=slot, member=member, sprite=sprite, label=label, title=title, hp=hp, star=star,
                specialty=specialty, maps=maps, party=count, xy=end[9:11], active=end[5],
                idle_cursor=None if end[5] else end[4])


def transfer(rows):
    """Measure packet 0511 across PPU handoff, independent of input phase."""
    if not events(rows, "step", 0xFC1836):
        return None
    issue, resume = (one(rows, "step", pc) for pc in (0xFC1836, 0xFC1838))
    first, last = (one(rows, "cpu", pc) for pc in (0xFF687C, 0xFF6900))
    require(issue[3:6] == (0x11, 5, 0x848) and resume[3:7] == (0x4F, 12, 0x848, 0x249)
            and issue[0] < first[0] <= last[0] < resume[0], "Event 848 transfer sequence")
    return dict(source=issue[6], issue=issue[0], service=first[0], returned=last[0], resume=resume[0])


def chapter(case, rows, image):
    ids, maps, _ = INTRO[case]
    suffix, more, count = FOLLOW[case]
    member = MEMBERS[HEROES.index(case)]
    require(requests(rows) == ids+suffix and transitions(rows, "chapter") == [0]+maps+more,
            "Chapter continuation")
    end = one(rows, "chapter", 0)
    require(end[3:5] == (member, suffix[-1]) and end[6:] == (more[-1], 0, count, 0, 0),
            "Idle field after opening")
    return dict(maps=maps+more, member=member, party=count, idle_cursor=end[5], active=0)


def legend(case, rows, image):
    skip = case == "skip"
    ids = [0x805] if skip else list(range(0x805, 0x80A))+[0xB4C]*8+[0x805]
    require(requests(rows) == ids, "Legend request order")
    bounds = [0x93D, 0x9C9, 0xA76, 0xB3E, 0xBD7]
    pages = [0] if skip else [0, 1, 2, 3, 0]
    for pc in (0xFF3935, 0xFF3970):
        expected = [(0x805+i, 0xFC0000+bounds[i+(pc == 0xFF3970)], bounds[i+1]) for i in pages]
        require([r[3:6] for r in events(rows, "show", pc)] == expected, "Prologue text extent")
    shows = [r[2] for r in events(rows, "show") if r[2] not in (0xFF3935, 0xFF3970)]
    demos = [] if skip else [0xC20000]*4+[0xC30000, 0xC000C4]
    require(shows == [0xFF3423]+demos+[0xC000DA, 0xFF5B57]+([] if skip else [0xFF3423]),
            "Title return")
    if skip:
        require(one(rows, "show", 0xC000DA)[0] == 2500 and not events(rows, "step"), "Start skip")
    ops = [r[3:5] for r in events(rows, "step") if r[3] in (0x19, 0x15)]
    require(ops == ([] if skip else [(0x19, i) for i in range(240, 244)]+[(0x15, 16)]), "Demo IDs")
    return dict(pages=pages, demos=ops, restart=not skip)


def roll(rows, pages):
    require([r[2:] for r in events(rows, "line")] == [line for page in pages for line in page],
            "Staff line order, coordinates, index or pointer")
    draws, holds, releases, demos = (events(rows, "end", pc)
                                     for pc in (0xC2FE61, 0xC2FED2, 0xC2FEDA, 0xC2FE09))
    require(len(draws) == len(holds) == len(releases) == len(pages) == len(demos)+1 == 18,
            "Staff page or demo count")
    line = 0
    for i, page in enumerate(pages):
        cursor = (0xEA3C+20*i, 0xEB90+14*i)
        require(draws[i][12:] == (0xFEA032, i, line)+cursor, "Staff page cursor")
        line += len(page)
        require(holds[i][13:] == releases[i][13:] == (i, line)+cursor and
                draws[i][0] < holds[i][0] == releases[i][0]-180, "Staff page timing")
        if i < len(demos):
            require(demos[i][13:] == (i+1, line)+cursor and
                    releases[i][0] < demos[i][0] < draws[i+1][0], "Interlude cursor")
    path(rows, "end", 0xC0BB7C, 0xC2FD6F, 0xC2FDB8, 0xC2FE61, 0xC2FEE5, 0xC2FF05)
    for pc in (0xC2FEE5, 0xC2FF05):
        require(one(rows, "end", pc)[12:] == (0xFEA032, 18, 63, 0xEB90, 0xEC7E),
                "End screen state")


def ending(case, rows, image):
    roll(rows, credits.cards(image))
    start, staged = (one(rows, "end", p) for p in (1, 2))
    steps = events(rows, "step")
    ids = requests(rows)
    if case == "staff":
        require(ids == [0xAF1] and start[4] == 0xFCB26B and staged[4] == 0xFCB2A6 and
                [r[3:5] for r in steps] == [(43, 32), (79, 13), (43, 32), (23, 27)], "Direct credits")
        return dict(warp="846 to AF1 tail", panels=0)
    small = case in ("pair", "trio")
    count = {"pair":2, "trio":3, "convoy":6}[case]
    staged_count, flag = (2, 0xCA) if small else (6, 0xAA)
    if case=="trio":
        before,after = [one(rows,"check",i) for i in (1,2)]
        require(before[3:8]==(0xAE4,0xFCB01C,1,0x24B,2) and
                after[3:8]==before[3:7]+(3,), "Trio switch")
    members = (0, 1, 2, 3, 4, 6) if small else (0, 17, 30, 14, 34, 24)
    require(one(rows, "end", 3)[3:6] == (0x846, 0xFC142E, 0x24B) and
            start[3:6] == staged[3:6] == (0xAE4, 0xFCB01A, 0x24B) and
            staged[7] == staged_count and one(rows, "cast", staged_count)[3:] == (flag,)+members, "AE4 fixture")
    path(rows, "end", 3, 1, 2, 0xEA8000, *([0xC3FC03]*4), 0xC2FD6F)
    require(one(rows, "end", 0xEA8000)[12] == 0xFF00B1 and
            all(r[12] == 0xFF00B1 for r in events(rows, "end", 0xC3FC03)) and
            {0xEAB2E3, 0xC3FC62}.issubset(r[12] for r in events(rows, "end", 0)), "Scene NMI")
    captions = [(i, i, image[0x3AB281+8*i]) for i in (1, 7, 6, 4)]
    require([r[3:] for r in events(rows, "caption")] == captions, "Caption selectors")
    ship = ids.index(0xB2C)
    segments = list(range(0xAF1-2*count, 0xAEF))
    require(ids[ship+1:ship+2+count] == [0x885]*count+[segments[0]] and ids.count(0x885) == count
            and [x for x in ids if x < 0xB00 and x != 0x885] ==
            [0xAF2, 0xAF4, 0xAF5]+segments+[0xAF0, 0xAF1], "Ending branches")
    party = one(rows, "step", 0xFCB0DD)
    extra = one(rows, "step", 0xFCB1CB)
    panels = sum(r[3:5] == (0x2B, 255) for r in steps)
    require(party[3:5] == (0x33, 0xAD) and party[9] & 15 == count and
            extra[3:5] == (0x33, 0x32) and extra[8] == flag and
            steps[steps.index(extra)+1][2] == (0xFCB26B if small else 0xFCB1D0) and
            panels == (count+2 if small else 10), "Party and panel tests")
    return dict(warp="846 field to AE4", party=count, members=members[:count], flag=flag,
                captions=captions, panels=panels, segments=segments)


def script(rows, image):
    steps = events(rows, "step")
    work = 0
    for r in steps:
        p = r[2]
        if p >> 8 == 0x7ED5:
            work += 1
        else:
            offset = p-0xC00000
            require(offset >= 0 and image[offset:offset+2] == bytes(r[3:5]),
                    f"Unexpected VM bytes at {p:06X}")
    sequence = [r[1:] for r in rows if r[1] in ("request", "step")]
    return dict(requests=requests(rows), rom_steps=len(steps)-work, wram_steps=work,
                sequence=sha(json.dumps(sequence).encode()))


def screens(probe, case, panels):
    if probe == "heroes":
        return {"opening"}
    if probe == "chapter":
        return set()
    if probe == "legend":
        return {"coast", "coast-next", "805-1", "805-1-late"} | (set() if case == "skip" else
                {"806-1", "807-1", "808-1", "805-2", "805-2-late"})
    if case == "staff":
        return {"end"} | {f"page{i+1}" for i in range(18)}
    return {"end", "page1", "movie3500", "movie6500", "movie9500"} | {
        f"panel{i+1}" for i in range(panels)}


COAST = (
    "acf861874ebb08a886383260c4700d0911b2e9f8f39aafd90720c7e057a541e8",
    "925d8db21c8edbf6fa35fdce25c57244511951a11bb40b232cbf0042bdc6953f",
    "de0100090e6b31b9ed0e861ed81ba6ca8d6e17cb6bc9f4b81aa9b9f38e359162",
    "8a3ad2b9a1fb9287964cc29bf7253babbef29510a5aa98a960f23c6e5d8fa8e4",
)


def coast(rows,pics,pins=COAST):
    """Require both consecutive reference images around frame 480. Retain the raw timeline."""
    times = range(477,484)
    scroll = [(r[0],r[2]) for r in events(rows,"scroll")]
    names = [f"shore{t}" for t in times]
    require([t for t,s in scroll]==list(times) and
            [(r[0],r[2]) for r in events(rows,"screen") if r[2].startswith("shore")]==list(zip(times,names))
            and all(n in pics for n in names), "Missing coast sample")
    phases = []
    for name,(t,y) in zip(names,scroll):
        frame = pics.pop(name)
        digest = sha(frame)
        require(digest in pins,f"Unexpected coast pixels at {t}")
        phase = pins.index(digest)
        if phase in (1,2):
            pics["coast" if phase==1 else "coast-next"]=frame
        phases.append(phase)
    require(1 in phases and 2 in phases and phases[3] in (1,2)
            and all(b-a in (0,1) for a,b in zip(phases,phases[1:]))
            and all(a-b in (0,1) for (_,a),(_,b) in zip(scroll,scroll[1:])),
            "Coast transfer order")
    return list(zip(times,phases,[y for t,y in scroll]))


def validate_captures(probe,case,rows,pics,panels):
    require(pics.keys()==screens(probe,case,panels),f"Capture set {probe}/{case}")
    if probe!="legend":
        require(len(set(pics.values()))==len(pics),f"Repeated screen {probe}/{case}")
        return []
    starts = [r[0] for r in events(rows,"request") if r[3]==0x805]
    expected = [(i,d) for i in range(1,(2 if case=="skip" else 3)) for d in (480,500)]
    phases = events(rows,"wave")
    require(len(starts)*2==len(expected) and [p[2:4] for p in phases]==expected,"Legend samples")
    # Compare distinct scenes and distinct animation phases. A full circuit
    # can return to the very same frame of the *same* animated scene.
    frames = {r[2]:r[0] for r in events(rows,"screen")}
    seen = {}
    for t,_,i,d,phase,tick,hdma,ptr,scroll in phases:
        name = f"805-{i}"+("-late" if d==500 else "")
        require(t==starts[i-1]+d==frames[name] and scroll==0xFFF4 and
                phase==(tick>>2)&15 and hdma==(0x90-phase) and ptr==0xD813+2*phase,
                "Legend scanline state")
        require((d==480 and 8<=phase<=10) or (d==500 and 13<=phase<=15),
                f"Legend phase at {t}")
        token = (d,phase)
        require(seen.setdefault(pics[name],token)==token,"Frozen legend animation")
    for name,value in pics.items():
        if not name.startswith("805-"):
            require(value not in seen,"Unrelated legend scenes identical")
            seen[value]=name
    require(len(seen)>=len(screens(probe,case,panels))-(0 if case=="skip" else 2),
            "Missing distinct legend scenes")
    return phases


def differences(a, b):
    require(a.keys() == b.keys(), "Missing screen")
    changed = {}
    for k in a:
        if a[k] != b[k]:
            require(not k.startswith(("coast","page")), f"Static capture mismatch {k}")
            require(len(a[k]) == len(b[k]), "Display mode mismatch")
            changed[k] = sum(a[k][i:i+3] != b[k][i:i+3] for i in range(0, len(a[k]), 3))
    return changed


RUNS = (("heroes", HEROES, hero), ("chapter", FOLLOW, chapter),
        ("legend", ("loop", "skip"), legend), ("ending", ("staff", "pair", "convoy"), ending))
LENGTH = {("heroes", "monika"): 9825, ("heroes", "mikhail"): 6400, ("heroes", "katarina"): 7800,
          ("chapter", "mikhail"): 17600, ("chapter", "monika"): 14900,
          ("legend", "skip"): 3200, ("legend", "loop"): 18000,
          ("ending", "staff"): 15500, ("ending", "pair"): 47000, ("ending", "convoy"): 47000}


def check(root, output, image, spans):
    folder = output/"story"
    folder.mkdir(exist_ok=True)
    report = folder/"report.json"
    report.unlink(missing_ok=True)
    coverage = Coverage(output, spans, image)
    results = {}
    rebuilt = (output/"rs3.sfc").read_bytes()
    for probe, names, inspect in RUNS:
        fixture = probe == "ending"
        for case in names:
            length = LENGTH.get((probe, case), 9800)
            key = probe+"/"+case
            entry = results[key] = dict(frames=length, fixture=fixture, start="cold")
            for side, rom in (("original", image), ("rebuilt", rebuilt)):
                trace = routes.replay(root, output, rom, side, probe, case, fixture=fixture, timeout=300)
                rows, pics = routes.read(trace, case, length)
                outcome = inspect(case, rows, rom)
                seq = script(rows, rom)
                shoreline = coast(rows,pics) if probe=="legend" else None
                wave = validate_captures(probe,case,rows,pics,outcome.get("panels",0))
                starts = set(samples(rows))
                entry[side] = dict(coverage=coverage.record(key+"/"+side, rows),
                                   wave=wave,shoreline=shoreline,
                                   transfer=transfer(rows) if probe == "heroes" else None,
                                   screens={k: sha(v) for k, v in pics.items()}, trace=sha(trace.encode()),
                                   screen_frames={r[2]: r[0] for r in events(rows, "screen")},
                                   page_frames=[r[0] for r in events(rows, "end", 0xC2FED2)])
                if side == "original":
                    entry.update(outcome=outcome, script=seq)
                    original, observed = pics, starts
                else:
                    require(outcome == entry["outcome"] and seq == entry["script"],
                            f"Story outcome or event sequence changed for {key}")
                    entry["changed_pixels"] = differences(original, pics)
                    entry["original_only"] = sorted(observed-starts)
                    entry["rebuilt_only"] = sorted(starts-observed)
    totals = coverage.save(folder)
    report.write_text(json.dumps(dict(routes=results, totals=totals), indent=2, sort_keys=True)+"\n")
    print(f"PASS {len(results)} paired story routes", totals)
