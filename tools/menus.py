"""Controller menu paths and disposable shop transactions in Katarina's room."""
import json

from . import routes, items
from .cartridge import require, sha
from .route_coverage import Coverage
from . import menu_phase as room

CASES = {"navigation": 8535, "inventory": 9540, **dict.fromkeys(("sale", "poor", "limit", "full"), 9960)}
PLAYER = ("navigation", "inventory")


def inventory(case, frame):
    """Expected complete bag and wallet before input at this frame."""
    if case in PLAYER:
        return 100, bytes([0x90, 1, 0xC0, 1] + [255, 0]*30)
    cash = 0 if case == "poor" else 5000
    ids = [9 if case == "limit" else 0, 17, 106, 147, 167, 172, 194, 64]
    ids += list(range(208, 232)) if case == "full" else [255]*24
    pairs = bytearray()
    for i, item in enumerate(ids):
        count = 99 if case == "limit" else i+3
        pairs.extend([item, 0 if item == 255 else count])
    if case == "sale" and frame >= 8220:
        pairs[16] = 9  # Reservation survives the quantity cancellation.
    if case == "sale" and frame >= 8700:
        cash -= 600
        pairs[16:18] = bytes([9, 1])
    if frame >= 9540:
        cash = min(10000, cash+4999)
        pairs[5] -= 1
    return cash, bytes(pairs)


def validate(case, events, pics, pins, *, cycle=None):
    require(events[0] == (7800, "room", 7, 0, 0x25F, 0x128, 0x70, 100), "Wrong seed")
    require(set(pins) == set(pics), "Missing or unexpected frame")
    hashes = {k: sha(v) for k, v in pics.items()}
    for k, v in hashes.items():
        if k == "field" and cycle is not None:
            observations, references = cycle
            phase = room.verify(observations, pics[k], CASES[case], references)
        else:
            require(v in pins[k], f"Unexpected {case} {k} image {v}")
        require(len(pics[k]) == (256*239 if k == "field" else 512*478)*3, "Wrong display mode")
    sites = [r[2] for r in events if r[1] == "site" and r[2] != 0xC5D768]
    middle = {
        "navigation": [0x3AE1, 0x37DA],
        "inventory": [0x3AE1, 0x37DA, 0x3BE9, 0xD24B, 0xD669, 0x579F, 0x3BE9, 0xD24B,
                      0xD669, 0x3AE1, 0x37DA, 0x7206, 0x3AE1, 0x37DA],
    }.get(case, [0xA643, 0xA6A4, 0xA6C3])
    require(sites == [0xC50000+n for n in [0x378F, *middle, 0x3854, 0x3891]], "Screen route")
    buttons = {r[0]: r for r in events if r[1] == "button" and r[0] >= 7980}
    step = {"navigation": 45, "inventory": 90}.get(case, 120)
    size = {"navigation": 10, "inventory": 16}.get(case, 15)
    require(list(buttons) == [7980+step*i for i in range(size)], "Button schedule")
    fixtures = [r for r in events if r[1] == "fixture"]
    require(len(fixtures) == int(case not in PLAYER) and
            all(r[2] == 0x208 for r in fixtures), "Fixture boundary")
    require(events[-1][1] == "end", "Missing return")
    for r in [*fixtures, *buttons.values(), events[-1]]:
        require((r[7], r[8].to_bytes(64, "big")) == inventory(case, r[0]),
                f"{case} bag or wallet at {r[0]}")
        require(r[9] == 0x34140005A9FFFFFF, "Changed equipment")
    if case == "navigation":
        require([r[3] for r in buttons.values()] == [*range(8), 0, 7], "Command wrap")
    elif case == "inventory":
        require([r[3] for r in buttons.values()] == [0]*7+[1, 2]+[3]*7 and
                [r[4] for r in buttons.values()] == [0]*11+[1]+[0]*4, "Item cursor")
    else:
        require(buttons[8220][-2] == int(case == "sale"), "Unexpected buy prompt")
        if case == "sale":
            require([buttons[f][-2] for f in (8340, 8460, 8580)] == [2, 0, 1], "Cancel and retry")
        else:
            require(pics["buy"] == pics["offer"] == pics["paid"] and buttons[8340][4] == 9,
                    "Invalid purchase advanced")
        require(buttons[9420][4] == 2 and buttons[9420][-2] == 1, "Sale confirmation")
    return dict(visible=hashes, wallet=events[-1][7], screens=[f"{p:06X}" for p in sites],
                light=phase if cycle is not None else None)


