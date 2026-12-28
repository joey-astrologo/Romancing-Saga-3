"""Bank accounting, static evidence, observed English accesses and packing probes."""
from collections import Counter, defaultdict
import json
from pathlib import Path

from english import layout
from tools import cartridge, survey
from tools.integration import line
from tools.resources import discovery, layouts, maps, packing
from tools.review.exchange import PLACES
from . import OUT, checked, require, write
from .stress import WINDOWS

B = 65536
S = layout.SIZE
FRAMES = dict(room=8100, forest=9480, court=12000)
COLUMNS = ["stock", "mirror", "replica", "padding", "owned"]


def owners(image, stock, rows):
    banks = [Counter() for _ in range(128)]
    categories = bytearray(len(image))
    cursor = 0
    for a, b, name, kind, src, digest in rows:
        require(cursor == a < b <= len(image) and cartridge.sha(image[a:b]) == digest, "Bad English span")
        label = "owned"
        if kind == "shared":
            label = "stock" if a < S else "mirror"
            require(name == label and src == a % S and stock[src:src+b-a] == image[a:b], "Stale shared bytes")
        if kind == "replica":
            require(src == a-S and image[src:src+b-a] == image[a:b], "Stale replica")
            label = kind
        if kind == "padding":
            label = kind
        categories[a:b] = bytes([COLUMNS.index(label)]) * (b-a)
        while cursor < b:
            bank = cursor // B
            stop = min((bank+1)*B, b)
            banks[bank][label] += stop-cursor
            cursor = stop
    require(cursor == len(image) and all(sum(v.values()) == B for v in banks), "Incomplete bank partition")
    return banks, categories


