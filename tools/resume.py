"""Validate FE interrupt redirection and the actual return into interrupted code."""
from collections import Counter

from .cartridge import physical, require
from .flow import State, length
from .opcodes import OPS


def check(rows, image, refs):
    events = [row for row in rows if row[1] in ("resume", "land")]
    require(events and len(events) % 5 == 0, "Incomplete combat interrupt")
    histogram = Counter()
    for i in range(0, len(events), 5):
        group = events[i:i+5]
        require([r[1] for r in group] == ["resume"]*4+["land"], "FE redirect sequence")
        enter, rti, trampoline, jump, first = (r[2:] for r in group)
        require(all(len(s) == 11 for s in (enter, rti, trampoline, jump)) and len(first) == 9
                and [enter[0], rti[0], trampoline[0], jump[0]] ==
                [0xFEA032, 0xFEA0B1, 0xFEB859, 0xFEB884], "FE redirect sites")
        pc, op, sp, ps = first[:4]
        require(enter[3] == rti[4] == trampoline[4] == jump[4] == pc and rti[3] == trampoline[0],
                "FE interrupted pointer or trampoline")
        require(enter[1] == rti[1] and enter[1]+4 == trampoline[1] == jump[1] == sp
                and enter[2] == rti[2] == trampoline[5] == jump[5] == ps,
                "FE interrupt frame or status")
        require(enter[6:] == rti[6:] == trampoline[6:] == jump[6:] == first[4:],
                "FE foreground registers")
        p = physical(pc)
        state = State(0, (ps >> 5) & 1, (ps >> 4) & 1)
        require(image[p] == op and p in refs and refs[p] == length(OPS[op].partition(" ")[2], state),
                "FE resume address or width")
        histogram[f"{pc:06X}"] += 1
    return dict(count=len(events)//5, destinations=dict(histogram))
