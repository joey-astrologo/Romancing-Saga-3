"""Room movement, interaction and location changes from controller-only traces."""
from collections import Counter
import json

from . import field_maps, routes
from .cartridge import require
from .route_coverage import Coverage, samples

CASES = {"wall": 8140, "north": 8180, "stairs": 9800}
EVENTS = {
    "wall": [],
    "north": [(7861, 0x406, 3), (7863, 0x40B, 3), (7868, 0x40A, 0)],
    "stairs": [(8243, 0x400, 255), (9009, 0x401, 255), (9275, 0x40D, 0)],
}


def camera(x, y):
    """Observed limits of map 025F during unassisted movement."""
    return max(0, min(152, x-136)), max(-128, min(0, y-256)) & 65535


def location(data):
    """Five bytes logged from FE00 in address order."""
    raw = data.to_bytes(5, "big")
    return raw[0], int.from_bytes(raw[1:3], "little"), raw[3], raw[4]


def validate(case, rows):
    require(rows[0] == (7800, "room", 7, 0, 0x25F, 0x128, 0x70, 100), "Field checkpoint")
    frames = {r[0]: r for r in rows if r[1] == "field"}
    require(list(frames) == list(range(7801, CASES[case]+1)), "Missing field sample")
    events = [(r[0], r[2], r[5]) for r in rows if r[1] == "event"]
    require(events == EVENTS[case], "Unexpected interaction or linked event")
    steps, transfers = Counter(), []
    tested = 0
    prev = rows[0][4:7]
    for f, row in frames.items():
        m, x, y, sx, sy, active = row[2:8]
        obj = row[10].to_bytes(64, "big")
        require((x, y) == (int.from_bytes(obj[16:18], "little"), int.from_bytes(obj[18:20], "little")),
                "Lead position disagrees with object")
        if m == 0x25F and not active:
            require(camera(x, y) == (sx, sy), f"Camera at frame {f}")
            tested += 1
        change = (x-prev[1], y-prev[2])
        if m != prev[0]:
            transfers.append((f, m, x, y, location(row[13])))
        elif sum(map(abs, change)) > 1:
            require(case == "stairs" and active and change == (-8, -112), "Unexpected displacement")
        else:
            steps[change] += 1
        prev = (m, x, y)

    if case == "wall":
        require(steps[(1, 0)] == 88 and steps[(0, 1)] == 16 and steps[(-1, 0)] == 80
                and steps[(0, -1)] == 16, "Unexpected step counts")
        require(all(frames[f][8] == 0x0100 for f in range(7858, 7890)) and
                frames[7890][4] > frames[7857][4], "No lateral deflection")
        require(all(frames[f][3:5] == (0x130, 0x70) and frames[f][8] == 0x0800
                    for f in range(8050, 8100)), "Blocked north input")
    if case == "north":
        require(steps[(0, 0)] == 380 and frames[8180][17] == 0x40A, "Actor interaction")
    if case == "stairs":
        require(transfers == [(8264, 0x256, 416, 336, (0, 0x25F, 13, 38)),
                              (9028, 0x25F, 104, 296, (1, 0x256, 52, 41))], "Map transfer")
        require(frames[8717][7] == 0 and frames[9800][2:5] == (0x25F, 112, 184) and
                frames[9800][17] == 0x40D, "Room outcome")
    else:
        require(not transfers, "Unexpected exit")
    return dict(camera_samples=tested, events=events, transfers=transfers,
                steps={str(k): v for k, v in steps.items()}, last=prev)


def collision(case, rows, image):
    counts = Counter()
    sites = Counter()
    redirects = []
    hits = []
    for i, (frame, kind, *args) in enumerate(rows):
        counts[kind] += 1
        if kind == "cell":
            x, y, width, idx, address, tile = args
            require(idx == y*width+x and address >> 16 in (126, 127), "Terrain cell address")
            offset = 0x39A400+4*tile
            words = tuple(int.from_bytes(image[j:j+2], "little") for j in (offset, offset+2))
            require(rows[i+1] == (frame, "tile", tile, *words), "Terrain descriptor")
        elif kind == "mask":
            value, address, existing, index, shift = args
            require(address >> 16 in (126, 127) and 0 <= shift <= 7, "Object plane bounds")
            require(image[0x210005+index] << shift == value, "Footprint mask")
            require(rows[i+1] == (frame, "hit", value & existing), "Footprint intersection")
            if value & existing:
                hits.append(frame)
        elif kind == "result":
            sites[args[0]] += 1
            if args[0] in (0xC05AE2, 0xC05AE8, 0xC05AEE, 0xC05AF4):
                redirects.append((frame, args[0] & 65535))
    require(counts["mask"] == counts["hit"] > 0 and counts["tile"] == counts["cell"] > 0,
            "Unpaired collision samples")
    expected = {"wall": [(7857, 0x5AF4), (7897, 0x5AF4)], "north": [],
                "stairs": [(7938, 0x5AE8), (8130, 0x5AEE), (8226, 0x5AE2)]}
    require(redirects == expected[case], "Deflection changed")
    require(hits == ([8736, 9376, 9376, 9376] if case == "stairs" else []), "Contact frames")
    if case == "north":
        require(sites[0xC07AFD] == sites[0xC0A829] == 1, "Missing interaction probe")
    if case == "wall":
        require(sites[0xC07FD6] == 25 and sites[0xC08114] == 54, "Movement decisions")
    return dict(samples=counts, outcomes={f"{p:06X}": v for p, v in sites.items()},
                contacts=hits, redirects=redirects)


