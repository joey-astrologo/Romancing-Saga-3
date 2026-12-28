"""Index reviewed access sites and propose leads without granting ownership."""
from bisect import bisect_right
from collections import Counter, defaultdict
import json
import re

from ..cartridge import BANK, BASE, SHA256, SIZE, physical, require, sha
from ..integration import line
from ..reconcile import COPIES
from ..survey import reviewed

# Named entries to revisit as a group. Names are checked against the ledger.
LOADERS = {
    "5B": "UnpackSharedStream UnpackFourPlanes UnpackFourPlanesLong UnpackScenePlanes "
          "DecodeArmyFourPlanes DecodeArmyTwoPlanes",
    "5C": "DecodeMenuGlyph DrawEventGlyph BuildGlyphPlanes DrawBattleGlyph RasterArmyGlyph PaintTradeGlyph",
    "5D": "LocateEffectPage DecodeEffectTile DecodePartyPoseTile BuildEnemyPicture DecodePictureTile QueueSpritePose",
    "5E": "LoadFieldColorSet LoadFieldTextTiles PrepareEffectPlane",
    "5F": "LoadFieldMap DecodeFieldLayout DecodeFieldFlags DecodeFieldTerrain",
    "5K": "UnpackTradeReportMap",
    "5L": "LocateStaffGlyph",
    "5M": "UploadApuSlot",
}
MEMORY = set("abs absx absy long longx ptr ptry pre post dpi dp dpx dpy sr sry move".split())
INDIRECT = set("ptr ptry pre post dpi sry".split())
MODIFY = set("asl lsr rol ror inc dec trb tsb".split())


def addr(p):
    return f"{BASE+p:06X}"


def rom_offset(bus):
    try:
        return physical(bus)
    except ValueError:
        return None


def access(ins):
    if ins.op in ("jsr", "jsl", "jml", "jmp") or ins.mode not in MEMORY:
        return None
    if ins.mode == "move":
        return "copy"
    if ins.op.startswith("st"):
        return "write"
    return "modify" if ins.op in MODIFY else "read"


def index(image, spans, refs):
    """Keep operand bases. DBR, D, index and width are context-dependent."""
    starts = [s.start for s in spans]
    owner = lambda p: spans[bisect_right(starts, p)-1]
    bases, sites, calls, dma, indirect, copies = defaultdict(list), {}, defaultdict(list), [], [], {}
    for p, n in sorted(refs.items()):
        section = owner(p)
        require(section.kind == "cpu" and p+n <= section.end, f"Outside native owner {addr(p)}")
        ins = line(image, p, n)
        if ins.op in ("jsl", "jsr", "jmp", "jml") and ins.mode in ("abs", "long"):
            dest = rom_offset(ins.target)
            if dest is not None:
                calls[addr(dest)].append(addr(p))
        kind = access(ins)
        if not kind:
            continue
        pc, v = addr(p), ins.value
        sites[pc] = [section.name, kind, ins.op, ins.mode, f"{v:0{(n-1)*2}X}"]
        if ins.mode in INDIRECT:
            indirect.append(pc)
        elif kind == "copy":
            entry = dict(source_bank=v >> 8, destination_bank=v & 255)
            if ins.pc in COPIES:
                bank, use = COPIES[ins.pc]
                require(bank == v >> 8 and v & 255 == 0x7E, f"Changed WRAM copy at {pc}")
                entry["use"] = use
            copies[pc] = entry
        elif ins.mode.startswith(("abs", "long")):
            q = rom_offset(v) if ins.mode.startswith("long") else None
            if q is not None:
                bases[q].append(pc)
            elif not v & 0x400000 and (v & 65535 in (0x420B, 0x420C) or 0x4300 <= v & 65535 < 0x4380):
                dma.append(pc)
    return bases, dict(access=sites, indirect=indirect, copies=copies, dma_registers=dma, transfers=calls)


def sequences(image, start, end, width):
    """Maximal monotone runs with aliases, little endian and at least six distinct changes."""
    limit = end-width+1
    for k in range(width):
        first, changes, last = None, 0, -1
        for p in range(start+k, limit+width, width):
            valid = p < limit
            if valid:
                value = image[p] | image[p+1] << 8
                if width == 3:
                    value |= image[p+2] << 16
                    valid = BASE <= value < 0xFFFFFF
            if not valid or first is None or not 0 <= value-last <= 0x8000:
                if changes >= 6:
                    yield first, p, changes
                first, changes = (p if valid else None), 0
            elif value != last:
                changes += 1
            if valid:
                last = value


