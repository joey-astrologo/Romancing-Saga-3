"""Reconcile WLA-DX 10.7a / WLALINK 5.22a output with physical owners."""
from collections import Counter
from dataclasses import asdict
from pathlib import Path

from . import data, tables, widths
from .flow import LENGTH, OPS
from .cartridge import BANK, BASE, SHA256, SIZE, bus, require, verify


def check_symbols(text, spans):
    labels, sections = {}, {}
    group = ""
    for line in text.splitlines():
        if line.startswith("["):
            group = line
        elif line.strip() and group == "[sections]":
            pos, address, slot, length, name = line.split()
            require(name not in sections, f"Duplicate section {name}")
            sections[name] = (int(pos, 16), address.upper(), int(slot, 16), int(length, 16))
        elif line.strip() and group == "[labels]":
            address, name = line.split()
            require(name not in labels, f"Duplicate symbol {name}")
            labels[name] = int(address.replace(":", ""), 16)

    for span in spans:
        expected = (span.start, bus(span.start), span.start % BANK, span.size)
        require(sections.pop(span.name, None) == expected,
                f"Missing or misplaced section / wrong size: {span.name} expected {expected}")
        if span.kind != "opaque":
            require(labels.get(span.name) == BASE + span.start and
                    labels.get(span.name + "End") == BASE + span.end,
                    f"Wrong start/end labels for {span.name}")
    require(not sections, f"Unowned sections: {list(sections)}")


def listing(text, source):
    """Read fixed WLALINK columns, including wrapped title bytes."""
    rows = {}
    offset = None
    for line in text.splitlines():
        if not line.strip() or line.startswith(";"):
            continue
        # At line 10000 the decimal source field fills all five columns.
        # A continuation consists solely of byte pairs without a source field.
        prefix = line.split(maxsplit=1)[0]
        if line[0] != " " and len(prefix) == 2:
            require(offset is not None, "Invalid listing continuation")
            rows[offset][1].extend(bytes.fromhex(line))
        elif line[:33].strip():
            shift = max(0, len(prefix)-5)
            number, base, bank, slot, pc, relative = line[:33+shift].split()
            offset = int(bank, 16) * BANK + int(pc, 16)
            require((base, slot, pc) == ("00C0", "0000", relative),
                    f"Unexpected listing mapping at {offset:06X}")
            statement = line[65+shift:].strip()
            require(source[int(number)-1].strip() == statement and offset not in rows,
                    f"Stale or overlapping listing at {offset:06X}")
            rows[offset] = (statement.split()[0].lower(), bytearray.fromhex(line[33+shift:65+shift]))
    return rows


def reviewed(token, data):
    # WLA listing extents come from source, independently of flow traversal.
    # Width-sensitive immediates must explicitly select an operand size.
    name, _, suffix = token.partition(".")
    op, _, mode = OPS.get(data[0], "").partition(" ")
    size = ({"b": 2, "w": 3}.get(suffix) if mode in ("m", "x") else LENGTH[mode])
    return name == op and len(data) == size


