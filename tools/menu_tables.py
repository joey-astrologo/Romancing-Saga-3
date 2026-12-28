"""C5 rendering records. Validate bounds in screen coordinates and per string pool."""
import struct

from .cartridge import require


# Layout name, start word, end word, immediate load, string pool (0=A, 1=B).
PAGES = (
    ("CommandPage", 0xF510, 0xF549, 0xDB4A, 0),
    ("StatusPage", 0xF549, 0xF58E, 0xDB8C, 0),
    ("NameFieldPage", 0xF58E, 0xF595, 0xDBAA, 1),
    ("DetailPage", 0xF595, 0xF5A4, 0xDBC2, 1),
    ("PartyPage", 0xF5A4, 0xF5A9, 0xDBD5, 0),
    ("FooterPage", 0xF5A9, 0xF5BE, 0xDBF3, 0),
    ("TacticsPage", 0xF5BE, 0xF607, 0xDAF9, 1),
    ("TacticsLeft", 0xF613, 0xF62C, 0xDB11, 1),
    ("TacticsRight", 0xF62C, 0xF65D, 0xDB29, 1),
)
POOLS = {name: pool for name, _, _, _, pool in PAGES}

LAYOUTS = {
    name: (0x50000+start, end-start, 0x50000+reader, 0xA2, 0, "menu page bytes")
    for name, start, end, reader, _ in PAGES
}
LAYOUTS.update({
    "BracketPaths": (0x5C680, 205, 0x5C772, 0xBF, 0, "path bytes"),
    "BracketGrid": (0x5C8EB, 11, 0x5C9A0, 0xBF, 0, "grid row"),
    "BracketCells": (0x5C917, 7, 0x5C9B8, 0xBF, 0, "base tile"),
    "MenuPoses": (0x5E496, 28, 0x5E271, 0xA9, 0, "actor pose"),
    "MirrorPoses": (0x5E5E6, 4, 0x5E30E, 0xA9, 0, "reflected pose"),
    "MenuPoseMap": (0x5E616, 19, 0x5E23B, 0xBF, 0, "alternate pose indices"),
    "MenuPoseY": (0x5E629, 20, 0x5E07E, 0xBF, 0, "vertical offsets"),
    "MenuIcons": (0x5E84D, 39, 0x5E807, 0xBF, 0, "icon pairs"),
})


def stride(name):
    if name in ("MenuPoses", "MirrorPoses"):
        return 12
    if name in ("BracketCells", "MenuIcons"):
        return 2
    return 4 if name == "BracketGrid" else 1


def page(data, lengths):
    p = 0
    out = []
    while p < len(data):
        if data[p] == 255:
            require(p+1 == len(data) and out, "Premature menu end")
            return out
        require(p+4 <= len(data), "Truncated page header")
        x, y, n, ident = data[p:p+4]
        require(n and x+n <= 32 and y < 31, "Menu page bounds")
        p += 4
        row = dict(column=x, row=y, width=n)
        if ident == 255:
            require(p+2 <= len(data), "Truncated page tile")
            row["tile"] = int.from_bytes(data[p:p+2], "little")
            p += 2
        else:
            require(ident < len(lengths) and n <= lengths[ident], "Menu string bounds")
            row["string"] = ident
        out.append(row)
    raise ValueError("Missing page terminator")


def paths(data):
    rounds, entries = [], []
    p = 0
    while p < len(data):
        marker = data[p]
        p += 1
        if marker == 240 and len(rounds) == 3:
            entries.append(rounds)
            rounds = []
        if p == len(data):
            require(marker == 240 and len(entries) == 6 and not rounds, "Bracket path count")
            return entries
        require(marker == 240+len(rounds) and len(rounds) < 3, "Round marker")
        row = []
        while p < len(data) and data[p] < 224:
            require(p+3 <= len(data), "Path truncation")
            x, y, mask = data[p:p+3]
            require(x < 4 and y < 11 and mask in (4, 8, 12, 132, 136), "Bracket path cell")
            row.append((x, y, mask))
            p += 3
        rounds.append(row)
    raise ValueError("Missing final path marker")


def inspect(name, image, starts, data):
    if name in POOLS:
        from_offset, count, length = [(0x3DF800, 24, 76), (0x3DF8E3, 14, 51)][POOLS[name]]
        offsets = struct.unpack_from(f"<{count}H", image, from_offset) + (length,)
        require(offsets[0] == 0 and list(offsets) == sorted(offsets), "Menu string offsets")
        return page(data, [b-a for a, b in zip(offsets, offsets[1:])])
    if name == "BracketPaths":
        for pc in (0x5C810, 0x5C868):
            require(starts.get(pc) == 4 and image[pc:pc+4] == bytes.fromhex("bf7fc6c5"),
                    "Bracket path lookbehind")
        return paths(data)
    if name == "BracketGrid":
        require(all((v if v < 10 else v-10) < 7 for v in data), "Grid references")
    if name == "BracketCells":
        words = struct.unpack("<7H", data)
        require(words[0] == 0 and all(words[i+1] ^ words[i] == 32768 for i in (1, 3))
                and words[5] == words[6], "Bracket cell pairs")
        return words
    if name == "MenuPoseMap":
        require(all(20 <= x < 28 for x in data), "Alternate pose range")
    if name == "MenuPoseY":
        require(set(data) == {255, 0, 1} and starts.get(0x5E0E9) == 4
                and image[0x5E0E9:0x5E0ED] == image[0x5E07E:0x5E082], "Vertical offsets")
        return list(struct.unpack("<20b", data))
    if name == "MenuIcons":
        require(all(v == 6 for v in data[1::2]) and all(v % 2 == 0 for v in data[::2]),
                "Icon tile or palette")
    if name in ("MenuPoses", "MirrorPoses"):
        require(255 not in data or name == "MenuPoses" and data.count(255) == 3,
                "Empty tiles in pose set")
        require(data[12:24] == data[36:48], "Standing pose repeat")
    n = stride(name)
    return [list(data[i:i+n]) for i in range(0, len(data), n)]


def field(name, at, token, size):
    if name in POOLS:
        return token == ".db" and size in (1, 4) or token == ".dw" and size == 2
    if name == "BracketPaths":
        return token == ".db" and size in (1, 3)
    if name in ("MenuPoseY", "MenuPoseMap"):
        return token == ".db" and size == LAYOUTS[name][1] and at == 0
    if name == "BracketCells":
        return token == ".dw" and size == 14 and at == 0
    return token == ".db" and size == stride(name) and at % size == 0
