"""Compare the published private snapshots in inventory order.

'Last transition' is observational. A later writer can emit an identical
byte. Use the producer traces for actual assignment and supersession.
"""
from collections import Counter
import json
from pathlib import Path
import re

from tools.cartridge import fixture, require, sha, SIZE
from tools.review.census import split

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "build/phase7"
REFERENCE = OUT / "ref"
BB = "decd9d7fafe669a68df0338cb7ce60dd8381516642a06942067a2609ad2b506d"


def read(path):
    return json.loads(path.read_text(encoding="utf-8"))


def emit(path, obj):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(obj, sort_keys=True, separators=(",", ":")) + "\n")


def literal_ips(stock, patch, size):
    """Read only the ordered literal records produced by the two local exporters."""
    require(patch[:5] == b'PATCH' and patch[-3:] == b'EOF', "IPS envelope")
    cursor, previous = 5, 0
    result = bytearray(stock)
    limit = len(patch)-3
    while cursor < limit:
        require(cursor+5 <= limit, "Truncated IPS header")
        pos = int.from_bytes(patch[cursor:cursor+3], "big")
        n = int.from_bytes(patch[cursor+3:cursor+5], "big")
        cursor += 5
        require(previous <= pos <= len(result) and pos != 0x454f46 and n > 0
                and pos+n <= size and cursor+n <= limit, f"Unsafe IPS extent at {pos:X}")
        result[pos:pos+n] = patch[cursor:cursor+n]
        previous = pos+n
        cursor += n
    require(len(result) == size, "Missing IPS extension")
    return bytes(result)


def snapshot(folder, row, jp):
    name = row["name"]
    cart = (folder/f"RS3-English-{name}.sfc").read_bytes()
    patch = (folder/f"RS3-JP-v1.1-to-English-{name}.ips").read_bytes()
    require(len(cart) in (SIZE, 2*SIZE) and sha(cart) == row["sha256"], "Release "+name)
    require(literal_ips(jp, patch, len(cart)) == cart, "IPS delta "+name)
    return cart, sha(patch)


def transitions(rows, jp, folder):
    """Compact last-value lineage. Seed the expansion with its pre-expansion mirror."""
    require(len(rows) < 256, "Widen transition IDs")
    previous = jp
    tags = bytearray(SIZE)
    series = []
    for index, row in enumerate(rows, 1):
        image, patch = snapshot(folder, row, jp)
        if len(previous) < len(image):
            previous *= 2
            tags *= 2
        require(len(previous) == len(image), "Unexpected contraction")
        diff = (int.from_bytes(previous,"little") ^ int.from_bytes(image,"little")).to_bytes(len(image),"little")
        n, changed = 0, 0
        for part in re.finditer(rb'[^\x00]+',diff):
            a,b = part.span()
            tags[a:b] = bytes([index])*(b-a)
            n += 1
            changed += b-a
        series.append(dict(**row, ips=patch, size=len(image), changed=changed, runs=n))
        previous = image
    require(sha(previous) == BB and len(tags) == 2*SIZE, "Missing Blackberry")
    return previous, bytes(tags), series


def classify(jp, cart, tags, series):
    owners = list(split(read(ROOT/"analysis/ownership.json")))
    rules = {int(pc.replace(":",""),16)-0xc00000:(n,kind) for pc,n,kind,*rest
             in read(ROOT/"analysis/dispositions.json")["intervals"]}
    counts = Counter()
    spans, last, reverted = [],Counter(),Counter()
    for half in (0, SIZE):
        for start, end, row in owners:
            kind = row["kind"]
            if kind == "opaque":
                require(rules[start][0]==end-start, "Disposition extent")
            changed = []
            for p in range(start+half, end+half):
                tag = tags[p]
                if jp[p-half] == cart[p]:
                    if tag:
                        reverted[tag]+=1
                    continue
                require(tag>0, "Missing transition")
                last[tag]+=1
                if changed and changed[-1][1] == p and changed[-1][2] == tag:
                    changed[-1][1] += 1
                else:
                    changed.append([p,p+1,tag])
            if not changed:
                continue
            size = sum(b-a for a,b,_ in changed)
            group = "expanded" if half else kind
            counts[group]+=size
            spans.append(dict(start=start+half,end=end+half,mirror=bool(half),changed=size,
                              kind=kind,source=row.get("source"),owner=row.get("name"),
                              rule=rules[start][1] if kind=="opaque" else None, runs=changed))
    for i, row in enumerate(series,1):
        row.update(last=last[i], restored=reverted[i])
    require(sum(counts.values())==sum(last.values()) and counts["cpu"]==2517
            and sum(counts.values())-counts["expanded"]==150433, "Original delta")
    return dict(releases=series,counts=dict(counts),ranges=spans)


def audit():
    rows=read(ROOT/"translation/history.json")
    jp = fixture()
    cart,tags,series=transitions(rows,jp,REFERENCE/"build/latest-build")
    result=classify(jp,cart,tags,series)
    emit(OUT/"history.json",result)
    print("Verified",len(series),"ROM/IPS pairs",result["counts"])


if __name__=="__main__":
    audit()
