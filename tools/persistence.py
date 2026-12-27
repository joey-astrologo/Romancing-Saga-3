"""Japanese save slots. Only handle in-memory copies under the emulator harness."""
import json
from struct import iter_unpack

from . import members, routes
from .cartridge import require, sha
from .route_coverage import Coverage, samples


SIZE = 2730
BLANK = bytes([255])*8192
# WRAM offsets relative to F000, packed consecutively after the member block.
# FA49..FA5B deliberately occurs twice. 0x30D is a live frame count.
RUNS = (
    (0x300, 0x30D, 1), (0x30E, 0x372, 1), (0x372, 0x44A, 2),
    (0x44A, 0x45A, 1), (0x45A, 0x46A, 2), (0x46A, 0x560, 1),
    (0x561, 0x951, 1), (0xA41, 0xA5C, 1), (0xA49, 0xE00, 1),
)


def get_slot(data, index):
    require(len(data) == 8192 and index in range(3), "SRAM extent or slot number")
    start = 2+SIZE*index
    return data[start:start+SIZE]


def checksum(slot, index):
    """C5:ED5A, EE80, EEDD. CPY resets carry every four additions."""
    require(len(slot) == SIZE and index in range(3), "Save extent")
    total = index+1
    for i, (word,) in enumerate(iter_unpack("<H", slot[2:])):
        carry = (total >> 16) if i % 4 else 0
        total = (total & 65535)+word+carry
    return total & 65535


def valid(slot, index):
    return checksum(slot, index) == members.hp(slot, 0)


def packed(work, tail):
    """Recreate all bytes following the sum, including inherited buffer residue."""
    require(len(work) == 3584 and len(tail) == 5 and work[0x319] <= 6, "Save inputs")
    out = bytearray()
    for i in range(6):
        if i < work[0x319]:
            row = work[128*i:128*i+128]
            out.extend(members.pack(row, bytes(48), work[0x532])[:41])
        else:
            p = 0x951+48*(i-work[0x319])
            out.extend(work[p:p+41])
    for start, end, stride in RUNS:
        if stride == 1:
            out.extend(work[start:end])
        else:
            out.extend((work[k] & 15) | (work[k+1] & 15) << 4 for k in range(start, end, 2))
    require(len(out) == 0xAA3, "Packed length")
    return bytes(out)+tail


def preview(image, slot):
    """Return the preview except for byte 7, which the reader skips."""
    return (slot[2:7]+bytes([members.template(image, slot[2])[5], slot[0x105]])+
            slot[0x102:0x104]+slot[0xF8:0x100])


def verify_unpack(work, slot):
    """Check each persisted field on the room route before returning to the field."""
    require(work[0x319] == 1 and work[0] == 7 and members.hp(work, 20) == 145, "Katarina restore")
    p = 0xF8
    for start, end, stride in RUNS:
        for offset in range(start, end, stride):
            if stride == 1:
                require(work[offset] == slot[p], f"Slot restore at {0xF000+offset:04X}")
            else:
                require(work[offset:offset+2] == bytes([slot[p] & 15, slot[p] >> 4]), "Nibble restore")
            p += 1
    require(p == 0xAA5 and packed(work, slot[-5:]) == slot[2:], "Restored member or reserve")


def readers(raw):
    """Reboot with only the selected SRAM, or a controlled one-slot change."""
    for index, name in enumerate(("first", "second", "third")):
        yield name, raw[:1]+bytes([index])+raw[2:]
    for index, name, bad in ((2, "damaged", 0x4AB), (0, "tail", 0xAA9), (1, "empty", None)):
        data = bytearray(raw)
        data[1] = index
        start = 2+index*SIZE
        if bad is None:
            data[start:start+SIZE] = bytes([255])*SIZE
        else:
            data[start+bad] ^= 1
        yield name, bytes(data)
    yield "blank", BLANK