def classify(span, rows, image):
    cursor = span.start
    result = Counter()
    fields = tables.trade_rules.field_map(tables.trade_rules.rules(image)) if span.name == "MarketRules" else {}
    while cursor < span.end:
        require(cursor in rows, f"Listing gap at {cursor:06X}")
        token, data = rows.pop(cursor)
        stop = cursor + len(data)
        require(data and stop <= span.end and data == image[cursor:stop],
                f"Listing extent or bytes disagree at {cursor:06X}")
        if span.kind == "cpu":
            if token in (".db", ".dw", ".incbin"):
                kind = "opaque"
            else:
                require(reviewed(token, data),
                        f"Unreviewed instruction at {cursor:06X}")
                kind = "cpu"
        elif span.kind == "table":
            require(span.name in tables.LAYOUTS, "Unknown table")
            if span.name == "CaptionCommands":
                expected = {0: (".dw", 4), 4: (".db", 2), 6: (".dw", 2)}
                require(expected.get((cursor-span.start) % 8) == (token, len(data)), "Caption fields")
            elif span.name.startswith("Hero"):
                require(token == ".db" and len(data) == tables.stride(span.name), "Hero table row")
            elif span.name in tables.trade_panels.LAYOUTS:
                require(tables.trade_panels.field(span.name, token, len(data)), "Trade panel row")
            elif span.name in tables.trade_grid.LAYOUTS:
                require(tables.trade_grid.field(span.name, cursor-span.start, token, len(data)),
                        "Bid grid field boundary")
            elif span.name == "MarketRules":
                require(fields.get(cursor) == (token, len(data)), "Market clause field boundary")
            elif span.name == "MarketRuleOffsets":
                require(token == ".dw" and len(data) == 8, "Market directory row")
            elif span.name in tables.effect_parameters.LAYOUTS:
                require(tables.effect_parameters.field(span.name, cursor-span.start, token, len(data)),
                        "Effect parameter field boundary")
            elif span.name in tables.effect_tables.LAYOUTS:
                require(tables.effect_tables.field(span.name, cursor-span.start, token, len(data)),
                        "Effect table field boundary")
            elif span.name in tables.battle_parameters.LAYOUTS:
                require(tables.battle_parameters.field(span.name, cursor-span.start, token, len(data)),
                        "Battle parameter fields")
            elif span.name in tables.battle_rules.LAYOUTS:
                require(tables.battle_rules.field(span.name, cursor-span.start, token, len(data)),
                        "Battle rule field boundary")
            elif span.name in tables.battle_tables.LAYOUTS:
                require(tables.battle_tables.field(span.name, cursor-span.start, token, len(data)),
                        "Battle table field boundary")
            elif span.name in tables.atlas_tables.LAYOUTS:
                require(tables.atlas_tables.field(span.name, cursor-span.start, token, len(data)),
                        "Atlas table field boundary")
            elif span.name in tables.menu_tables.LAYOUTS:
                require(tables.menu_tables.field(span.name, cursor-span.start, token, len(data)),
                        "Menu table field boundary")
            elif span.name == "GrayActorChannels":
                part = (cursor-span.start) % 5
                require((part, token, len(data)) in ((0, ".db", 1), (1, ".dw", 4)), "Gray actor fields")
            elif span.name in tables.legend_tables.LAYOUTS:
                require(token == ".dw" and len(data) == tables.legend_tables.stride(span.name),
                        "Legend row boundary")
            elif span.name in tables.field_tables.LAYOUTS:
                require(tables.field_tables.field(span.name, cursor-span.start, token, len(data)),
                        "Field table boundary")
            elif span.name in tables.army_tables.LAYOUTS:
                require(tables.army_tables.field(span.name, cursor-span.start, token, len(data)),
                        "Army table field boundary")
            elif span.name in tables.credits.LAYOUTS:
                require(tables.credits.field(span.name, cursor-span.start, token, data), "Staff field boundary")
            elif span.name in ("GrowthThresholds", "GrowthAffinities", "GrowthOrders"):
                groups = {"GrowthThresholds": (7,), "GrowthAffinities": (11, 5), "GrowthOrders": (8,)}
                widths = groups[span.name]
                offset = (cursor-span.start) % sum(widths)
                require(token == ".db" and len(data) == widths[int(offset != 0)], "Growth field grouping")
            elif span.name == "MemberTemplates":
                expected = {0: 3, 3: 2, 5: 1, 6: 7, 13: 5, 18: 3, 21: 2, 23: 4,
                            27: 4, 31: 8, 39: 7, 46: 2}
                pos = (cursor-span.start) % 48
                require(token == (".dw" if pos == 3 else ".db") and len(data) == expected.get(pos),
                        "Member template field boundary")
            elif span.name in ("TournamentOpenSlots", "TournamentSeedSlots"):
                require(token == ".db" and len(data) == span.size, "Tournament slot row")
            elif span.name == "TournamentPairs":
                length = {0: 16, 16: 20, 36: 16, 52: 14, 66: 1}
                require(token == ".db" and len(data) == length.get(cursor-span.start), "Tournament round")
            elif span.name == "FixedColorWave":
                require(token == ".db" and len(data) == 8, "Fixed color half-wave")
            elif span.name == "TradeLabelPositions":
                require(token == ".dw" and len(data) == 4, "Trade label row")
            elif span.name == "TradePortraitPoses":
                require(token == ".db" and len(data) == 4, "Trade portrait poses")
            elif span.name == "ActorTurns":
                require(token == ".db" and len(data) == 4, "Expected four facings")
            elif span.name == "ShopStock":
                require(token == ".db" and len(data) == tables.stride(span.name), "Expected one shop")
            else:
                require(token == ".dw" and not len(data) % 2, "Expected reviewed word table")
            kind = "table"
        else:
            expected = {"header": (0xFFB0, 0xFFE0), "vectors": (0xFFE0, BANK)}
            require(expected[span.kind] == (span.start, span.end) and token in (".db", ".dw"),
                    f"Invalid field producer at {cursor:06X}")
            kind = span.kind
        result[kind] += len(data)
        cursor = stop
    return result


