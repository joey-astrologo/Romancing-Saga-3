"""Controller-only exercise of the default frame loop, including held chords."""
from collections import Counter
import json
from typing import NamedTuple

from .cartridge import require
from .survey import capture


class Row(NamedTuple):
    frame: int
    pc: int
    sp: int
    held: int
    delay: int
    repeat: int
    previous: int
    event: int
    cursor: int
    a: int
    ticks: int


def predict(held, delay, repeat, previous):
    if held != previous:
        if held & previous & 0x80:
            return 0xC008B8, 30, repeat, previous
        return 0xC008C5, 30, held, held
    delay = (delay-1) & 255
    if delay:
        return 0xC008A2, delay, 0, previous
    return 0xC008C5, 15, held, held


def parse(trace):
    lines = trace.splitlines()
    require(lines and lines[-1] in ("DONE 1190", "DONE 1191"), "Incomplete input capture")
    shift = int(lines[-1] == "DONE 1191")
    calls, devices, screens, end = [], {}, [], {}
    current = None
    for line in lines[:-1]:
        frame, *fields = line.split()
        frame = int(frame)
        if frame > 853:
            require(frame >= 1034+shift, "Unexpected post-transition sample")
            frame -= shift
        require(len(fields) == 10 and 0 <= frame < 1190, "Invalid controller row")
        r = Row(frame, *(int(v, 16) for v in fields))
        if r.pc == 0xFF0376:
            require(r.frame not in devices, "Duplicate controller sample")
            devices[r.frame] = r
        elif r.pc == 0xC0088B:
            sample = devices.get(r.frame)
            require(current is None and sample and sample.a == r.held and
                    (sample.ticks+1) & 65535 == r.ticks, "Unmatched hardware pad state")
            current = r
        elif r.pc in (0xC008A2, 0xC008B8, 0xC008C5):
            require(current and (current.sp, current.frame, current.held, current.ticks) ==
                    (r.sp, r.frame, r.held, r.ticks), "Broken repeat call")
            require(predict(*current[3:7]) == (r.pc, *r[4:7]), "Pad prediction failed")
            calls.append(r)
            if r.frame >= 1085:
                end[r.frame] = r
            current = None
        else:
            require(r.pc in (0xC00092, 0xC000DA, 0xC00176, 0xC006AA, 0xC006D6, 0xC006EB),
                    "Unknown scheduler hook")
            screens.append(r)
    require(current is None and [r.pc for r in screens[:2]] == [0xC00092, 0xC000DA]
            and all(r.frame == 120 and r.repeat == 0x1000 for r in screens[:2]),
            "Start did not skip the presentation")
    require(1034 in devices and devices[1034].ticks == 0xB1 and devices[1034].cursor == 0x13DF
            and devices[1034].event == 0x846, "Missing controller anchor")
    require(sorted(end) == list(range(1085, 1190)), "Missing sustained input sample")
    for f, r in end.items():
        expected = (0x80 if 1090 <= f < 1155 else 0) | (0x8000 if 1150 <= f < 1160 else 0)
        require(r.held == expected and r.event == 0x846, "Wrong experiment or event")
    require([f for f, r in end.items() if r.pc == 0xC008C5 and f < 1170] ==
            [1090, 1120, 1135, 1155, 1160] and
            [f for f, r in end.items() if r.pc == 0xC008B8] == list(range(1150, 1155)),
            "Unexpected repeat cadence")
    require(len(devices) == 333 and len(calls) == 329, "Unexpected controller sample count")
    return dict(samples=len(devices), calls=len(calls), exits=Counter(f"{r.pc:06X}" for r in calls),
                experiment=[list(r[:2])+list(r[3:9]) for r in end.values()],
                schedule=Counter(f"{r.pc:06X}" for r in screens))


def check(root, output, image, refresh=False):
    folder = output/"input"
    out = folder/"report.json"
    out.unlink(missing_ok=True)
    results = {}
    for name, rom in (("original", image), ("rebuilt", (output/"rs3.sfc").read_bytes())):
        results[name] = parse(capture(rom, root/"tests/mesen/input.lua", folder/name, refresh, True))
    require(results["original"] == results["rebuilt"], "Controller experiments differ")
    out.write_text(json.dumps(results, sort_keys=True, separators=(",", ":"))+"\n")
    print("PASS 333 controller samples, 329 repeat calls, held A, A+B, B and release")
