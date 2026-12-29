"""Capture and independently check the cold, controller-only event pilot."""
from collections import Counter
import json
import os
from pathlib import Path
import subprocess
import tempfile

from tools.mesen import environment
import time

from .cartridge import physical, require, sha, verify
from .flow import State


def capture(image, script, folder, refresh):
    verify(image)
    return _capture(image, script, folder, refresh)


def _capture(image, script, folder, refresh):
    exe = Path(os.getenv("MESEN_BIN") or
               "/Applications/Mesen.app/Contents/MacOS/Mesen").expanduser().resolve()
    require(exe.is_file(), "Set MESEN_BIN to the Mesen executable")
    controls = script.with_name("julian.lua").read_bytes()
    key = dict(profile='isolated-v1', controls=sha(controls), rom=sha(image), script=sha(script.read_bytes()), emulator=sha(exe.read_bytes()),
               route="julian-v1", seed="cold", inputs="controller only")
    folder.mkdir(parents=True, exist_ok=True)
    meta = folder / "run.json"
    products = ("pilot.tsv", "dialogue.png", "dialogue.mask", "mesen.log")
    if not refresh and meta.is_file():
        cached = json.loads(meta.read_text())
        if cached.get("key") == key and all((folder / p).is_file() and
                sha((folder / p).read_bytes()) == cached["hashes"].get(p) for p in products):
            print(f"  {folder.name} reused verified capture")
            return (folder / "pilot.tsv").read_text()

    start = time.perf_counter()
    with tempfile.TemporaryDirectory() as tmp:
        home = Path(tmp).resolve()
        cart = home / "cart.sfc"
        cart.write_bytes(image)
        (home / "julian.lua").write_bytes(controls)
        meta.unlink(missing_ok=True)
        with (folder / "mesen.log").open("wb") as log:
            subprocess.run([exe, "--testrunner", "--timeout=45", cart, script],
                           cwd=home, env=environment(home), stdout=log,
                           stderr=subprocess.STDOUT, timeout=60, check=True)
        require(cart.read_bytes() == image, "Emulator modified the input copy")
        trace = (home / "pilot.tsv").read_text()
        require(trace and trace.splitlines()[-1].startswith("DONE ") and
                (home / "dialogue.png").read_bytes().startswith(
            b"\x89PNG\r\n\x1a\n"), "Missing completion marker or dialogue screenshot")
        for filename in ("pilot.tsv", "dialogue.png", "dialogue.mask"):
            (folder / filename).write_bytes((home / filename).read_bytes())
        hashes = {name: sha((folder / name).read_bytes()) for name in products}
        meta.write_text(json.dumps(dict(key=key, hashes=hashes), sort_keys=True, indent=2)+"\n")
    print(f"  {folder.name} {time.perf_counter()-start:.2f}s, {len(trace)} trace bytes")
    return trace


def decode(trace):
    rows = []
    for line in trace.splitlines():
        tag, *values = line.split()
        if tag == "RANGE":
            rows.append((tag, *(int(v, 16) for v in values)))
        else:
            rows.append((tag, int(values[0]), *(int(v, 16) for v in values[1:])))
    require(rows and rows[-1][0] == "DONE" and 0 < rows[-1][1] <= 1600, "Incomplete pilot trace")
    return rows


def event_range(image, number):
    bank = 0xFA + (number >> 10)
    index = (number & 1023) * 2
    base = physical(bank << 16)
    def end(i):
        return 0x800 + int.from_bytes(image[base+i:base+i+2], "little")
    return bank, end(index-2) if index else 0x800, end(index)


def check_lookup(rows, image):
    require([r[2] for r in rows if r[0] == "SELECT"] == [0x800, 0x846], "Wrong opening route")
    gate = [r for r in rows if r[0] == "GATE"]
    expected_path = [0xC01B93,0xC01B95,0xC01B98,0xC01B9B,0xC01BB6,0xC01BB8,0xC01BBA]
    require([r[2] for r in gate] == expected_path and
            all(r[4:] == (1,0x1399,0x1564) for r in gate), "Lost event before interpreter")
    ranges = []
    for i, row in enumerate(rows):
        if row[0] != "SELECT":
            continue
        number = row[2]
        previous = 0xC01B48 if number == 0x800 else 0xC01B46
        require(rows[i-1] == ("FROM", row[1], previous, image[physical(previous)], number),
                "Unexpected selector predecessor")
        bank, first, last = event_range(image, number)
        directory = (bank << 16) + 2 * (number & 1023)
        reads = []
        require(rows[i+1][2] == 0xC01B4C, "Missing selector entry")
        for j in range(i+1, len(rows)):
            current = rows[j]
            if current[0] == "R":
                reads.append(current[2])
            if current[0] == "RANGE":
                require(current[1:] == (number, bank, first, last, 1), "Event range mismatch")
                require(rows[j-1][2] == 0xC01B8E, "Missing selector RTS")
                break
        else:
            raise ValueError("Missing live event bounds")
        expected = list(range(directory - (2 if number & 1023 else 0), directory+2))
        require(reads == expected, "Incorrect directory access")
        ranges.append(dict(event=f"{number:03X}", bank=f"{bank:02X}", start=f"{first:04X}",
                           end=f"{last:04X}", frame=row[1]))
    return ranges


