"""EF:4900 trade predicates and observed C4 dispatch words."""
from struct import unpack_from

from .cartridge import require

# C4:0738 order. The opcode precedes its payload and a mandatory combining byte.
FORMATS = ("", "", "B", "B", "H", "HB", "HB", "HH", "HHHH", "", "B")
NAMES = ("False", "True", "Nested", "Chance", "Flag", "ByteEquals", "ByteAtLeast",
         "WordAtLeast", "AmountAtLeast", "Owned", "OwnerEquals")


def parse(data, start, stop):
    from struct import calcsize
    require(0 <= start <= stop <= len(data), "Condition bounds")
    pos = start
    result = []
    while pos < stop:
        opcode = data[pos]
        require(opcode < len(FORMATS), "Unknown trade predicate")
        fmt = "<"+FORMATS[opcode]
        end = pos+calcsize(fmt)+2
        require(end <= stop and data[end-1] in (0, 1, 128, 129), "Truncated clause or invalid combine")
        arguments = unpack_from(fmt, data, pos+1)
        result.append(dict(offset=pos, op=opcode, name=NAMES[opcode], args=arguments,
                           negate=bool(data[end-1] & 128), combine="and" if data[end-1] & 1 else "or"))
        pos = end
    return result


def directory(data, offsets):
    definitions = [parse(data, p, z) for p, z in zip(offsets, offsets[1:])]
    depth = {}

    def visit(i, active):
        require(i < len(definitions) and definitions[i], "Call into missing or empty trade rule")
        require(i not in active, "Recursive trade condition cycle")
        if i not in depth:
            depth[i] = 1+max((visit(r["args"][0], active | {i}) for r in definitions[i]
                              if r["op"] == 2), default=0)
        return depth[i]

    return [dict(id=i, start=offsets[i], stop=offsets[i+1], clauses=rows,
                 depth=visit(i, set()) if rows else 0) for i, rows in enumerate(definitions)]


def rules(rom):
    start = 0x2F0000
    offsets = unpack_from("<256H", rom, start+0x5300)
    require((offsets[0], offsets[-1]) == (0x4900, 0x528B), "Trade directory extent")
    return directory(rom[start:start+65536], offsets)


def verify(rows, indexed, rom):
    arrivals = [(pc, x, t) for _, key, pc, x, t in (row for row in rows if row[1] == "trade_arrival")]
    require(arrivals and arrivals == [(p, x, t) for p, x, _, t in indexed], "Indexed trade target mismatch")
    records = rules(rom)
    slots = {r["offset"]: (r["op"]*2, entry["stop"], 0xEF)
             for entry in records for r in entry["clauses"]}
    seen = set()
    for _, key, *args in rows:
        if key != "predicate":
            continue
        p = args[0]
        require(p not in seen and slots.get(p) == tuple(args[1:]), "Unexpected predicate site or range")
        seen.add(p)
    require(seen, "No trade conditions observed")
    return dict(slots=len(arrivals), clauses=len(seen), opcodes=sorted({slots[p][0]//2 for p in seen}))


LAYOUTS = {
    "MarketRules": (0x2F4900, 1, 0x406E5, 0xBF, 0xA00, "trade predicate stream"),
    "MarketRuleOffsets": (0x2F5300, 256, 0x406E5, 0xBF, 0, "trade rule offsets"),
}


def field_map(records):
    result = {}
    for record in records:
        for clause in record["clauses"]:
            p = 0x2F0000+clause["offset"]
            fmt = FORMATS[clause["op"]]
            length = 2 if fmt == "B" else 1
            result[p] = (".db", length)
            p += length
            if "H" in fmt:
                size = fmt.count("H")*2
                result[p] = (".dw", size)
                p += size
                if fmt == "HB":
                    result[p] = (".db", 1)
                    p += 1
            result[p] = (".db", 1)
    return result


def inspect(name, image, instructions):
    for pc, expected in ((0x406EB, "bf0253ef"), (0x406F3, "a9ef"), (0x406FB, "a701"),
                         (0x40704, "fc3807")):
        data = bytes.fromhex(expected)
        require(instructions.get(pc) == len(data) and image[pc:pc+len(data)] == data,
                "Trade condition reader mismatch")
    if name == "MarketRuleOffsets":
        return list(unpack_from("<256H", image, 0x2F5300))
    return rules(image)
