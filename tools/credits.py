"""JP staff card and interlude layout. Coordinates use cumulative line indices."""
from struct import iter_unpack

from .cartridge import require

# (file offset, count, consumer, opcode, bias, kind)
LAYOUTS = {
    "StaffDemos": (0x17EA3C, 17, 0x2FDBE, 0xA2, 0, "party and enemies"),
    "StaffActions": (0x17EB90, 17, 0x2FDC4, 0xA2, 0, "interlude action"),
    "EndTransfers": (0x17EC7E, 5, 0x2BF21D, 0xA2, 0, "end screen DMA"),
    "EndObjects": (0x17EC9C, 31, 0x2BF2A8, 0xA2, 0, "end screen OAM"),
    "StaffPageIndex": (0x17ED18, 18, 0x2FE8C, 0xBF, 0, "page offsets"),
    "StaffCards": (0x17ED3C, 18, 0x2FE8C, 0xBF, -36, "page strings"),
    "StaffPositions": (0x17ED8D, 63, 0x2BED3A, 0xBF, 0, "line coordinates"),
}
# Positive widths use DB, negative widths use DW. Units are bytes.
FIELDS = {"StaffDemos": (-2, 2, 5, 1, -10), "StaffActions": (1, 5, 2, 5, 1),
          "EndTransfers": (-6,), "EndObjects": (4,), "StaffPositions": (2,),
          "StaffPageIndex": (-2,)}


def stride(name):
    return sum(map(abs, FIELDS[name]))


def field(name, offset, token, data):
    if name == "StaffCards":
        return token == ".db" and 3 <= len(data) <= 6 and data.find(b"\xff") == len(data)-1
    pos = offset % stride(name)
    for size in FIELDS[name]:
        if not pos:
            return len(data) == abs(size) and token == (".dw" if size < 0 else ".db")
        pos -= abs(size)
    return False


def cards(image):
    region = image[0x170000:0x180000]
    positions = list(iter_unpack("BB", region[0xED8D:0xEE0B]))
    pages = []
    cursor, line = 0xED3C, 0
    for (ptr,) in iter_unpack("<H", region[0xED18:0xED3C]):
        require(ptr == cursor, "Staff page offset")
        stop = region.find(b"\xff", ptr, 0xED8D)
        require(2 <= stop-ptr <= 5, "Staff page extent")
        page = []
        for p in range(ptr, stop):
            require(line < len(positions) and region[p] <= 68, "Staff string index")
            y, x = positions[line]
            require(x < 32 and y < 28, "Staff line position")
            page.append((line, region[p], x, y, 0xD70000+p, len(pages)))
            line += 1
        cursor = stop+1
        pages.append(page)
    require(cursor == 0xED8D and line == len(positions) == 63, "Staff cards or coordinates incomplete")
    return pages


def inspect(name, data, image):
    if name in ("StaffPageIndex", "StaffCards", "StaffPositions"):
        pages = cards(image)
        if name == "StaffPageIndex":
            return [p[0][4] for p in pages]
        if name == "StaffCards":
            return [[r[1] for r in page] for page in pages]
        return [r[2:4] for page in pages for r in page]
    if name == "StaffDemos":
        demos = []
        for mode, formation, backdrop, *r in iter_unpack("<H8B5H", data):
            enemies = [n for n in r[6:] if n != 65535]
            require(enemies and enemies+[65535]*(5-len(enemies)) == r[6:], "Demo enemy sentinel")
            demos.append(dict(mode=mode, formation=formation, backdrop=backdrop, party=r[:5],
                              option=r[5], enemies=enemies))
        return demos
    if name == "StaffActions":
        actions = []
        for r in iter_unpack("14B", data):
            sources = r[1:6]
            n = r[6]
            require(r[0] in (2, 4, 5) and 1 <= n <= 5 and max(sources[:n]) < 5 and
                    all(x == 255 for x in sources[n:]) and r[13] < 2, "Demo source slots")
            actions.append(dict(command=r[0], actors=sources[:n], argument=r[7],
                                fields=r[8:13], all_targets=r[13]))
        return actions
    if name == "EndTransfers":
        transfers = list(iter_unpack("<HHH", data))
        require(all(n and not n % 2 and src+n <= 65536 and dst+n//2 <= 32768
                    for n, src, dst in transfers), "End screen DMA overflow")
        return transfers
    require(name == "EndObjects", "Unknown staff record")
    return [dict(x=x, y=y, tile=t, attributes=a) for x, y, t, a in iter_unpack("4B", data)]
