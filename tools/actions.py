"""Action packet lifecycle and scheduler evidence. Controller-only Julian replay."""
from collections import Counter
import json
from typing import NamedTuple
from .cartridge import require
from .frontier import table
from .survey import capture


class Row(NamedTuple):
    frame: int
    pc: int
    a: int
    x: int
    y: int
    sp: int
    ps: int
    used: int
    word: int
    meta: int
    active: int
    event: int
    depth: int
    argument: int
    cursor: int


def resolve(word, primary, extended):
    """Reject overrun for analysis. The second dispatcher itself has no bound check."""
    op, sub = word & 255, word >> 8
    require(0 <= word <= 65535 and op < len(primary), "Out of range action")
    if op == 0x17:
        require(sub < len(extended), "Out of range subcommand")
        return primary[op], extended[sub]
    return primary[op], None


def packets(trace, image):
    primary = table(image, 0xC0B06B, 32)
    extended = table(image, 0xC0B0AB, 132)
    lines = trace.splitlines()
    require(lines and lines[-1].startswith("DONE ") and
            1200 <= int(lines[-1].split()[1]) < 1600, "Incomplete action survey")
    rows = []
    for line in lines[:-1]:
        f, *data = line.split()
        require(len(data) == 14, "Malformed action row")
        rows.append(Row(int(f), *(int(v, 16) for v in data)))
    pos = 0
    def take(pc):
        nonlocal pos
        require(pos < len(rows) and rows[pos].pc == pc, f"Expected {pc:06X} at action sample {pos}")
        pos += 1
        return rows[pos-1]
    events, actions = [], []
    while pos < len(rows) and rows[pos].pc == 0xC0AF91:
        entry, ret = take(0xC0AF91), take(0xC0B012)
        require(entry.y == 65535 and entry.used == 0 and entry.word & 255 == 255 and
                entry.sp == ret.sp and entry.x == ret.x and (entry.ps | ret.ps) & 0x30 == 0 and
                ret.used == 2 and ret.word == entry.a and ret.meta == 255, "Unexpected packet")
        jump = take(0xC0B05D)
        cmd, arg = entry.a & 255, entry.a >> 8
        target, sub = resolve(entry.a, primary, extended)
        require(jump.word == ret.word and jump.x == cmd*2 and jump.y == 0 and
                jump.ps & 0x30 == 0x20, "Wrong action index")
        handler = take(target)
        require(jump[2:] == handler[2:], "Handler changed before entry")
        if sub:
            dispatch = take(0xC0B1C2)
            require(dispatch.x == arg*2 and dispatch.sp == jump.sp and dispatch.word == jump.word,
                    "Wrong extended action index")
        if target == 0xC0B847:
            push, select = take(0xC01B22), take(0xC01B4C)
            event = cmd*256+arg
            require(push.argument == select.argument == event and push.sp+2 == jump.sp and
                    select.depth == push.depth+int(bool(push.active)), "Wrong event push")
            events.append(event)
        # Two handlers pull the index themselves, then JSR into the compactor.
        nested = cmd == 0x11 or (cmd, arg) == (0x17, 0x22)
        if not nested:
            remove = take(0xC0B02F)
            require(remove.sp == jump.sp and remove.word == jump.word, "Lost saved queue offset")
        done = take(0xC0B04C)
        require(done.used == 0 and done.word & 255 == 255 and
                done.sp == jump.sp+(0 if nested else 2), "Packet not retired")
        actions.append(dict(frame=entry.frame, command=f"{cmd:02X}", argument=f"{arg:02X}",
                            handler=f"{target:06X}", extended=f"{sub:06X}" if sub else None,
                            event=f"{done.event:03X}", depth=done.depth, nested=nested))
    end = take(0xC026C9)
    require(len(rows) == pos and events == [0x800, 0x846] and
            (end.event, end.depth, end.cursor) == (0x846, 1, 0x1440), "Unexpected VM handoff")
    require(Counter((a["command"], a["argument"]) for a in actions) ==
            {("08","00"): 1, ("08","46"): 1, ("11","03"): 1, ("17","20"): 5, ("17","22"): 1,
             ("17","26"): 12, ("17","27"): 7, ("17","2E"): 4}, "Unexpected action mix")
    return actions


def check(root, output, image, refresh=False):
    folder = output/"actions"
    out = folder/"report.json"
    out.unlink(missing_ok=True)
    results = {}
    for name, rom in (("original", image), ("rebuilt", (output/"rs3.sfc").read_bytes())):
        trace = capture(rom, root/"tests/mesen/actions.lua", folder/name, refresh, True)
        results[name] = packets(trace, rom)
    def normalized(rows):
        return [{k: v for k, v in row.items() if k != "frame"} for row in rows]
    require(normalized(results["original"]) == normalized(results["rebuilt"]),
            "Action sequences differ")
    out.write_text(json.dumps(results, sort_keys=True, indent=2)+"\n")
    print("PASS 32 queued packets, 29 subcommands, nested 800 to 846")
