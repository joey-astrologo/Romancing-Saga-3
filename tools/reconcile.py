"""Non-indexed native transfers and ownership review. No speculative path expansion."""
from bisect import bisect_right
from collections import Counter, defaultdict
from pathlib import Path

from . import slots
from .cartridge import BASE, physical, require
from .opcodes import OPS

IRQ_ONLY = {0xC0CF98, 0xC44165, 0xFEA0B2}
SHARED = {0xFF00B1, 0xFF9614}
RETURNS = {0xC01610: 0xC0160C, 0xFF9D1B: 0xFF9D30, 0xFFA315: 0xFFA31D}
TABLE_JUMPS = {
    "C26DF4": ("CombinationHandlers", 0x26DEA, "8d000a c9ffff e220 f003 6c000a"),
    "EA865A": ("SceneMotionHandlers", 0x2A8655, "857b e220 fa 6c7b06"),
}
COPIES = {
    0xC43FC4: (0xEC, "portrait palette"),
    0xC44D7E: (0xC4, "first lane heights"),
    0xC44D8A: (0xC4, "second lane heights"),
    0xC45760: (0xC4, "loss markers"),
    0xC469C0: (0xED, "bid choices"),
    0xC46A1E: (0xED, "bid prompt"),
    0xC474E7: (0xED, "result display"),
    0xC4783C: (0xC4, "line schedule"),
    0xC47BD3: (0xC4, "dashboard HDMA"),
    0xC47D2D: (0xC4, "heading sprites"),
    0xC47D39: (0xC4, "list sprites"),
    0xC47E2E: (0xC4, "holding sprites"),
    0xC48A57: (0xC4, "standing sprites"),
    0xC4943D: (0xC4, "product sprites"),
    0xC4BBED: (0xEF, "initial venture state"),
}


def verify_code(image, refs, p, sequence):
    for segment in sequence.split():
        data = bytes.fromhex(segment)
        require(refs.get(p) == len(data) and image[p:p+len(data)] == data,
                f"Unexpected transfer contract at {p+BASE:06X}")
        p += len(data)


def quadrants(image, refs):
    handlers = []
    for index, p in enumerate((0x1B16A, 0x1B17F, 0x1B191, 0x1B1A6)):
        t = 0x1AF41+index*6
        verify_code(image, refs, p, f"a9{t & 255:02x}af 8db011")
        require(t in refs, "Quadrant word outside code")
        handlers.append(f"{BASE+t:06X}")
    return handlers


def stack_returns(image, refs):
    result = {}
    for pc, dest in RETURNS.items():
        word = (dest-1) & 65535
        verify_code(image, refs, physical(pc), f"a0{word & 255:02x}{word >> 8:02x} 5a")
        require(physical(dest) in refs, "Synthetic return has no reviewed destination")
        result[f"{pc:06X}"] = f"{dest:06X}"
    return result


def transfers(image, refs, catalog, resumes):
    """Keep handler candidates, measured indices and dynamic resume PCs separate."""
    from .bindings import vectors

    slots_by_name = defaultdict(list)
    for _, pc, name in vectors(image):
        slots_by_name[name].append(pc)
    rti = {p+BASE for p in refs if image[p] == 0x40}
    require(rti == set(slots.EXITS.values()), "Unaccounted RTI site")
    for site in catalog["indirect"]:
        pc = site["pc"]
        if site["tables"]:
            site["contract"] = "indexed" if site["mode"] == "table" else "track pointer"
            continue
        if pc in TABLE_JUMPS:
            table, p, code = TABLE_JUMPS[pc]
            verify_code(image, refs, p, code)
            targets = slots_by_name[table]
            require(targets and all(physical(t) in refs for t in targets), "Indirect table destination")
            site.update(tables=[table], table_words=len(targets), table_targets=len(set(targets)),
                        table_pending=0, contract="WRAM via table")
        elif pc in ("C0FF07", "C0FF0A"):
            irq = pc == "C0FF0A"
            verify_code(image, refs, physical(int(pc, 16)), "dc0313" if irq else "dc0013")
            choices = IRQ_ONLY | SHARED if irq else set(slots.EXITS)-IRQ_ONLY
            require(all(physical(t) in refs for t in choices), "Missing interrupt entry")
            site.update(contract="IRQ" if irq else "NMI",
                        candidates={f"{t:06X}": f"{slots.EXITS[t]:06X}" for t in sorted(choices)})
        elif pc == "C1AF3E":
            verify_code(image, refs, 0x1AF3E, "6cb011")
            site.update(contract="quadrant immediate", candidates=quadrants(image, refs))
        elif pc == "FEB884":
            verify_code(image, refs, 0x3EA03B,
                        "ba bf0b0000 8dfa09 a959b8 9f0b0000 e220 bf0d0000 8dfc09 a9fe 9f0d0000")
            verify_code(image, refs, 0x3EB884, "dcfa09")
            require(0x3EB859 in refs and set(resumes) == {"original", "rebuilt"}, "Missing FE returns")
            for run in resumes.values():
                require(run["count"] == sum(run["destinations"].values()) > 0
                        and all(physical(int(t, 16)) in refs for t in run["destinations"]),
                        "Invalid resumed PC or total")
            site.update(contract="interrupted PC", observations=resumes)
        else:
            raise ValueError(f"Unaccounted transfer at {pc}")
    catalog["synthetic_returns"] = stack_returns(image, refs)


