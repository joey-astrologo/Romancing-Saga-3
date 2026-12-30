"""Offline ev5 art direction. Keep the first pass over field 592 grass and earth."""
from collections import Counter

import numpy as np
from PIL import Image, ImageDraw

from research import require
from tools.resources import background, blocks, colors, layouts, maps
from tools.resources.packing import Reader
from . import depth, native, palette
from .memory_fit import distance, mirrors

# In 8-pixel units on the 60 x 36 artwork. Centers and half-widths follow
# the beige footpaths in ev5. These change art only, never navigation.
TRAILS = (
    ((-3, 15, 2.8), (6, 16, 2.6), (14, 15, 2.5), (21, 13.6, 2.1),
     (25, 12.5, 2.1), (31, 11.5, 1.3), (38, 11.7, 1.2), (40, 13, 1.9)),
    ((22, 13.8, 1.35), (28, 15, 1.3), (33, 17, 2.25), (40, 16, 3.1),
     (44.7, 18, 2.9), (45, 21.5, 2.05)),
    ((40, 16, 2.1), (40, 10.8, 1.9), (39.5, 6, 1.1)),
    ((47.1, 3.3, 0.6), (47.6, 5.8, 1.8), (48.3, 8.5, 1.9), (55, 12, 2.35), (62, 12, 2.3)),
    ((41, 14, 1.7), (51, 15, 1.6), (56, 14, 2.4), (59, 19, 2), (62, 24, 1.25)),
    ((45, 22.3, 1.7), (45, 26, 1.9), (45.6, 30, 2.6), (45, 34, 2.7), (54.6, 37.5, 2)),
    ((62, 27, 1.6), (56, 29, 2.15), (55, 33, 1.8)),
)

# The bg2/bg3 masks describe which pixels cover the actor. They omit
# scenery that always stays behind the actor. Trace those portions in
# 480x288 art pixels, independently of both priority and the tile grid.
OUTLINES = (
    # Northern treeline and roots
    ((16, 0), (31, 8), (34, 19), (40, 21), (34, 27), (42, 32), (42, 39), (46, 44),
     (50, 45), (56, 40), (62, 38), (68, 35), (80, 35), (86, 31), (93, 28), (100, 22),
     (112, 13), (106, 0)),
    ((120, 0), (125, 9), (135, 20), (144, 24), (154, 18), (164, 17), (165, 0)),
    ((171, 47), (190, 51), (211, 59), (210, 70), (195, 76), (185, 77), (177, 73)),
    ((277, 42), (294, 55), (323, 44), (322, 54), (311, 57), (303, 61), (293, 65),
     (287, 64), (283, 59)),
    ((312, 0), (332, 28), (348, 19), (356, 22), (365, 18), (375, 10), (378, 0)),
    ((418, 0), (412, 13), (412, 27), (425, 43), (431, 52), (448, 55), (450, 66),
     (460, 66), (464, 56), (479, 57), (479, 0)),
    # Moss shelf
    ((0, 40), (13, 45), (25, 44), (36, 49), (44, 58), (53, 54), (68, 56), (73, 54),
     (87, 57), (96, 50), (110, 53), (122, 47), (135, 49), (138, 56), (125, 64),
     (113, 72), (83, 75), (69, 90), (44, 94), (34, 90), (21, 82), (0, 84)),
    # Lower ledges, ravine and upper stair
    ((0, 157), (12, 155), (20, 158), (48, 159), (66, 154), (90, 165), (115, 157),
     (139, 152), (152, 154), (158, 165), (183, 182), (191, 181), (205, 176), (215, 157),
     (242, 159), (262, 174), (276, 178), (291, 191), (301, 190), (314, 192), (322, 188),
     (319, 171), (339, 165), (346, 162), (374, 163), (379, 169), (373, 183), (341, 183),
     (337, 192), (335, 207), (328, 214), (325, 287), (245, 287), (248, 254), (229, 231),
     (205, 218), (180, 224), (183, 248), (177, 252), (178, 287), (135, 287), (135, 270),
     (129, 266), (133, 257), (128, 250), (126, 245), (110, 243), (107, 248), (89, 246),
     (83, 253), (77, 252), (79, 244), (67, 241), (62, 224), (30, 190), (11, 190), (0, 183)),
    # Trees below the end of the foreground mask
    ((0, 181), (17, 187), (22, 205), (31, 213), (29, 224), (40, 227), (42, 239),
     (50, 246), (47, 261), (39, 267), (32, 280), (25, 280), (23, 286), (14, 285), (0, 275)),
    ((177, 229), (186, 213), (211, 203), (249, 193), (252, 219), (228, 244), (242, 252),
     (246, 266), (235, 276), (222, 286), (211, 286), (207, 275), (200, 272), (202, 255),
     (209, 247), (181, 245)),
    # East retaining wall, lower stair and trees
    ((374, 170), (387, 179), (390, 191), (400, 210), (405, 241), (409, 251), (422, 260),
     (443, 260), (458, 265), (461, 277), (452, 279), (431, 277), (411, 274), (399, 261),
     (394, 244), (389, 223), (380, 199)),
    ((385, 160), (418, 146), (438, 160), (431, 174), (412, 176), (414, 181), (404, 182),
     (403, 174), (390, 170)),
    ((438, 287), (443, 281), (450, 280), (454, 274), (463, 277), (469, 273), (471, 278),
     (477, 282), (479, 287)),
)