def inspect(trace, route):
    """Physical filter callbacks report CPU bus addresses in Mesen."""
    touched = defaultdict(set)
    amounts, displays, edges = Counter(), Counter(), []
    channels = Counter()
    last = trace.splitlines()
    require(last[-1] == f"DONE {FRAMES[route]} {route}", "Short survey")
    place, x, y, ids, _ = PLACES[route]
    require(last[-2].startswith(f"end {FRAMES[route]} ") and
            [int(n,16) for n in last[-2].split()[2:]] == [ids[0], len(ids), place, x, y, 0], "Route diverged")
    for row in last[:-2]:
        op, frame, *nums = row.split()
        values = [int(v,16) for v in nums]
        if op == "edge":
            edges.append([int(frame), *values])
            continue
        if op in ("exec", "read"):
            p = layout.physical(values[0])
            require(p >= S, "Non-expansion callback")
            touched[op].add(p)
            continue
        require(op == "dma", "Unexpected log entry")
        scan, clock, ch, control, dest, addr, length = values
        length = length or 65536
        if 225 <= scan < 262:
            amounts[int(frame)] += length
            channels[ch] += 1
            displays[dest] += length
        if control & 128 or addr >> 16 >= 0x7e:
            continue
        step = 0 if control & 8 else -1 if control & 16 else 1
        bank = addr & 0xff0000
        for i in range(length if step else 1):
            lo = (addr + step*i) & 65535
            if bank & S or lo >= 32768:
                touched["dma"].add(layout.physical(bank + lo))
    require(0x40ff00 in touched["exec"] and 0x40ffea in touched["read"] and amounts, "Probe control")
    values = sorted(amounts.values())
    stats = dict(frames=FRAMES[route], traffic_frames=len(values), median=values[len(values)//2],
                 p95=values[len(values)*95//100], peak=max(values), over6000=sum(x>6000 for x in values),
                 bbus=dict(displays), channels=dict(channels), edge=edges,
                 unique={k:len(v) for k,v in touched.items()})
    return touched, stats


def observations(image):
    script = (OUT/"probe.lua").resolve()
    script.parent.mkdir(exist_ok=True, parents=True)
    script.write_bytes(Path("tests/mesen/routes.lua").read_bytes()+b"\n"+Path("research/bus.lua").read_bytes())
    union, routes = defaultdict(set), {}
    for route in FRAMES:
        trace = survey._capture(image, script, OUT/"trace"/route, scenario=route, timeout=300)
        hits, routes[route] = inspect(trace, route)
        for k, v in hits.items():
            union[k].update(v)
    return union, routes


def static(stock, image, spans):
    refs, _ = survey.reviewed(Path("build"), spans)
    bases, index = discovery.index(stock, spans, refs)
    index["bases"] = bases
    targets, indexed = defaultdict(list), defaultdict(list)
    for p, n in refs.items():
        if n != 4 or stock[p:p+n] != image[p:p+n]:
            continue
        ins = line(stock, p, n)
        if ins.mode not in ("long", "longx"):
            continue
        try:
            base = layout.physical(ins.value)
        except ValueError:
            continue
        if base >= S:
            targets[base].append(p)
        if ins.mode == "longx":
            for a, b in WINDOWS:
                if ins.value < b and ins.value+65535 >= a:
                    indexed[a].append(p)
    return targets, indexed, index


def packing_test(stock, image, ledger):
    examples = {}
    for a, b, name, kind, *_ in ledger:
        if name in ("PartyFull", "CaptainGlyphs") or kind == "help" and b-a > 20000:
            raw = image[a:b]
            data = packing.pack_lz(raw)
            require(packing.read_lz(packing.Reader(data))[0] == raw, "Packing changed a byte")
            tiles = [raw[i:i+16] for i in range(0, len(raw), 16)]
            examples[name] = dict(raw=len(raw), lz=len(data), dictionary=16*len(set(tiles))+2*len(tiles))
    rooms = json.loads((OUT/"rooms.json").read_text())
    dims = Counter(tuple(v["size"]) for k, v in rooms.items() if k.startswith("d40"))
    plans = defaultdict(list)
    desc = list(maps.extract(stock))
    layers = {u.start:u for u in layouts.extract(stock, desc)}
    for d in desc:
        fields = d.fields["map"]
        plane = layers[fields["primary"]-0xc00000].fields
        dim = (plane["width"], plane["height"])
        if dim not in dims:
            continue
        objects = [d] + [layers[p] for _, p, patch in maps.sources(fields) if not patch]
        for unit in objects:
            require(unit.pack(unit.fields) == stock[unit.start:unit.end], "Bad room round trip")
        plans[dim].append(sum(unit.end-unit.start for unit in objects))
    projections = {}
    for dim, n in sorted(dims.items()):
        sizes = sorted(plans[dim])
        projections["x".join(map(str,dim))] = dict(n=n, samples=len(sizes),
            median=sizes[len(sizes)//2] if sizes else None, p90=sizes[len(sizes)*9//10] if sizes else None)
    return dict(glyphs=examples, rooms=projections)


def main():
    source = checked("build/english/english/rs3.sfc")
    stock = checked("build/rs3.sfc").read_bytes()
    image = source.read_bytes()
    layout.validate(image, stock)
    ledger = json.loads(source.with_name("manifest.json").read_text())["ledger"]
    spans = cartridge.ledger(Path("analysis/ownership.json"))
    banks, kinds = owners(image, stock, ledger)
    jp = [Counter() for _ in range(64)]
    for span in spans:
        jp[span.start//B][span.kind] += span.size
    targets, indexed, index = static(stock, image, spans)
    seen, routes = observations(image)
    hits = set.union(*seen.values())
    evidence = hits | set(targets)
    classes = Counter()
    for pos in evidence:
        classes[COLUMNS[kinds[pos]]] += 1
    for p in hits:
        banks[p//B]["seen"] += 1
    for p in targets:
        banks[p//B]["base"] += 1
    capacities, candidates = Counter(), []
    for a,b,owner,*_ in ledger:
        if owner != "mirror":
            continue
        start = a
        for pos in range(a,b):
            if pos >= 0x7e0000 and pos % B < 32768:
                use = "hidden"
            elif 0x430000 <= pos < 0x436000:
                use = "dictionary"
            elif 0x40ff00 <= pos < 0x40ff0d or pos in evidence:
                use = "protect"
            elif pos % B >= 32768:
                use = "alias"
            elif pos >= 0x700000:
                use = "mapper"
            else:
                use = "screen"
            capacities[use] += 1
            banks[pos//B][use] += 1
            if use != "screen":
                if pos > start:
                    candidates.append([start,pos])
                start = pos+1
        if b > start:
            candidates.append([start,b])
    counts = Counter()
    for a,b in candidates:
        counts[a//B] = max(counts[a//B], b-a)
    for k,n in counts.items():
        banks[k]["largest"] = n
    experiments = {}
    for a,b in WINDOWS:
        # Raw byte matches include pixels, data and instruction boundaries.
        high = a//B
        sites = [i-2 for i, v in enumerate(image) if i >= 2 and v == high
                 and a % B <= int.from_bytes(image[i-2:i],"little") < b % B]
        experiments[f"{a:06X}"] = dict(size=b-a, literals=sites, indexed=indexed[a],
            seen=sum(a <= p < b for p in hits), bases=sum(a <= p < b for p in targets))
    summary = dict(capacities=capacities, referenced=classes, ranges=len(candidates),
                   largest=max(counts.values()), routes=routes, indexed_sites=sum(map(len,indexed.values())),
                   evidence={k:len(v) for k,v in index.items()}, packing=packing_test(stock,image,ledger))
    write("space", summary)
    write("banks", dict(japanese=jp, english=banks, experiments=experiments, screened=candidates,
                        static=targets, accesses={k:sorted(v) for k,v in seen.items()}))
    print(summary)


if __name__ == "__main__":
    main()