def inspect(image, case, rows, initial):
    writing = case == "write"
    current = bytearray(initial)
    cursors, checks, stages, pending = [], [], [], []
    reads, rejected, writes, cancellations = 0, 0, 0, 0
    for r in rows:
        frame, kind, pc = r[:3]
        if kind == "sram":
            require(r[3].to_bytes(8192, "big") == current, "SRAM snapshot mismatch")
            stages.append(sha(current))
        if kind == "service":
            _, _, _, a, y, op, index, cursor, choice, scratch, total, buf = r
            if pc == 0xC5ED74:
                slot = get_slot(current, index)
                require(y == 0x6002+index*SIZE and a == checksum(slot, index)
                        and scratch == members.hp(slot, 0), "Preview sum or location")
                checks.append([index, valid(slot, index)])
            if pc == 0xC5EE17:
                require(len(checks) == len(cursors)+1 and checks[-1] == [index, not (a & 255)],
                        "Slot validation")
                if not a & 255:
                    display = buf.to_bytes(18, "big")
                    require(display[:7]+display[8:] == preview(image, get_slot(current, index)),
                            "Preview fields")
                cursors.append(cursor)
            if pc == 0xC58236:
                cancellations += 1
            if pc == 0xC584F2:
                rejected += 1
            if pc == 0xC5ECF6:
                require(writing and op == 1 and cursor == index+1, "Unexpected save operation")
                pending.append(index)
            if pc == 0xC5EE1A:
                require(not writing and op == 0 and checks[-1] == [index, True] and
                        index == current[1] and cursor == index+1, "Unexpected restore")
                reads += 1
            if pc == 0xC5EF0A:
                require(y == SIZE and total == a == checksum(get_slot(current, index), index),
                        "Full load sum")
            if pc == 0xC5EE57:
                require(y == 0xAA5, "Save cursor")
        if kind == "work":
            work = r[3].to_bytes(3584, "big")
            if writing:
                payload = packed(work, r[4].to_bytes(5, "big"))
            else:
                verify_unpack(work, get_slot(initial, initial[1]))
        if kind == "buffer":
            slot = r[3].to_bytes(SIZE, "big")
            if writing:
                index = pending[writes]
                require(slot[2:] == payload, "Packed slot buffer")
                offset = 2+SIZE*index
                current[offset:offset+SIZE] = checksum(slot, index).to_bytes(2, "little")+payload
                current[1] = index
                writes += 1
            else:
                require(slot[2:] == get_slot(current, current[1])[2:], "Readback buffer")
    require(len(cursors) == len(checks) > 0 and stages[0] == sha(initial), "Missing slot inspection")
    if writing:
        require(pending == [0, 0, 1, 2] and writes == 4 and cancellations == 1 and len(stages) == 7
                and len(set(stages)) == 5 and stages[1] == stages[2] and stages[-1] == stages[-2]
                and all(valid(get_slot(current, i), i) for i in range(3)), "Save and overwrite sequence")
    else:
        require(len(stages) == 2 and current == initial, "Restart wrote SRAM")
        last = [r for r in rows if r[1] == "slot"][-1]
        if case in ("first", "second", "third"):
            require(reads == 1 and rejected == 0 and last[6:13] == (7, 145, 0x25F, 296, 112, 252, 2)
                    and last[14].to_bytes(8, "big") == get_slot(initial, initial[1])[248:256],
                    "Restored room, flags or name")
        elif case == "blank":
            require(reads == rejected == 0 and checks == [[2, False], [1, False], [0, False]],
                    "Blank media")
        else:
            require(not reads and rejected == 1 and checks[-1] == [initial[1], False]
                    and any(ok for _, ok in checks) and last[6:9] == (0, 0, 0), "Invalid slot accepted")
    return bytes(current), dict(previews=checks, loads=reads, rejected=rejected, saves=writes,
                                canceled=cancellations, snapshots=stages)


def signature(rows):
    """Compare all program outputs. Exclude power-on WRAM and two input scratch values."""
    contexts = {pc: (s[0].opcode, s[0].state) for pc, s in samples(rows).items()}
    data = []
    for row in rows:
        if row[1] == "cpu" or row[:2] == (0, "slot"):
            continue
        if row[1] == "work" and row[2] == 0xC5ECF6:
            work = bytearray(row[3].to_bytes(3584, "big"))
            require(work[0x30D] < 60, "Subsecond clock")
            work[0x30D] = 0
            row = (*row[:3], bytes(work), row[4])
        if row[1:3] == ("service", 0xC5ECCA):
            # DP38 on entry is overwritten with the preview's stored sum.
            row = (*row[:9], *row[10:])
        data.append(row)
    return contexts, data


def check(root, output, image, spans):
    folder = output/"persistence"
    folder.mkdir(exist_ok=True)
    report = folder/"report.json"
    report.unlink(missing_ok=True)
    coverage = Coverage(output, spans, image)
    signatures, results = {}, {}

    def run(case, data, state=None):
        trace = routes.replay(root, output, rom, side, "persistence", case, seed=state,
                              sram=data if state is None else None)
        rows, _ = routes.read(trace, case, 9880 if state is not None else 750)
        raw, evidence = inspect(rom, case, rows, data)
        if side == "original":
            signatures[case] = signature(rows)
            results[case] = dict(coverage=coverage.record(case, rows))
        else:
            require(signature(rows) == signatures.pop(case), f"Persistence replay differs in {case}")
        results[case][side] = evidence
        return raw

    for side, rom in (("original", image), ("rebuilt", (output/"rs3.sfc").read_bytes())):
        raw = run("write", BLANK, routes.room_state(root, output, rom, side))
        for case, data in readers(raw):
            run(case, data)
    totals = coverage.save(folder)
    report.write_text(json.dumps(dict(routes=results, totals=totals, runs=RUNS), indent=2, sort_keys=True)+"\n")
    print("PASS save, overwrite, cancellation, restart, restore and rejection", totals)