# Tree shadow centers and radii, also in art pixels.
SHADOWS = (
    (61, 34, 38, 14), (202, 62, 36, 20), (308, 55, 34, 16), (465, 58, 34, 19),
    (240, 150, 31, 19), (421, 167, 34, 20), (117, 237, 36, 18), (35, 266, 31, 19), (236, 276, 28, 16),
)


def opening(rom):
    """Read the original stamp dictionary and both layout programs without a replay cache."""
    ref = next(u.fields["map"] for u in maps.extract(rom) if 592 in u.fields["ids"])
    start = 0x39A800+ref["pages"]*5
    pages = list(rom[start:start+5])
    data = []
    for page in pages:
        addr = 0x39AD00+page*3
        p = int.from_bytes(rom[addr:addr+3], "little")
        entry = background.read_page(Reader(rom, p-0xC00000))
        data.extend(native.indices(pattern) for pattern in entry["tiles"])
    p = 0x3CF400+7*ref["palettes"]
    ids = colors.field_rows(ref["layout"] & 3, dict(indices=list(rom[p:p+7])))
    pal = b"".join(rom[0x2CA400+i*32:0x2CA420+i*32] for i in ids)
    rows = np.array(colors.colors(pal)["rgb5"], dtype=int).reshape(7, 16, 3)
    rows[:, 0] = 0
    source = next(u for u in blocks.extract(rom) if u.family == "BlockSets" and u.slot == ref["blocks"])
    stamps = unpack_stamps(blocks.pool(source.fields))
    info = dict(field=592, set=ref["blocks"], pages=pages, palettes=ids, stamps=len(stamps))
    for layer in ("primary", "secondary"):
        p = ref[layer]-0xC00000
        rd = Reader(rom, p)
        program = layouts.layout(rd)
        commands = program["commands"]
        uses = Counter(c["graphic"]["stamp"] for c in commands if "stamp" in c.get("graphic", {}))
        info[layer] = dict(cells=[program["width"], program["height"]], size=rd.p-p,
                           commands=len(commands), references=sum(uses.values()), stamps=len(uses))
    require(len(stamps) == 131 and len(data) == 640 and ref["blocks"] == 2, "Forest reference changed")
    return np.stack(data), rows, stamps, info


def unpack_stamps(raw):
    result, pos = [], 0
    while pos < len(raw):
        n = raw[pos]+1
        pos += 1
        require(pos+4*n <= len(raw), "Short expanded stamp")
        points = np.frombuffer(raw, dtype=[("word", "<u2"), ("xy", "u1")], count=n, offset=pos)
        x, y = points["xy"] >> 4, points["xy"] & 15
        words = np.zeros((int(y.max())+1, int(x.max())+1), dtype="<u2")
        words[y, x] = points["word"]
        require(np.all((words & 1023) < 640), "Unsupported source character")
        result.append(words[int(y.min()):, int(x.min()):])
        pos += 4*n  # three bytes per position and its terrain entry
    return result