def dispatch(group, image):
    """Verify one directive fetch and its actual branch or indexed transfer."""
    _, frame, event, bank, cursor = group[0]
    require((event, bank) == (0x846, 0xFC) and 0x1399 <= cursor < 0x1564, "VM cursor escaped 846")
    addr = (bank << 16) | cursor
    require(group[1][:3] == ("X", frame, 0xC01BC6) and group[2][:3] == ("R", frame, addr),
            "Missing script fetch")
    code = group[2][3]
    if code < 0x20 or code >= 0x50:
        target = 0xC01BDD if code < 0x20 else 0xC01C29
        require(any(r[:3] == ("X", frame, target) for r in group), "Wrong outer dispatch path")
        return None
    index = 2 * (code - 0x20)
    pointer = 0xC03AD6 + index
    i = next((i for i, r in enumerate(group) if r[:3] == ("X", frame, 0xC01BDA)), None)
    require(i is not None and group[i][9] == index and i+3 < len(group), "Wrong dispatch index")
    low, high, handler = group[i+1:i+4]
    require(low[:3] == ("R", frame, pointer) and high[:3] == ("R", frame, pointer+1),
            "Missing indexed pointer reads")
    target = 0xC00000 | low[3] | high[3] << 8
    require(handler == ("HANDLER", frame, target, image[physical(target)]),
            "Unexpected indirect target")
    return f"{code:02X}", f"{target:06X}"


def observe(trace, image):
    rows = decode(trace)
    observed = []
    reads = set()
    for row in rows:
        if row[0] in ("X", "R", "HANDLER", "GATE", "FROM"):
            require(image[physical(row[2])] == row[3], f"ROM evidence mismatch at {row[2]:06X}")
        if row[0] == "R":
            reads.add(row[2])
        if row[0] == "X":
            _, _, pc, _, ps, e, db, direct, _, _, _ = row
            observed.append((pc, State(e, ps >> 5 & 1, ps >> 4 & 1, ps & 1, db, direct)))
    require(("LOOP", 32768) in rows, "Unexpected WRAM clear count")
    ranges = check_lookup(rows, image)
    starts = [i for i, r in enumerate(rows) if r[0] == "VM"]
    require(starts and rows[starts[0]][4] == 0x1399, "Missing initial dispatch")
    require(rows[starts[0]-1][0] == "GATE", "Missing transition into interpreter")
    calls = Counter()
    targets = {}
    for i, end in zip(starts, starts[1:] + [len(rows)]):
        result = dispatch(rows[i:end], image)
        if result:
            code, target = result
            targets[code] = target
            calls[code] += 1
    require(len(starts) == 57 and sum(calls.values()) == 31 and
            targets.get("33") == "C02F5F" and targets.get("22") == "C01C50",
            "Incomplete opening dispatch evidence")
    require(rows[starts[-1]][4] == 0x1440 and rows[-2][0] == "HANDLER" and
            rows[-2][2] == 0xC026C9 and rows[-1][1] == rows[starts[-1]][1] + 1,
            "Expected completion at the first pause")
    require(set(range(0xFC1430, 0xFC1441)) <= reads, "Missing opening text or pause")
    # Cold boots can differ in frame number. Preserve execution order and
    # compare every watched bus operation, independent of when it happened.
    sequence = [(r[0], *r[2:]) for r in rows if r[0] in ("X", "HANDLER", "R", "VM", "FROM", "GATE")]
    return observed, dict(sequence_sha256=sha(json.dumps(sequence).encode()), events=ranges,
                          dispatches=len(starts), distinct_reads=len(reads),
                          watched_pcs=len({r[2] for r in rows if r[0] in ("X", "HANDLER", "FROM", "GATE")}),
                          distinct_handlers=len(set(targets.values())),
                          indexed_jumps=sum(calls.values()), targets=targets, samples=calls,
                          unobserved_slots=48-len(targets))