def sale_credit(cash, reserve, price):
    require(0 <= cash <= 10000 and 0 <= reserve < 2**32 and 0 < price <= 10000, "Invalid sale")
    total = cash + price//2
    return min(total, 10000), min(reserve+max(total-10000, 0), 0xFFFFFFFF)


def overflow(case, rows, image):
    high = 1 if case == "carry" else 65535
    require(rows[0][1:] == ("room", 7, 0, 0x25F, 0x128, 0x70, 100) and
            rows[1][1:] == ("fixture", 9999, 65534, high, 106, 1), "Incorrect sale setup")
    price = 0x3E9958+2*106
    wallet, reserve = sale_credit(9999, high*65536+65534,
                                  int.from_bytes(image[price:price+2], "little"))
    sites = [r[2] for r in rows if r[1] == "sale"]
    extra = [] if case == "carry" else [0xC5AD63]
    require(sites == [0xC5AD43, *extra, 0xC5AD6C, 0xC53854], "Reserve branch")
    funds = [r[2:] for r in rows if r[1] == "funds"]
    final = (wallet, reserve & 65535, reserve >> 16)
    require(funds[0] == (9999, 65534, high, 255, 0) and
            funds[-2:] == [(*final, 255, 0), (*final, 192, 1)] and
            rows[-1][1:] == ("end", *funds[-1]), "Reserve or bag cleanup")
    return dict(wallet=wallet, reserve=reserve, sites=[f"{a:06X}" for a in sites])


def check(root, output, image, spans):
    folder = output/"menus"
    report = folder/"report.json"
    report.unlink(missing_ok=True)
    pins = json.loads((root/"analysis/menus.json").read_text())
    coverage = Coverage(output, spans, image)
    results = {k: {} for k in CASES}
    for side, rom in (("original", image), ("rebuilt", (output/"rs3.sfc").read_bytes())):
        state = routes.room_state(root, output, rom, side)
        for case, last in CASES.items():
            trace = routes.replay(root, output, rom, side, "menus", case,
                                  fixture=case not in PLAYER, seed=state)
            rows, pics = routes.read(trace, case, last, hires=True)
            lights = [r for r in rows if r[1]=="light"]
            rows = [r for r in rows if r[1]!="light"]
            result = validate(case, rows, pics, pins[case], cycle=(lights,pins))
            rows_cpu = {r[2]: (r[3], r[4] & 0x30, r[5], r[6]) for r in rows if r[1] == "cpu"}
            require(rows_cpu and all(pc >> 16 == 0xC5 for pc in rows_cpu), "Bad menu bank")
            signature = (rows_cpu, [r for r in rows if r[1] != "cpu"])
            if side == "original":
                results[case]["coverage"] = coverage.record(case, rows)
                results[case]["signature"] = signature
            else:
                require(signature == results[case].pop("signature"), f"Menu trace differs in {case}")
            results[case][side] = result
        for case in ("single", "group", "atcap", "move"):
            trace = routes.replay(root, output, rom, side, "items", case, fixture=True, seed=state)
            rows, _ = routes.read(trace, case, 9240)
            name = "items-"+case
            result = items.validate(case, rows, rom)
            if side == "original":
                results[name] = dict(signature=rows, coverage=coverage.record(name, rows))
            else:
                require(rows == results[name].pop("signature"), f"Item trace differs in {case}")
            results[name][side] = result
        for case in ("carry", "maximum"):
            trace = routes.replay(root, output, rom, side, "overflow", case, fixture=True, seed=state)
            rows, _ = routes.read(trace, case, 8940)
            result = overflow(case, rows, rom)
            if side == "original":
                results[case] = dict(signature=rows)
            else:
                require(rows == results[case].pop("signature"), "Reserve trace differs")
            results[case][side] = result
    totals = coverage.save(folder)
    report.write_text(json.dumps(dict(routes=results, totals=totals), sort_keys=True, indent=2)+"\n")
    print("PASS menu wrap, status, equipment, inventory operations, 64 recovery updates, shop, three purchase refusals and reserve carry/saturation", totals)
