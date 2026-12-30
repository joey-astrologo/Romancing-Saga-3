"""Estimate future bank fragmentation separately from the actual walking trial."""
from collections import Counter
import json

import numpy as np

from english.layout import HEADERS
from research import require
from tools import field_maps
from . import board, ground, walking, OUTPUT, ROOMS
from .field import probe
from .ground import IDS


def future():
    """Inventory actual packed blocks. Include exact serialized terrain and flags
    for numbered actions. No invented sizes for event code or actors.
    """
    blocks = []
    used = set()
    common = (OUTPUT/"common.rle").read_bytes()
    for name in ROOMS:
        folder = OUTPUT/name
        nav = json.loads((folder/"room.json").read_text())["navigation"]
        if name.startswith("d40ev"):
            revised = folder/"revised"
            blocks.extend(("memory",p.stat().st_size) for p in
                          [*sorted(revised.glob("plane*.layout")),revised/"edges.bin"]
                          if p.stat().st_size)
            pages = (revised/"pages.rle").read_bytes()
            blocks.append(("palette",224))
        else:
            grid = np.fromfile(folder/"terrain.u16","<u2").reshape(nav["grid"][::-1]).astype("u1")
            actions = [p["xy"] for p in nav["triggers"] if "ordinal" in p]
            blocks.append(("terrain",len(ground.cells(grid,actions))))
            if name in ("d40in1","d40in22"):
                pages = (folder/"pages.rle").read_bytes()
                blocks.extend([("layout",(folder/"plane.layout").stat().st_size),("palette",224)])
            else:
                words = (folder/"shared.layout").read_bytes()
                blocks.append(("layout",len(words)))
                used.update((board.verify.layout(words)&1023).flat)
                pages = common+(folder/"fifth.rle").read_bytes()
                if name!="d40in2":
                    blocks.append(("page",len(pages)-len(common)))
                    continue
                blocks.append(("palette",224))
        blocks.extend(("page",len(blob)) for blob,_ in board.pages(pages))
    return blocks,sorted(set(range(512))-used)


def plan(spans,blocks):
    """Largest first. Reject a fragmented allocation even when nominal totals fit."""
    sizes,short = Counter(),Counter()
    placed = []
    for label,n in sorted(blocks,key=lambda kv:-kv[1]):
        sizes[label] += n
        try:
            start = walking.reserve(spans,n)
        except ValueError:
            short[label] += n
        else:
            placed.append((start,n,label))
    return dict(total=sum(sizes.values()),sizes=dict(sizes),unplaced=dict(short),
                count=len(blocks),placed=placed)


def report(ext,raw,writes,slots):
    stock = probe.image()
    reverted = bytearray(raw)
    for a,b,label in writes:
        reverted[a:b] = stock[a:b]
    for h in HEADERS:
        reverted[h+44:h+48] = stock[h+44:h+48]
    require(reverted==stock,"Unlisted change in the cartridge")
    words,records,bad = field_maps.scan(raw)
    require(not bad and (len(words),len(records))==(896,662),"Original map registry changed")
    ledger = json.loads((probe.OUT/"manifest.json").read_text())["ledger"]
    spans = [r for r in board.mirrors(stock,ledger) if r[0]>>16 not in (0x44,0x4d)]
    budget = sum(b-a for a,b in spans)
    blocks,unused = future()
    return dict(original_slots=len(words),original_records=len(records),
                last_alias=[i for i,v in enumerate(words) if v==words[-1]],
                proposed=IDS, trial_rooms=sorted(ext.records), trial=probe.sha(raw), stock=probe.sha(stock),
                writes=writes, directory=ext.index, code=ext.routine, shared_slots=slots,
                deduplicated=ext.savings, common_free_all=unused,
                originals=sum(b-a for a,b,_ in writes if a<0x400000),
                expansion=sum(b-a for a,b,_ in writes if a>=0x400000),
                guards=2*walking.GUARD*sum(a>=0x400000 for a,_,_ in writes),
                candidates=budget,spans=len(spans),split=split_model(spans,blocks),forecast=plan(spans,blocks))


def split_model(spans, blocks):
    """What if the reader could follow a length and long successor at each break?
    Keep two guard bytes on each side and charge even the last block a header.
    No such reader is linked by the experiment.
    """
    sizes = [b-a for a,b in spans]
    cost = 5 + 2*walking.GUARD
    links = []
    for _,length in sorted(blocks,key=lambda r:-r[1]):
        before = length
        parts = 0
        while length:
            fit = min((s for s in sizes if s>=length+cost),default=max(sizes,default=0))
            if fit<=cost:
                return dict(fits=False)
            i = sizes.index(fit)
            take = min(length,fit-cost)
            sizes[i] -= take+cost
            length -= take
            parts += 1
        links.append((before,parts))
    count = sum(n for _,n in links)
    return dict(fits=True,pieces=count,overhead=count*cost,largest_chain=max(n for _,n in links),
                raw_remaining=sum(sizes),largest_remaining=max(sizes),
                usable_remaining=sum(max(0,s-cost) for s in sizes))