def moves(catalog):
    copies = {}
    for pc, op, src, dest, modes in catalog["moves"]:
        if src == dest:
            require(src in (0, 126, 127), "Unexpected same-bank move")
            role = "low memory palette rotation" if src == 0 else "WRAM"
        else:
            bank, role = COPIES.get(int(pc, 16), (None, None))
            require(op == "mvn" and src == bank and dest == 126, "Unaccounted bank move "+pc)
        copies[pc] = role
    require(all(f"{pc:06X}" in copies for pc in COPIES), "Missing cross-bank copy")
    catalog["copy_roles"] = copies


def subsystem(source):
    stem = Path(source).stem
    if stem in ("alternate_irq", "field_irq", "menu_irq"):
        return "Interrupts"
    if stem.startswith(("apu_", "sound_io", "field_sound")):
        return "CPU sound interface"
    if stem.startswith(("entry", "boot_chain", "startup", "workareas", "video_init")):
        return "Startup"
    if stem.startswith(("scheduler", "mode_entries", "frame_jobs", "actions", "field_input")):
        return "Scheduling and input"
    if stem.startswith("event"):
        return "Event VM"
    if stem in ("windows", "window_alternates", "glyphs", "field_text_upload"):
        return "Dialogue"
    if stem.startswith(("save_", "load_menu")):
        return "Persistence"
    if stem.startswith(("equipment", "gear_", "inventory", "membership", "member_template",
                        "reserve_roster", "growth_tables", "battle_growth", "battle_learning")):
        return "Party and growth"
    if stem.startswith(("atlas", "world", "region_")):
        return "World and atlas"
    if stem.startswith(("menu_", "shop", "tactics_")):
        return "Menus and shops"
    if stem.startswith(("army_", "orders_")):
        return "Army"
    if stem.startswith("trade_"):
        return "Trade and shared services"
    if stem.startswith(("tournament", "bracket_", "commander_")):
        return "Tournament and commander"
    if stem.startswith(("hero_", "title", "legend", "scene_", "staff_", "caption_", "cinematic",
                        "overlay")) or stem == "presentation":
        return "Story and presentation"
    if stem.startswith(("effect_", "enemy_", "presentation_", "backdrop_", "picture_", "window_",
                        "battle_backdrop", "battle_presentation", "battle_sprites")):
        return "Combat presentation"
    if stem.startswith(("battle_", "encounter")):
        return "Combat and battle interface"
    require(stem.startswith(("map_", "actor_", "field_", "camera", "terrain", "transitions", "strategy_",
                             "scroll", "interactions", "footprints")), "Classify module "+stem)
    return "Field and maps"