def audit(folder, spans):
    image = (folder / "rs3.sfc").read_bytes()
    verify(image)
    check_symbols((folder / "rs3.sym").read_text(), spans)
    driver = data.audit(folder, spans, image)
    by_source = {}
    for source in sorted({s.source for s in spans if s.source not in ("opaque.asm", "data.asm", "resources.asm")}):
        by_source[source] = listing((folder / Path(source).with_suffix(".lst")).read_text(),
                                    (folder / source).read_text().splitlines())
    instructions = {p: len(block) for rows in by_source.values()
                    for p, (token, block) in rows.items() if not token.startswith(".")}
    typed = [tables.inspect(s, image, instructions) for s in spans if s.kind == "table"]
    require({t["name"] for t in typed} == tables.LAYOUTS.keys(), "Missing typed table")
    banks = {f"{n:02X}": Counter() for n in range(0xC0, 0x100)}
    total = Counter(opaque=0, cpu=0, header=0, vectors=0)
    owners = []
    starts = Counter()
    for span in spans:
        if span.kind == "cpu":
            starts[bus(span.start)[:2]] += sum(
                span.start <= pc < span.end and not token.startswith(".")
                for pc, (token, _) in by_source[span.source].items())
        counts = (Counter({span.kind: span.size}) if span.source in ("opaque.asm", "data.asm", "resources.asm") else
                  classify(span, by_source[span.source], image))
        banks[bus(span.start)[:2]].update(counts)
        total.update(counts)
        owners.append(dict(**asdict(span), bus=bus(span.start), credited=counts))
    require(not any(by_source.values()), "Unclaimed listing rows")
    require(all(sum(v.values()) == BANK for v in banks.values()) and sum(total.values()) == SIZE,
            "Incomplete ownership")
    return dict(sha256=SHA256, size=SIZE, bytes=total, banks=banks, owners=owners,
                tables=typed, spc=driver, instructions=sum(starts.values()), instructions_by_bank=starts,
                widths=widths.inspect(image, instructions))


def summary(report):
    counts = report["bytes"]
    baseline = dict(table=0, cpu=140, header=48, vectors=32, opaque=4046493,
                    ends=6144, events=139257, names=2048, battle=142)
    return ("# Japanese Rev 1 matching build\n\n"
            f"Verified {SIZE:,} bytes across 64 banks. SHA-256 `{SHA256}`.\n\n"
            "| Producer | Bytes | Change since Phase 3 |\n"
            "| --- | ---: | ---: |\n" +
            "".join(f"| {name} | {counts[key]:,} | {counts[key]-baseline.get(key, 0):+,} |\n"
                    for key, name in (("cpu", "65816 mnemonics"), ("table", "Native tables"), ("header", "Header"),
                                      ("vectors", "Vectors"), ("ends", "Event end words"),
                                      ("events", "Event VM"), ("names", "Character names"),
                                      ("teams", "Tournament names"), ("battle", "Battle directory"), ("resource", "Re-encoded resources"), ("spc", "SPC700 mnemonics"), ("spc_table", "SPC700 tables"), ("replica", "Verified copies"), ("opaque", "Opaque"))) +
            "| Unassigned | 0 | 0 |\n\n"
            f"SPC700 starts {report['spc']['starts']:,}, including {len(report['spc']['alternate'])} alternate readings. "
            f"Reviewed 65816 instruction starts {report['instructions']:,} "
            f"({report['instructions']-75:+,} since Phase 3). "
            "The total native code size is unknown. "
            "Runtime evidence is reported separately.\n")