def trail_distances(x, y):
    """Signed distance to varying-width paths, negative on the trail."""
    distance = np.full(x.shape, np.inf)
    for line in TRAILS:
        for (a, b, r), (c, d, s) in zip(line, line[1:]):
            dx, dy = c-a, d-b
            k = np.clip(((x-a)*dx+(y-b)*dy)/(dx*dx+dy*dy), 0, 1)
            edge = np.hypot(x-a-dx*k, y-b-dy*k)-(r+k*(s-r))
            distance = np.minimum(distance, edge)
    return distance


def terrain(tiles):
    """Recreate the revised ground without any field 592 scenery stamps."""
    h, w = 36, 60
    y, x = np.indices((h, w))
    rng = np.random.default_rng(592)
    grass = tiles[rng.choice([1, 2, 17, 18, 2, 1], size=(h, w))]
    soil = tiles[rng.choice([322, 323, 338, 339], size=(h, w))]
    u, v = np.indices((8, 8))
    px = x[:, :, None, None]+(v+0.5)/8
    py = y[:, :, None, None]+(u+0.5)/8
    dist = trail_distances(px, py)
    # Break up the road edge with a fixed, repeatable grass pattern.
    boundary = (grass.astype(int)-4)*0.22+0.26*np.sin(px*1.8+py*0.7)+0.14*np.sin(py*3.7-px)
    # The middle of a trail is light. Near an edge, break the earth up into
    # ochre specks, moss and shadow instead of outlining an 8x8 tile.
    edge = dist+boundary
    soil = np.where((edge > -0.4) & (soil >= 11),
                    np.where(soil == 12, 6, soil-2), soil)
    ground = np.where(edge < 0, soil, grass)
    return ground.reshape(h, w, 64)


def coverage(mask, pinned):
    """Keep individual leaves and branches. Only pinned motifs force a whole cell."""
    require(mask.shape == (288, 480) and pinned.shape == (36, 60), "Woodland geometry")
    background = Image.new("1", (480, 288))
    draw = ImageDraw.Draw(background)
    for outline in OUTLINES:
        draw.polygon(outline, fill=1)
    keep = mask | np.asarray(background)
    return palette.blocks(keep[:, :, None], 8).reshape(36, 60, 64) | pinned[:, :, None]


def density(mask, radius):
    """Fraction covered in a square centered on each art pixel, including at the map rim."""
    padded = np.pad(mask, radius, mode="edge")
    sums = np.pad(padded, ((1, 0), (1, 0))).cumsum(0).cumsum(1)
    n = 2*radius+1
    return (sums[n:, n:]-sums[:-n, n:]-sums[n:, :-n]+sums[:-n, :-n])/(n*n)


def shaded_ground(raw, keep):
    """Cast broken, tapered shadows on grass and soil before fitting either to tiles."""
    mask = depth.pixels(keep)
    y, x = np.indices(mask.shape)
    shade = 0.67*density(mask, 6)+0.46*density(mask, 15)
    for cx, cy, rx, ry in SHADOWS:
        dx = x-cx
        cast = 1.26-(dx/rx)**2-((y-cy+dx*0.23)/ry)**2
        shade = np.maximum(shade, cast)
    shade *= 0.92+0.065*np.sin(0.62*y+0.2*x)+0.075*np.sin(0.29*x+0.8*np.sin(0.61*y))
    levels = np.clip(3*shade+np.random.default_rng(592).random(mask.shape), 0, 3).astype("u1")
    # Field 592 indices to the original olive/ochre row, sun to deep shade.
    ramps = np.array([
        [0, 0, 0, 5, 7, 9, 9, 0, 0, 6, 0, 11, 12, 14, 15, 0],
        [0, 0, 0, 3, 5, 7, 7, 0, 0, 4, 0, 6, 8, 11, 12, 0],
        [0, 0, 0, 2, 3, 5, 5, 0, 0, 3, 0, 4, 6, 8, 11, 0],
        [0, 0, 0, 1, 2, 3, 3, 0, 0, 2, 0, 3, 4, 4, 6, 0],
    ], dtype="u1")
    painted = ramps[palette.blocks(levels[:, :, None], 8).reshape(raw.shape), raw]
    require(painted.all(), "Unmapped terrain color")
    return painted


