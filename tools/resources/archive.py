"""Typed private products. Only exact, disjoint, reader-backed units may own bytes."""
from collections import Counter
from dataclasses import dataclass
import json
from pathlib import Path
from typing import Callable

from .replicas import copy_products
from ..cartridge import BANK, SIZE, SHA256, bus, require, sha


@dataclass(frozen=True)
class Unit:
    family: str
    slot: int
    start: int
    end: int
    fields: dict
    encode: Callable
    readers: tuple
    step: str

    @property
    def key(self):
        return f"{self.family}/{self.slot:04X}"

    def pack(self, fields):
        require(type(fields) is dict and fields.keys() == self.fields.keys(), f"Schema change at {self.key}")
        data = self.encode(fields)
        require(type(data) is bytes and len(data) == self.end-self.start, f"Resized {self.key}")
        return data


def units(image):
    from . import actors, background, colors, font, streams, text, pictures, timed
    yield from streams.extract(image)
    yield from font.extract(image)
    yield from text.extract(image)
    yield from pictures.extract(image)
    yield from actors.extract(image)
    yield from background.extract(image)
    yield from colors.extract(image)
    yield from timed.extract(image)
    from . import blocks, layouts, maps, tasks, world
    descriptors = list(maps.extract(image))
    yield from descriptors
    yield from layouts.extract(image,descriptors)
    yield from blocks.extract(image)
    yield from tasks.extract(image)
    yield from world.extract(image)
    from . import actions, encounters, enemies
    yield from enemies.extract(image)
    yield from encounters.extract(image)
    yield from actions.extract(image)
    from . import gear, party, skills, story
    yield from gear.extract(image)
    yield from skills.extract(image)
    yield from party.extract(image)
    yield from story.extract(image)
    from . import army, market
    yield from army.extract(image)
    yield from market.extract(image)
    from . import captions, cinema, tracks
    yield from captions.extract(image)
    yield from cinema.extract(image)
    yield from tracks.extract(image)
    from . import audio, boundaries
    yield from boundaries.extract(image)
    yield from audio.extract(image)
    from . import conditional, residual_battle, residual_field, residual_scenes
    for source in (conditional,residual_battle,residual_field,residual_scenes):
        yield from source.extract(image)


def views(image, spans):
    """Editable secondary views of assembly tables, excluded from physical progress."""
    from . import bracket, gear, market, party, staff
    records = [r for mod in (gear,party,market,bracket,staff) for r in mod.views(image)]
    readers = {s.name for s in spans if s.kind=="cpu"}
    for name in {r.family for r in records}:
        span, = [s for s in spans if s.name==name and s.kind=="table"]
        pos = span.start
        for r in records:
            if r.family==name:
                require(r.start==pos and set(r.readers)<=readers, f"Invalid secondary view {r.key}")
                pos = r.end
        require(pos==span.end,f"Incomplete secondary view {name}")
    return records


def layout(records):
    """One physical owner per contiguous family run within a bank."""
    cursor, result, keys = 0, [], set()
    for u in sorted(records, key=lambda r:r.start):
        require(cursor <= u.start < u.end <= SIZE and u.key not in keys and u.family.isidentifier()
                and type(u.slot) is int and u.slot >= 0 and u.readers and u.fields, f"Invalid unit {u.key}")
        keys.add(u.key)
        cursor = u.start
        while cursor < u.end:
            end = min((cursor//BANK+1)*BANK, u.end)
            if result and result[-1][1:] == (cursor, u.family) and cursor % BANK:
                result[-1] = (result[-1][0], end, u.family)
            else:
                result.append((cursor, end, u.family))
            cursor = end
    return {p:(end, f"Res_{name}_{p:06X}") for p, end, name in result}


def owners(spans):
    return {s.start:(s.end, s.name) for s in spans if s.kind == "resource"}


def serialize(records):
    return json.dumps({r.key:r.fields for r in records}, sort_keys=True, ensure_ascii=False,
                      separators=(",", ":"), allow_nan=False)+"\n"


def produce(image, records, archive):
    require(archive.keys() == {r.key for r in records}, "Resource ID set changed")
    rows = []
    for unit in records:
        data = unit.pack(archive[unit.key])
        require(data == image[unit.start:unit.end], f"Encoder differs at {bus(unit.start)} ({unit.key})")
        rows.append((unit, data))
    return rows


def generate(folder, spans, image):
    records = list(units(image))
    locations = layout(records)
    require(locations == owners(spans), "Resource ledger and decoded boundaries disagree")
    archive = folder/"resources.json"
    archive.write_text(serialize(records), encoding="utf-8")
    rows = produce(image, records, json.loads(archive.read_text(encoding="utf-8")))
    readers = {s.name for s in spans if s.kind == "cpu"}
    details, families = {}, {}
    data = bytearray(SIZE)
    for unit, block in rows:
        require(set(unit.readers) <= readers, f"Unknown consumer for {unit.key}")
        data[unit.start:unit.end] = block
        details[unit.key] = dict(at=bus(unit.start), size=len(block), sha256=sha(block), readers=unit.readers)
        f = families.setdefault(unit.family, dict(step=unit.step, records=0, stored=0, banks=Counter()))
        require(f["step"] == unit.step, "Inconsistent milestone")
        f["records"] += 1
        f["stored"] += len(block)
        p = unit.start
        while p < unit.end:
            end = min(unit.end, (p//BANK+1)*BANK)
            f["banks"][bus(p)[:2]] += end-p
            p = end
    products = {}
    for p,(end,name) in locations.items():
        chunk = data[p:end]
        (folder/(name+".bin")).write_bytes(chunk)
        products[name] = sha(chunk)
    report = dict(replicas=copy_products(image,spans,data,folder),rom=SHA256, schema=1, archive=sha(archive.read_bytes()), products=products,
                  records=details, families=families)
    (folder/"resource-report.json").write_text(json.dumps(report, sort_keys=True, separators=(",", ":"))+"\n")


def audit(folder, spans, image):
    report = json.loads((folder/"resource-report.json").read_text())
    require(report["replicas"]==copy_products(image,spans) and report["rom"] == SHA256 and report["schema"] == 1 and
            report["archive"] == sha((folder/"resources.json").read_bytes()) and
            report["products"] == {name:sha(image[p:end]) for p,(end,name) in owners(spans).items()},
            "Invalid resource product hash")
    require(sum(f["stored"] for f in report["families"].values()) ==
            sum(s.size for s in spans if s.kind == "resource"), "Incorrect resource coverage")


def claim_new(image, path):
    """Developer only. Validate every unit before splitting any opaque owner."""
    from ..cartridge import partition
    from ..claim import claim
    records = list(units(image))
    plan = layout(records)
    produce(image, records, json.loads(serialize(records)))
    rows = json.loads(path.read_text())
    old = owners(partition(rows))
    require(old.items() <= plan.items(), "Review changes to existing resource owners explicitly")
    for p, (end, name) in plan.items():
        if p not in old:
            rows = claim(rows, p, end, name, "resources.asm", "resource")
    require(owners(partition(rows)) == plan, "Proposed ownership inconsistent")
    path.write_text("[\n"+",\n".join("  "+json.dumps(r, separators=(",", ":")) for r in rows)+"\n]\n")
    print(f"Validated {len(records)} units across {len(plan)} resource sections")


if __name__ == "__main__":
    from ..cartridge import fixture
    claim_new(fixture(), Path(__file__).resolve().parents[2]/"analysis/ownership.json")