def ownership(image, spans, refs, live, catalog, gaps):
    starts = [s.start for s in spans]
    def owner(p):
        return spans[bisect_right(starts, p)-1]

    # Literal and indexed bases can precede the actual target. Do not follow
    # them as code. Report every opaque range even when it has no references.
    bases = defaultdict(list)
    kinds = Counter()
    for pc, mode, value in catalog["pointers"]:
        try:
            p = physical(value)
        except ValueError:
            kinds["non_cartridge"] += 1
            continue
        span = owner(p)
        kinds[span.kind] += 1
        if span.kind == "opaque":
            bases[span.start].append([f"{pc+BASE:06X}", f"{value:06X}", mode])
    catalog["base_kinds"] = kinds
    for gap in gaps:
        p = physical(int(gap["start"], 16))
        data = image[p:p+gap["size"]]
        gap.update(bases=bases[p], all_ff=data.count(255) == len(data))

    by_source = defaultdict(Counter)
    for span in spans:
        if span.kind == "cpu":
            by_source[span.source]["sections"] += 1
    for pc, n in refs.items():
        row = by_source[owner(pc).source]
        row["starts"] += 1
        row["bytes"] += n
        if pc in live:
            row["observed"] += 1
            row["observed_bytes"] += n
    for f in catalog["functions"]:
        if f["reviewed"]:
            row = by_source[owner(physical(int(f["pc"], 16))).source]
            row["entries"] += 1
            row["named"] += int(bool(f["name"]))
            row["observed_entries"] += int(f["observed"])
    groups = defaultdict(Counter)
    for name, row in by_source.items():
        group = subsystem(name)
        groups[group].update(row)
        groups[group]["modules"] += 1
        row["subsystem"] = group
    require(sum(r["starts"] for r in groups.values()) == len(refs) and
            sum(r["bytes"] for r in groups.values()) == sum(refs.values()), "Source coverage mismatch")
    catalog["modules"] = dict(sorted(by_source.items()))
    return groups


def contracts(records, image, spans, refs, modes, catalog):
    """Count only curated single-section contracts with a witnessed entry mode."""
    sections = {s.name: s for s in spans if s.kind == "cpu"}
    entries = {f["name"]: f for f in catalog["functions"]}
    result = []
    used = set()
    for row in records:
        name = row["name"]
        require(name not in used and name in sections and name in entries, "Invalid contract entry")
        used.add(name)
        span = sections[name]
        f = entries[name]
        require(row["at"] == f["pc"] == f"{BASE+span.start:06X}" and f["reviewed"] and f["observed"]
                and any(a == row["caller"] for a, _ in f["sources"]), "Contract caller or address")
        require(tuple(row["mode"]) in modes[span.start], "Missing contract entry context")
        require(all(isinstance(row[k], str) and row[k].strip()
                    for k in ("purpose", "inputs", "result", "effects", "limits")), "Incomplete contract")
        p = span.start
        exits = []
        while p < span.end:
            require(p in refs and refs[p] > 0, "Contract boundary")
            op = OPS[image[p]].split()[0]
            if op in ("rts", "rtl", "rti"):
                require(op == row["exit"], "Wrong contract return")
                exits.append(f"{BASE+p:06X}")
            p += refs[p]
        require(p == span.end and exits and exits[-1] == f"{BASE+p-1:06X}", "Incomplete contract return")
        result.append(dict(row, size=span.size, returns=exits, source=span.source))
    return result


def leads(image, refs, spans, catalog, gaps):
    """Keep raw opcode shapes separate from edges. Never expand the CFG from these."""
    import re
    possible = re.compile(rb"(?=([\x22\x5C]..[\xC0-\xFF]))", re.DOTALL)
    functions = {int(f["pc"], 16)-BASE for f in catalog["functions"] if f["reviewed"]
                 and any(k == "jsl" for _, k in f["sources"])}
    for gap in gaps:
        p = physical(int(gap["start"], 16))
        shapes = []
        for m in possible.finditer(image[p:p+gap["size"]]):
            raw = m[1]
            t = int.from_bytes(raw[1:], "little")-BASE
            if t in refs:
                shapes.append(dict(pc=f"{BASE+p+m.start():06X}", op=f"{raw[0]:02X}",
                                   target=f"{BASE+t:06X}", long_entry=t in functions))
        gap["long_shapes"] = shapes
    incoming = {int(t, 16)-BASE for _, k, t in catalog["direct"] if k != "generated"}
    incoming.update(physical(int(t, 16)) for t in catalog.get("synthetic_returns", {}).values())
    for site in catalog["indirect"]:
        incoming.update(physical(int(t, 16)) for t in site.get("candidates", ()))
    # Exclude physical fall-throughs. An apparent entry can be an unused
    # branch, a missing control edge, an interrupt handoff or an API stub.
    followers = {p+n for p, n in refs.items() if OPS[image[p]].split()[0]
                 not in ("rts", "rtl", "rti", "jmp", "jml", "bra", "brl", "stp", "brk", "cop")}
    catalog["isolated_sections"] = [
        dict(pc=f"{BASE+s.start:06X}", name=s.name, source=s.source)
        for s in spans if s.kind == "cpu" and s.start not in incoming and s.start not in followers
        and s.start not in (0xFF00, 0xFF07, 0xFF0A, 0x3EB859)
    ]
