"""Trace Japanese 846 and 401 from the VM to tile placement and visible output."""
from collections import Counter
import json

from . import routes
from .cartridge import BASE, require, sha
from .events.windows import Op
from .events.event_rebuild import supplemental

CASES = {"fixed": 1750, "renamed": 2240, "wait": 9800, "prepare": 9460,
         "blocked-actor": 9240, "blocked-story": 9240}


def glyph_address(code):
    if 0x50 <= code <= 0xFF:
        glyph = code-0x50
    else:
        require(0x2000 <= code < 0x2400, "Not an event glyph")
        glyph = code-0x2000
    offset = (glyph//8)*256 + (glyph%8)*16
    require(offset+128+8+6 < 0x8000, "Font bank overrun")
    return glyph, offset


def after_glyph(slot, width, height, x, y, vram, phase):
    require(slot in range(0, 256, 64) and 0 <= x < width and 0 <= y < height and
            0x2800 <= vram < 0x2C00 and phase in range(0, 16, 2), "Bad glyph position")
    if phase == 2:
        return slot, x, y, vram, 0
    if x+1 == width:
        row = min(y+1, height-1)
        return slot, 0, row, vram-2*x+64*(row-y), 0
    return slot, x+1, y, vram+2, (phase-2) % 16


def verify_name_pixels(raw, image, codes):
    """Predict the displayed foreground directly from the EC bitmaps.

    The first two tile words start at VRAM 2A22. On these routes this
    means pixel x=16, visible y=136. Ignore adjacent punctuation, but
    require both ink and empty pixels inside the name rectangle.
    """
    expected = set()
    for index, code in enumerate(codes):
        base = 0x2C0000 + glyph_address(code)[1]
        for y in range(15):
            p = base+(y//8)*128+y%8
            word = 256*image[p]+image[p+8]
            for x in range(16):
                if word & (0x8000 >> x):
                    expected.add((index*14+1+x, y))
    width = len(codes)*14
    data = routes.crop(raw, 16, 143, width, 16)
    actual = {(i % width, i//width) for i in range(width*16)
              if data[3*i:3*i+3] == bytes((255, 255, 255))}
    require(expected and actual == expected, "Name glyph pixels differ")
    return len(expected)


def fingerprint(raw, kind):
    """Use the visible 224 lines of the Mesen buffer. The room box is 168x56."""
    if kind not in ("prompt", "options"):
        return sha(routes.crop(raw, 0, 7, 256, 224)), None
    box = bytearray(routes.crop(raw, 4, 7+76, 168, 56))
    pulse = set()
    if kind == "options":
        for y in range(20, 52):
            for x in range(12, 156):
                i = (y*168+x)*3
                red, green, blue = box[i:i+3]
                if red == 255 and green == blue and green < 255:
                    pulse.add(green)
                    box[i+1] = box[i+2] = 0
        require(len(pulse) == 1, "Missing or inconsistent choice color")
    return sha(box), next(iter(pulse), None)


def script(record, image):
    pos = record["start"]
    forms = supplemental(image)
    ops = {}
    for code, args, options in record["ops"]:
        op = Op(pos, code, tuple(args), options, extra_format=forms.get(code))
        ops[BASE+pos] = op
        pos = op.end
    require(pos == record["start"]+record["length"], "Wrong dialogue length")
    return ops


def name_path(case, events, image):
    player = case == "renamed"
    names = [row[2:] for row in events if row[1] == "name"]
    require(len(names) == 1 and names[0][:2] == (0xFC1509, 2 if player else 0), "Name request")
    expected = names[0][2].to_bytes(8, "big") if player else image[0x3D1490:0x3D1498].rstrip(b"P")
    n = 8 if player else 2
    require(n == len(expected) and all(0x50 < x <= 255 for x in expected), "Expected short glyphs")
    require([r[2:] for r in events if r[1] == "buffer"] ==
            [(n, int.from_bytes(expected, "big"), 0xFC150B)], "Expansion or return changed")
    paths = [r[2] for r in events if r[1] == "site" and r[2] in (0xC03196, 0xC031CB)]
    require(paths == [0xC031CB if player else 0xC03196], "Character substitution source")
    pcs = [row[2] for row in events if row[1] == "fetch"]
    pos = pcs.index(0xFC1509)
    require(pcs[pos+1:pos+2+n] == [*range(0x7ED56D, 0x7ED56D+n), 0xFC150B], "WRAM fetch order")
    require([r[2] for r in events if r[1] == "event"] == [0x800, 0x846, 0x848] and
            events[-1][2:] == (0, 1, 0x848, 0, 0, 0, 0, 0, 1), "Name route did not resume")
    return expected


def room_path(case, events):
    sessions = [r[2:4] for r in events if r[1] == "event"]
    expected = [0x800, 0x840, 0x841, 0x401, 0x842, 0xB48, 0xB3A, 0x400, 0x401]
    if case == "wait":
        expected.append(0x40D)
        require(sessions[-1][1] == 0xFB08F6, "Wrong choice transfer address")
    require([x[0] for x in sessions] == expected and sessions[4][1] == 0xFB08B9, "Room event chain")
    ticks = [r for r in events if r[1] == "fetch"]
    gates = [(r[2], r[7], r[8]) for r in ticks if r[2] in (0xFB08B6, 0xFB08BB, 0xFB08C2)]
    fixtures = {"blocked-actor": (0xF485, 0xFC, 0xFA), "blocked-story": (0xF4AA, 2, 3)}
    blocked = case in fixtures
    require([r[2:] for r in events if r[1] == "fixture"] ==
            ([fixtures[case]] if blocked else []), "Unexpected flag fixture")
    flags = (3 if case == "blocked-story" else 2, 10 if case == "blocked-actor" else 12)
    require(gates == [(0xFB08B6, 1, 10), (0xFB08B6, *flags), (0xFB08BB, *flags)] +
            ([] if case == "blocked-actor" else [(0xFB08C2, *flags)]), "Flag gate path")
    menu = [(r[2], r[5], r[6]) for r in ticks if r[2] in (0xFB08DF, 0xFB08EA, 0xFB08F3, 0xFB08F5)]
    require(menu == ([] if blocked else [(0xFB08DF, 0, 0), (0xFB08EA, 0, 1),
                                         (0xFB08F3, 0, 2), (0xFB08F5, int(case == "prepare"), 2)]),
            "Choice row or selection changed")
    def sites(pc):
        return [r[3] for r in events if r[1] == "site" and r[2] == pc]
    endings = {"prepare": 0xFB08F8, "blocked-actor": 0xFB08C0, "blocked-story": 0xFB08C7}
    require(sites(0xC02779) == ([endings[case]] if case in endings else []), "Wrong inline ending")
    require(sites(0xC00DA9) == ([] if blocked else [0xFB08E9]), "Scroll path")
    end = (3, 1, 0x40D, 64, 0, 1, 0, 0, 0) if case == "wait" else (flags[0], 0, 0x401, 0, 0, 0, 0, 0, 0)
    require(events[-1][2:] == end, "Room outcome, active slot or depth")


def render(events, ops, name):
    glyphs, phases = Counter(), Counter()
    pending = wait = None
    waits, wraps = [], 0
    for i, (frame, kind, *data) in enumerate(events):
        if kind == "fetch":
            require(pending is None and wait is None, "Unfinished draw or pause")
            pc, end, depth = data[:3]
            if pc < BASE:
                require(0x7ED56D <= pc < 0x7ED56D+len(name) and end == 0xD56D+len(name)
                        and depth == 2, "Name buffer overrun")
                pending = (pc+1, name[pc-0x7ED56D])
            else:
                require(pc in ops and (end, depth) == ((0x1564, 1) if name else (0x8FA, 0)),
                        "Unaligned dialogue cursor or depth")
                if ops[pc].glyph:
                    pending = (BASE+ops[pc].end, ops[pc].code)
                if ops[pc].code == 0x2C:
                    wait = (pc, None)
        elif kind == "site" and data[0] == 0xC026CF:
            require(wait == (data[1], None), "Pause cursor")
            wait = (data[1], frame)
        elif kind == "site" and data[0] == 0xC0274F:
            require(wait and wait[0] == data[1] and wait[1] is not None and frame > wait[1],
                    "Unexpected resume")
            waits.append((wait[0], frame-wait[1]))
            wait = None
        elif kind == "draw":
            require(tuple(data[:2]) == pending and len(data) == 9, "Glyph or cursor mismatch")
            code, phase = data[1], data[-1]
            require(events[i+1][1:] == ("font", *glyph_address(code)), "Wrong font offset")
            require(events[i+2][1:] == ("phase", phase), "Wrong compositor")
            expected = after_glyph(*data[2:])
            require(events[i+3][1:] == ("advance", *expected), "Wrong slot after drawing")
            phases[phase] += 1
            glyphs[code] += 1
            wraps += expected[1] < data[5]
            pending = None
    require(pending is None and wait is None, "Truncated dialogue")
    return dict(glyphs=sum(glyphs.values()), distinct=len(glyphs), phases=phases, wraps=wraps,
                pauses=[dict(cursor=f"{p:06X}", frames=n) for p, n in waits])


def validate(case, text, image, programs, pins):
    events, pictures = routes.read(text, case, CASES[case])
    require(events[-1][1] == "end", "Missing outcome")
    named = case in ("fixed", "renamed")
    if named:
        name = name_path(case, events, image)
    else:
        room_path(case, events)
        name = b""
    checks = render(events, programs[0x846 if named else 0x401], name)
    path = [f"{r[2]:06X}" for r in events if r[1] == "fetch"]
    require(sha(" ".join(path).encode()) == pins["path"], "Changed fetch path")
    require(pictures.keys() == pins["screens"].keys(), "Changed screen set")
    screens = {}
    for key, raw in pictures.items():
        digest, pulse = fingerprint(raw, key)
        require(digest in pins["screens"][key], f"Unrecognized {case} {key} pixels {digest}")
        screens[key] = dict(verified=digest, rgb=sha(raw), pulse=pulse)
    if named:
        start, stop = [r[0] for r in events if r[1] == "site" and
                       r[2] in (0xC026CF, 0xC0274F) and r[3] == 0xFC1512]
        require(start < next(r[0] for r in events if r[1] == "screen") < stop, "Name not paused")
        checks["name_pixels"] = verify_name_pixels(pictures["spoken"], image, name)
        require(set(checks["phases"]) == set(range(0, 16, 2)), "Missing phase")
    checks.update(screens=screens, fetches=len(path), final=events[-1][2:])
    return [e[1:] for e in events], checks


def check(root, output, image):
    out = output/"dialogue/report.json"
    out.unlink(missing_ok=True)
    records = json.loads((output/"archive.json").read_text())["events"]
    programs = {n: script(records[n], image) for n in (0x401, 0x846)}
    refs = json.loads((root/"analysis/dialogue.json").read_text())
    results = {}
    for case in CASES:
        pair = {}
        for name, rom in (("original", image), ("rebuilt", (output/"rs3.sfc").read_bytes())):
            trace = routes.replay(root, output, rom, name, "dialogue", case, fixture=case.startswith("blocked"))
            pair[name], checks = validate(case, trace, rom, programs, refs[case])
            results.setdefault(case, {})[name] = checks
        require(pair["original"] == pair["rebuilt"], f"Dialogue state differs in {case}")
    out.write_text(json.dumps(results, sort_keys=True, indent=2)+"\n")
    print("PASS paired name sources, gate fixtures, both room replies and all eight glyph phases")