def axis(value, delta, mask, size):
    """C0:7132 and 7164 rotate separate masks and correct one wrap."""
    require(0 < size < 0x8000 and 0 <= mask <= 255, "Invalid movement bounds")
    if not mask & 1:
        return value, mask >> 1
    value = (value + delta) & 65535
    if value >= 32768:
        if value + size >= 65536:
            value = (value + size) & 65535
    elif value >= size:
        value -= size
    return value, (mask >> 1) | 128


def motion(rows, image):
    pending, pairs = None, 0
    tasks = Counter()
    for row in rows:
        frame, kind, *data = row
        if kind == "task":
            table, index, slot, task, pc = data
            require(table in (0x7022, 0x70AA) and index == 2*task < 136 and slot % 64 == 0
                    and slot < 2048, "Actor task dispatch")
            target = int.from_bytes(image[table+index:table+index+2], "little")
            require(pc == 0xC00000+target, "Actor task target")
            tasks[f"{table:04X}/{task:02X}"] += 1
        elif kind == "step":
            pc, slot, x, y, dx, dy, mx, my, width, height, key = data
            if pc == 0xC07132:
                require(pending is None, "Overlapping actor steps")
                x, mx = axis(x, dx, mx, width)
                if my & 1:
                    key = axis(y, dy, my, height)[0]
                y, my = axis(y, dy, my, height)
                pending = (frame, kind, 0xC0719B, slot, x, y, dx, dy, mx, my, width, height, key)
            else:
                require(row == pending, "Actor deltas, masks or sort key")
                pending = None
                pairs += 1
    require(pending is None and pairs == 736 and sum(tasks.values()) == 6933, "Incomplete actor trace")
    return dict(steps=pairs, tasks=tasks)


def check(root, output, image, spans):
    folder = output/"field"
    report = folder/"report.json"
    report.unlink(missing_ok=True)
    coverage = Coverage(output, spans, image)
    results = {}
    maps = field_maps.survey(image)
    map_report = folder/"maps.json"
    map_report.unlink(missing_ok=True)
    for side, rom in (("original", image), ("rebuilt", (output/"rs3.sfc").read_bytes())):
        seed = routes.room_state(root, output, rom, side)
        for case, last in CASES.items():
            trace = routes.replay(root, output, rom, side, "field", case, seed=seed)
            rows, _ = routes.read(trace, case, last)
            result = validate(case, rows)
            contexts = {pc: (obs[0].opcode, obs[0].state) for pc, obs in samples(rows).items()}
            trace = routes.replay(root, output, rom, side, "collision", case, seed=seed)
            probes, _ = routes.read(trace, case, last)
            result["collision"] = collision(case, probes, rom)
            signature = contexts, [r for r in rows if r[1] != "cpu"], probes
            if case == "stairs":
                trace = routes.replay(root, output, rom, side, "maps", case, seed=seed)
                samples_map, _ = routes.read(trace, case, last)
                result["visits"] = field_maps.verify_transfers(rom, samples_map, maps["words"], maps["records"])
                trace = routes.replay(root, output, rom, side, "motion", case, seed=seed)
                movement, _ = routes.read(trace, case, last)
                result["motion"] = motion(movement, rom)
                signature += (samples_map, movement)
            if side == "original":
                results[case] = dict(signature=signature, coverage=coverage.record(case, rows))
            else:
                require(signature == results[case].pop("signature"), f"Field replay differs in {case}")
            results[case][side] = result
    totals = coverage.save(folder)
    map_report.write_text(json.dumps(maps, sort_keys=True)+"\n")
    report.write_text(json.dumps(dict(routes=results, totals=totals, maps=maps["totals"]), sort_keys=True, indent=2)+"\n")
    print("PASS field movements, blocking, interaction, camera, exit and return", totals)
