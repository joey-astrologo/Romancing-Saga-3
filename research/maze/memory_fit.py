"""Fit still-scene artwork using mirrored patterns and cross-tile edge error."""
import numpy as np
from . import palette


def contrast(v):
    """Include the mean of every 2x2 square alongside its individual pixels."""
    patch = v.reshape(-1, 4, 2, 4, 2, 3)
    local = patch.mean(axis=(2, 4))
    return np.concatenate([v, 2*local.reshape(len(v), -1)], axis=1)


def distance(x, y):
    return ((x*x).sum(axis=1)[:, None]+(y*y).sum(axis=1)[None, :]-2*np.einsum("ij,kj->ik", x, y))


def mirrors(patterns):
    return np.concatenate([patterns, patterns[:, :, ::-1], patterns[:, ::-1],
                           patterns[:, ::-1, ::-1]]).reshape(-1, 64)


def reduce_tiles(scene, tiles, rows, banks, shape, fixed, limit):
    h, w = shape
    # Train a small vocabulary of complete textures and silhouettes before
    # reducing individual cells. Blocks below are in art-space tile units.
    target = palette.vectors(banks, rows, tiles)
    pinned = set(fixed)
    anchors = list(fixed)

    def stamp(left, top, width, height, repeats=()):
        for j in range(height):
            for i in range(width):
                slot = (top+j)*w+left+i
                anchors.append(slot)
                for x, y in repeats:
                    dst = (y+j)*w+x+i
                    # Never tile across a distinct silhouette or a hand edit.
                    if (dst not in pinned and slot not in pinned
                            and np.mean((target[dst]-target[slot])**2) < 3):
                        tiles[dst], rows[dst] = tiles[slot], rows[slot]

    if scene == 1:
        # Preserve the diagonal wash at the edges of the paving.
        stamp(2, 6, 5, 5)
        stamp(6, 1, 5, 5)
        stamp(49, 11, 5, 5)
        stamp(24, 12, 6, 6)
        stamp(12, 25, 9, 5, [(38, 25)])
        stamp(31, 20, 5, 7)
    elif scene == 2:
        # Keep the backs of the chairs on both sides of the table.
        stamp(23, 18, 11, 3)
        stamp(22, 25, 12, 3)
    elif scene == 3:
        # Preserve a gradient across the left hedge, with repeated coherent
        # clumps instead of unrelated dark and bright 8-pixel squares.
        for j in range(8):
            stamp(3, 3+4*j, 4, 3, [(7, 3+4*j), (2, 4+4*j)])
        stamp(17, 10, 9, 6, [(39, 18), (15, 28)])
        stamp(20, 6, 3, 4, [(42, 14), (18, 24)])
        stamp(19, 17, 5, 5)
        stamp(41, 25, 5, 5)
        stamp(37, 8, 2, 5, [(47, 8), (57, 8)])
        stamp(17, 4, 4, 2)
        stamp(27, 26, 9, 3, [(51, 26)])
        stamp(31, 12, 4, 6)
        stamp(18, 22, 5, 2)
        stamp(22, 25, 3, 1)
    elif scene == 4:
        # Keep the walkway, masonry courses, red leaves and gaps in the rails.
        stamp(27, 7, 7, 5)
        stamp(27, 22, 7, 3, [(27, 25), (27, 28)])
        stamp(24, 12, 4, 4, [(28, 12), (32, 12), (36, 12)])
        stamp(27, 14, 3, 2)
        stamp(5, 0, 4, 2)
        stamp(18, 11, 5, 4)
        stamp(41, 7, 5, 4)
        stamp(41, 19, 10, 5)
        stamp(45, 13, 6, 4)
        stamp(20, 28, 5, 4)
        stamp(28, 19, 5, 3)
        stamp(47, 29, 4, 5)
        stamp(3, 22, 4, 4)
        stamp(17, 19, 4, 4)
        stamp(29, 31, 4, 2)
    colors = palette.vectors(banks, rows, tiles)
    features = contrast(colors)
    # A pinned motif may be used many more times than there are available tiles.
    seeds = {(int(rows[i]), tiles[i].tobytes()): i for i in anchors}
    chosen = np.unique(palette.representatives(features, list(seeds.values()), limit))
    patterns = tiles[chosen].reshape(-1, 8, 8)
    locked = np.isin(chosen, list(seeds.values()))
    # Average aligned samples in a cluster. Quantize only to its existing
    # palette, leaving authored patterns and isolated edges intact.
    for _ in range(2):
        variants = mirrors(patterns)
        samples = palette.vectors(banks, np.tile(rows[chosen], 4), variants)
        nearest = distance(features, contrast(samples)).argmin(axis=1)
        oriented = mirrors(tiles.reshape(-1, 8, 8)).reshape(4, len(tiles), 64)
        aligned = oriented[nearest//len(chosen), np.arange(len(tiles))]
        values = palette.vectors(banks, rows, aligned)
        sums = np.zeros((len(chosen), 192), dtype="f4")
        ids = nearest % len(chosen)
        np.add.at(sums, ids, values)
        count = np.bincount(ids, minlength=len(chosen))
        selected = ~locked & (count >= 2)
        mean = (sums[selected]/count[selected, None]).reshape(-1, 64, 1, 3)
        row = banks[rows[chosen[selected]], None, 1:]
        index = ((mean-row)**2).sum(axis=-1).argmin(axis=-1)+1
        patterns[selected] = index.reshape(-1, 8, 8)
    variants = mirrors(patterns)
    groups = np.tile(rows[chosen], 4)
    samples = palette.vectors(banks, groups, variants)
    costs = distance(features, contrast(samples))
    # Retain the most similar candidates. Refine against the residuals along
    # neighbouring borders, preserving real edges in the source.
    shortlist = np.argsort(costs, axis=1, kind='stable')[:, :16]
    cost = np.take_along_axis(costs, shortlist, axis=1)
    selection = shortlist[:, 0].copy()
    coords = np.arange(64).reshape(8, 8)
    sides = [coords[0], coords[-1], coords[:, 0], coords[:, -1]]
    sides = [(s[:, None]*3+np.arange(3)).ravel() for s in sides]
    y, x = np.indices(shape).reshape(2, -1)
    for _ in range(2):
        for side in (0, 1):
            ids = np.where(((x+y) & 1) == side)[0]
            residual = samples[selection]-colors
            score = cost[ids].copy()
            for k, (step, include) in enumerate(zip((-w, w, -1, 1), (y>0, y<h-1, x>0, x<w-1))):
                edge = sides[k]
                adj = (ids+step) % len(tiles)
                ideal = colors[ids][:, edge]+residual[adj][:, sides[k ^ 1]]
                patch = samples[:, edge][shortlist[ids]]
                error = ((patch-ideal[:, None])**2).sum(axis=2)
                score += error*include[ids, None]*2
            selection[ids] = shortlist[ids, score.argmin(axis=1)]
    output, groups = variants[selection], groups[selection]
    output[anchors], groups[anchors] = tiles[anchors], rows[anchors]
    return output, groups
