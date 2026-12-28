"""Verify the two room light patterns at the actual animation phase.

The end-of-frame framebuffer can still display an earlier CGRAM state.
Check the hardware readings separately. Compare both recovered patterns
with existing whole-frame references. No pixel is masked or ignored.
"""
from .cartridge import require, sha

AREA = [3*(256*y+x) for y in range(91,98) for x in range(85,91)]


def colors(level):
    require(12 <= level <= 20, "Invalid light intensity")
    return ((level,max(0,level-16),0),(level+7,level-4,0),(level+10,level+9,level+3))


def convert(level):
    return tuple(bytes((v<<3)|(v>>2) for v in color) for color in colors(level))


def recolor(patch, source, dest):
    before = convert(source)
    require(len(patch) == 126, "Light bounds")
    cells = [patch[i:i+3] for i in range(0,len(patch),3)]
    require([cells.count(c) for c in before] == [12,1,2], "Unexpected light indices")
    lookup = dict(zip(before,convert(dest)))
    return b"".join(lookup.get(c,c) for c in cells)


def render(frame, patch):
    result = bytearray(frame)
    for i,p in enumerate(AREA):
        result[p:p+3] = patch[3*i:3*i+3]
    return sha(result)


def verify(rows, frame, last, pins):
    require(len(frame) == 256*239*3 and [r[0] for r in rows] == list(range(last-37,last)),
            "Missing room observations")
    history, patterns = [], {}
    for t,_,a,b,c,value in rows:
        k = a & 31
        require((a,b,c) == tuple(r+(g<<5)+(v<<10) for r,g,v in colors(k)),
                f"Room CGRAM discrepancy at {t}")
        if history:
            require(abs(history[-1]-k) <= 1, f"Skipped CGRAM level at {t}")
        history.append(k)
        patch = value.to_bytes(126,"big")
        shown = max(patch[0],patch[3])>>3
        if len(history) >= 6:
            require(shown in history[-6:], f"Stale room palette at {t}")
        normalized = recolor(patch,shown,16)
        patterns.setdefault(normalized, set()).add(shown)
    require(patch == b"".join(frame[p:p+3] for p in AREA), "Field screenshot differs from observation")
    require(len(patterns)==2 and len(set(history))>=6, "Incomplete light animation")
    # Reproduce all previously accepted field frames from observed poses
    # at their original brightness. Require coverage of both poses.
    marks = [(18,pins["navigation"]["field"][0]),(17,pins["navigation"]["field"][1]),
             (16,pins["sale"]["field"][0]),(14,pins["inventory"]["field"][0])]
    require({h for _,h in marks} == {h for route in pins.values() for h in route["field"]},
            "Unreviewed reference frame")
    matched = set()
    for intensity,digest in marks:
        hits = [tile for tile in patterns if render(frame,recolor(tile,16,intensity)) == digest]
        require(len(hits)==1, "Room pattern or field background changed")
        matched.add(hits[0])
    require(len(matched)==2, "Unexpected extra room pattern")
    return dict(levels=history, references=len(marks), displayed=shown)