def candidates(image, span, anchors):
    """Do not infer the size of the final record or resolve word offsets."""
    for width in (2, 3):
        for start, end, changes in sequences(image, span.start, span.end, width):
            roots = [addr(p) for p in range(start, min(end, start+width*2)) if p in anchors]
            if not roots and (width == 2 or changes < 10):
                continue
            yield dict(start=addr(start), count=(end-start)//width, width=width, roots=roots,
                       evidence="monotone", confidence="candidate")


def inventory(image, spans, bases):
    rows, queue = [], []
    cursor = 0
    anchors = sorted(bases)
    for s in spans:
        require(cursor == s.start < s.end <= len(image) and cursor//BANK == (s.end-1)//BANK,
                f"Bad discovery coverage at {addr(cursor)}")
        cursor = s.end
        if s.kind != "opaque":
            continue
        data = image[s.start:s.end]
        refs = anchors[bisect_right(anchors, s.start-1):bisect_right(anchors, s.end-1)]
        runs = [[addr(s.start+m.start()), len(m[0])] for m in re.finditer(rb"(.)\1{31,}", data, re.S)]
        dirs = list(candidates(image, s, bases))
        priority = (0 if refs and dirs else 1 if refs else 2 if dirs else 3)
        why = ("bound reader and test directory", "derive index range and record stride",
               "find indirect reader before using apparent directory",
               "trace indirect selection and compare adjacent owners")[priority]
        rows.append(dict(start=addr(s.start), size=s.size, digest=sha(data),
                         confidence="unresolved", bases={addr(q): bases[q] for q in refs},
                         repeated=runs, candidates=dirs))
        queue.append(dict(start=addr(s.start), size=s.size, priority=priority, next=why))
    require(cursor == len(image), "Incomplete discovery coverage")
    queue.sort(key=lambda row: (row["priority"], -row["size"], row["start"]))
    return rows, queue


def loaders(spans, xrefs):
    owners = {s.name:s for s in spans if s.kind == "cpu"}
    return {name:dict(step=step, source=owners[name].source, pc=addr(owners[name].start),
                      callers=xrefs["transfers"].get(addr(owners[name].start), []))
            for step, names in LOADERS.items() for name in names.split()}


def dma_sources(pair):
    """Join the Julian route by transfer order. Keep WRAM separate from ROM."""
    a, b = (pair[k]["dma"] for k in ("original", "rebuilt"))
    require(a and len(a) == len(b), "Missing DMA traffic")
    fields = ("source", "fixed", "size", "channel", "target", "mode", "address", "pc_after")
    transfers = Counter()
    for left, right in zip(a, b):
        key = tuple(left[k] for k in fields)
        require(key == tuple(right[k] for k in fields), "Different DMA selection")
        transfers[key] += 1
    for key, count in sorted(transfers.items()):
        row = dict(zip(fields, key))
        p = rom_offset(int(row["source"], 16))
        row.update(count=count, rom=addr(p) if p is not None else None)
        yield row


def check(root, output, image, spans):
    require(sha(image) == SHA256 and (output/"rs3.sfc").read_bytes() == image, "Stale resource input")
    refs, _ = reviewed(output, spans)
    require(sum(refs.values()) == sum(s.size for s in spans if s.kind == "cpu"), "Incomplete CPU listing")
    bases, xrefs = index(image, spans, refs)
    gaps, queue = inventory(image, spans, bases)
    banks = {}
    for b in range(64):
        counts = Counter()
        for span in spans:
            if span.start//BANK == b:
                counts[span.kind] += span.size
        require(sum(counts.values()) == BANK, "Incomplete resource bank")
        banks[f"{b+192:02X}"] = counts
    observed = list(dma_sources(json.loads((output/"interrupts/report.json").read_text())))
    index_data = dict(julian_dma=observed, rom=SHA256, ledger=sha((root/"analysis/ownership.json").read_bytes()),
                      banks=banks, loaders=loaders(spans, xrefs), gaps=gaps)
    folder = output/"resources"
    folder.mkdir(exist_ok=True)
    for name, data in (("inventory", index_data), ("references", dict(xrefs, bases={addr(p): v for p,v in bases.items()})),
                       ("queue", queue)):
        (folder/f"{name}.json").write_text(json.dumps(data, sort_keys=True, separators=(",", ":"))+"\n")
    print(f"PASS {len(banks)} banks, {len(gaps)} opaque intervals, {len(xrefs['access'])} access sites, "
          f"{sum(len(g['candidates']) for g in gaps)} directory leads")
