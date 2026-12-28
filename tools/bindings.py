"""Cross-check indexed execution against audited same-bank dispatch slots."""
from collections import defaultdict

from . import tables
from .cartridge import BASE, physical, require
from .flow import local


# Readers using a computed base or a count byte before the first slot.
# Other readers must name a slot or be the declared biased table consumer.
COMPUTED = {
    0x43DCD: tables.trade_print.allowed("phrase"),
    0x43DE9: tables.trade_print.allowed("center", "both"),
    0x43DFD: tables.trade_print.allowed("center", "both"),
    0x43E23: tables.trade_print.allowed("right", "both", "phrase"),
    0x43E3F: tables.trade_print.allowed("right", "both", "phrase"),
    0x315CD: ("ArmyButtonVectors",),
    0x345E1: ("ArmyBonusChecks",),
}


def vectors(image):
    for name, (p, count, reader, opcode, bias, kind) in tables.LAYOUTS.items():
        for k in tables.army_tables.slots(name):
            word = int.from_bytes(image[p+k:p+k+2], "little")
            yield p+k, local(BASE+reader, word), name
        if not kind.startswith("bank-local") and name != "CaptionCommands":
            continue
        for i in range(count):
            for col in range(2 if name == "CaptionCommands" else 1):
                offset = p+tables.stride(name)*i+2*col
                word = int.from_bytes(image[offset:offset+2], "little")
                if name in tables.battle_rules.UNUSED and not tables.battle_rules.live_slot(name, i, word):
                    continue
                if name in tables.battle_tables.SHIFT_TABLES and i % 2:
                    require(word == 65535, "Expected blank shift slot")
                    continue
                if name == "TimedJobHandlers" and not word:
                    continue
                yield offset, local(BASE+reader, word), name


def match(image, sites, refs):
    words, owners = {}, defaultdict(set)
    for p, addr, name in vectors(image):
        require(p not in words, f"Repeated dispatch word {BASE+p:06X}")
        words[p] = (addr, name)
        owners[name].add(p)
    declared = {v[2]: name for name, v in tables.LAYOUTS.items()
                if name in owners and v[3] in (0x7C, 0xFC)}
    for site in sites:
        site["tables"] = []
        if site["pc"] in ("C13ADE", "C165AC"):
            require(site["operand"] == "0011B0", "Presentation jump slot changed")
            names = ((tables.effect_tables.COMMANDS,) if site["pc"] == "C13ADE"
                     else tuple(tables.effect_tables.METHODS))
            selected = set().union(*(owners[name] for name in names))
            require(selected and all(physical(slot) in selected and words[physical(slot)][0] == t
                                     for _, slot, t in site["slots"]), "Unexpected C1 jump word")
            targets = {physical(words[p][0]) for p in selected}
            site.update(tables=list(names), table_words=len(selected), table_targets=len(targets),
                        table_pending=len(targets-refs.keys()))
            continue
        if site["mode"] != "table":
            continue
        pc, base = (physical(int(site[k], 16)) for k in ("pc", "operand"))
        if pc in COMPUTED:
            names = COMPUTED[pc]
        elif pc in declared:
            names = (declared[pc],)
        elif base in words:
            names = (words[base][1],)
        else:
            continue
        check(site, names, words, owners, refs)


def check(site, names, words, owners, refs):
    slot_set = set().union(*(owners[name] for name in names))
    require(slot_set, "Empty dispatch binding")
    site["tables"] = list(names)
    base = int(site["operand"], 16)
    for x, slot, target in site["slots"]:
        p = physical(slot)
        require(slot == local(base, base+x) and p in slot_set and words[p][0] == target,
                f"Indexed transfer outside reviewed slots at {site['pc']}")
    sites = {physical(words[p][0]) for p in slot_set}
    site.update(table_words=len(slot_set), table_targets=len(sites),
                table_pending=len(sites-refs.keys()))