def features(rgb, scenery):
    """Preserve local light and the contrast of leaf clusters even in a tight tile budget."""
    patches = [rgb]
    for width, weight in ((2, 2 if scenery else 3), (4, 6 if scenery else 7)):
        grid = rgb.reshape(len(rgb), 8//width, width, 8//width, width, 3)
        patches.append(weight*grid.mean((2, 4)).reshape(len(rgb), -1))
    if scenery:
        # Color alone tends to turn a bright, speckled crown into flat moss.
        patches.append(9*grid.std((2, 4)).reshape(len(rgb), -1))
        patches.append(18*rgb.reshape(len(rgb), 64, 3).std(1))
    # Use integer-valued distances so near ties don't hinge on summation order.
    return np.rint(np.concatenate(patches, axis=1)).astype("f8")


def fit(samples, rows, banks, limit, fixed=(), *, scenery=False):
    """Merge the least costly texture first, weighting repeats and considering all flips."""
    require(limit > 0 and len(samples), "No space for woodland textures")
    _, first, inverse, counts = np.unique(np.column_stack((samples, rows)), axis=0,
                                         return_index=True, return_inverse=True, return_counts=True)
    n = len(first)
    if n <= limit:
        return samples, rows
    inverse = inverse.ravel()
    locks = np.unique(inverse[list(fixed)])
    require(len(locks) <= limit, "Pinned woodland motifs exceed page budget")
    variants = mirrors(samples[first].reshape(n, 8, 8))
    groups = np.tile(rows[first], 4)
    vec = features(palette.vectors(banks, groups, variants), scenery)
    costs = distance(vec[:n], vec)
    nearest = costs.reshape(n, 4, n).min(1)
    np.fill_diagonal(nearest, np.inf)
    nearest[locks] = np.inf
    for _ in range(n-limit):
        drop = (nearest.min(1)*np.maximum(counts, 1)).argmin()
        counts[nearest[drop].argmin()] += counts[drop]
        counts[drop] = 0
        nearest[drop] = nearest[:, drop] = np.inf
    # Resolve directly against the survivors to avoid chains of substitutions.
    costs[:, np.tile(counts == 0, 4)] = np.inf
    best = costs.argmin(1)
    best[counts > 0] = np.flatnonzero(counts)
    return variants[best[inverse]], groups[best[inverse]]


def touchups(opaque, anchors):
    """Only refit solid 8x8 cells around the four southern and eastern tree groups."""
    area = np.zeros_like(opaque)
    area[18:36, 23:34] = True  # trees beside the central cleft
    area[19:32, 14:24] = True  # moss and diagonal ledge
    area[20:33, 4:18] = True   # western grove
    area[11:24, 47:58] = True  # tree east of the steps
    return area & opaque & ~anchors


# Restore these motifs directly from the palette-fit art, in (x, y) tile units.
# Earlier entries take precedence if private edits leave fewer free patterns.
DETAILS = (
    (51, 21), (51, 18), (50, 18), (49, 19),  # east trunk and low leaves
    (27, 25), (28, 25),                       # branch over the central trunk
    (17, 27), (18, 27), (19, 27),            # diagonal rock lip
    (6, 23), (7, 23), (7, 24),                # outline against the western bank
    (9, 28), (17, 24),                        # roots and moss
)


def refine_groves(source, source_rows, art, rows, banks, area):
    """Trade only local patterns for detail. Keep shared graphics and cutouts intact."""
    # Palette changes and flips do not cost a new character. A pattern referenced
    # even once outside the work area must remain in the catalog.
    opaque = art.all(axis=2)
    keys = np.array([native.canonical(t)[0] for t in art[opaque]], dtype="V64")
    unique, inverse = np.unique(keys, return_inverse=True)
    ids = np.full(rows.shape, -1)
    ids[opaque] = inverse.ravel()
    shared, first = np.unique(ids[opaque & ~area], return_index=True)
    available = len(unique)-len(shared)
    restore = [(x, y) for x, y in DETAILS if area[y, x]][:available]
    if not restore:
        return
    x, y = np.array(restore).T
    textures = np.concatenate((art[opaque & ~area][first], source[y, x]))
    exact = (art == source).all(axis=2) & (rows == source_rows)
    change = area & ~(exact & np.isin(ids, shared))
    art[y, x], rows[y, x] = source[y, x], source_rows[y, x]
    change[y, x] = False
    if not change.any():
        return

    # Compare existing characters in all seven palette rows. Favor the current
    # tile when the improvement is small, then check joins with its neighbors.
    variants = mirrors(textures.reshape(-1, 8, 8))
    patterns = np.tile(variants, (len(banks), 1))
    groups = np.repeat(np.arange(len(banks)), len(variants))
    colors = palette.vectors(banks, groups, patterns)
    target = banks[source_rows[:, :, None], source].astype("f4")
    current = banks[rows[:, :, None], art].astype("f4")
    # Double the individual pixel weight relative to coarse leaf contrast.
    reference = target[change].reshape(-1, 192)
    costs = distance(features(reference, True), features(colors, True))
    costs += distance(reference, colors)
    same = distance(current[change].reshape(-1, 192), colors) == 0
    costs[same] -= 2900
    choices = np.argsort(costs, axis=1, kind="stable")[:, :48]
    cost = np.take_along_axis(costs, choices, axis=1)
    best = match_edges(change, art, target, current, colors.reshape(-1, 64, 3), choices, cost)
    art[change], rows[change] = patterns[best], groups[best]


def match_edges(change, art, target, current, colors, choices, cost):
    """Favor continuous branches and ledges over visible tile borders and mirrored stripes."""
    best = choices[:, 0].copy()
    current[change] = colors[best]
    coords = np.arange(64).reshape(8, 8)
    sides = (coords[0], coords[-1], coords[:, 0], coords[:, -1])
    yy, xx = np.where(change)
    # Alternate checkerboard halves so adjacent tiles never update together.
    for _ in range(3):
        for parity in (0, 1):
            sel = np.flatnonzero((xx+yy) % 2 == parity)
            y, x = yy[sel], xx[sel]
            score = cost[sel].copy()
            for k, (dy, dx) in enumerate(((-1, 0), (1, 0), (0, -1), (0, 1))):
                edge, other = sides[k], sides[k ^ 1]
                adj = np.clip(y+dy, 0, art.shape[0]-1), np.clip(x+dx, 0, art.shape[1]-1)
                inside = (adj[0] != y) | (adj[1] != x)
                visible = (art[adj][:, other] != 0) & inside[:, None]
                neighbor = current[adj][:, other]
                patch = colors[:, edge][choices[sel]]
                # Follow genuine changes across ledges, but soften false seams.
                delta = target[y, x][:, edge]-target[adj][:, other]
                error = patch-neighbor[:, None]-0.75*delta[:, None]
                score += 11*((error**2)*visible[:, None, :, None]).sum((2, 3))
                score += 20000*(patch == neighbor[:, None]).all((2, 3))*inside[:, None]
            best[sel] = choices[sel, score.argmin(axis=1)]
            current[y, x] = colors[best[sel]]
    return best


def clearing(tiles, mask, banks, first, rows, pinned, reserve=0):
    """Use the original palette-fit motifs before the first pass substituted tiles."""
    keep = coverage(mask, pinned)
    opaque = keep.all(axis=2)
    scenery = np.where(keep, first, 0)
    # Every mixed tile is exact. Count those tiles and the shared transparent
    # blank before spending any character slots on repeatable interior textures.
    outlines = len({native.canonical(t)[0] for t in scenery[~opaque]})
    ground_limit = 80
    limit = 640-outlines-ground_limit-reserve
    # Keep a few distinct rock textures, stair treads and exposed trunk bases.
    anchors = pinned.copy()
    anchors[30:35:2, [17, 18, 19, 38, 39]] = True
    anchors[21, 42:47] = anchors[33, 52:57] = True
    anchors[6, 35:39] = anchors[7, 36] = anchors[6:9, 22:26] = True
    fixed = np.flatnonzero(anchors[opaque])
    source_rows = rows
    rows = rows.copy()
    scenery[opaque], rows[opaque] = fit(first[opaque], rows[opaque], banks, limit, fixed, scenery=True)
    refine_groves(first, source_rows, scenery, rows, banks, touchups(opaque, anchors))
    rows[~keep.any(axis=2)] = 0

    raw = shaded_ground(terrain(tiles), keep)
    ground_rows = np.full_like(rows, 4)
    ground = np.empty_like(raw)
    ground[~opaque], _ = fit(raw[~opaque], ground_rows[~opaque], banks, ground_limit)
    ground[opaque] = ground[~opaque][0]
    full, edges = depth.split(mask)
    priority = np.stack([np.zeros_like(full), full])
    return np.stack([ground, scenery]), np.stack([ground_rows, rows]), priority, edges
