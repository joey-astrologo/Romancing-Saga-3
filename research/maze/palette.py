"""Deterministic tile-local assignment to seven shared RGB555 rows."""
import numpy as np
from PIL import Image, ImageFilter

from research import require
from tools.resources import colors


def blocks(array, edge):
    h, w = array.shape[:2]
    require(h % edge == w % edge == 0, "Incomplete tile")
    return array.reshape(h//edge, edge, w//edge, edge, -1).transpose(0, 2, 1, 3, 4).reshape(
        -1, edge*edge, array.shape[2])


def assemble(cells, columns):
    return cells.reshape(-1, columns, 8, 8, 3).transpose(0, 2, 1, 3, 4).reshape(-1, columns*8, 3)


def grade(scene):
    """Keep dark voids flat, open up shadow detail, sharpen thin architectural lines."""
    width, height = scene.size
    image = scene.resize((width*4//9, height*4//9), Image.Resampling.LANCZOS)
    image = image.filter(ImageFilter.UnsharpMask(radius=0.75, percent=45, threshold=3))
    # Continuous lift around the dark flat fills at 16 and 24. Preserve highlights.
    a = np.asarray(image).astype(np.int32)
    v = a.max(axis=2, keepdims=True)
    lift = np.minimum(np.maximum(0, v-24)//2, (255-v)//7)
    return np.minimum(255, a + (a*lift)//np.maximum(v, 1)).astype("u1")


def display(rgb5):
    rgb5 = np.asarray(rgb5, dtype="u1")
    return (rgb5 << 3) | (rgb5 >> 2)


def distance(a, b):
    # Squared distance in integer RGB555, green receives extra weight.
    r, g, blue = (a[:, i, None]-b[None, :, i] for i in range(3))
    return 2*r*r + 3*g*g + blue*blue


def fit_row(samples, weights):
    """Weighted farthest seeds followed by integer Lloyd refinement."""
    centers = [samples[weights.argmax()]]
    best = np.full(len(samples), 1 << 20)
    for _ in range(14):
        best = np.minimum(best, distance(samples, centers[-1][None, :])[:, 0])
        centers.append(samples[(best*np.sqrt(weights)).argmax()])
    centers = np.array(centers)
    for _ in range(6):
        labels = distance(samples, centers).argmin(axis=1)
        for i in range(15):
            mask = labels == i
            if mask.any():
                centers[i] = np.rint(np.average(samples[mask], axis=0, weights=weights[mask]))
    return centers[np.argsort(centers @ [2, 3, 1], kind="stable")]


def assign(samples, ids, palette):
    costs, pixels = [], []
    for row in palette[:, 1:]:
        distances = distance(samples, row)
        costs.append(distances.min(axis=1)[ids].sum(axis=1))
        pixels.append(distances.argmin(axis=1)+1)
    groups = np.argmin(costs, axis=0)
    return groups, np.array(pixels, dtype="u1")[groups[:, None], ids]


def fit(tiles, overrides):
    """Each distinct motif gets a vote. A huge solid background cannot drown out a lamp."""
    a = (tiles.astype(np.int32)*31+127)//255
    vals, inverse = np.unique(a.reshape(-1, 3) @ [1, 32, 1024], return_inverse=True)
    samples = (vals[:, None] >> [0, 5, 10]) & 31
    ids = inverse.reshape(-1, 64)
    features = np.hstack((a.mean(axis=1), a.std(axis=1), a.max(axis=1)*0.6))
    seeds = [features[0]]
    for _ in range(6):
        d = np.array([((features-p)**2).sum(axis=1) for p in seeds])
        seeds.append(features[d.min(axis=0).argmax()])
    for _ in range(6):
        groups = np.argmin([((features-p)**2).sum(axis=1) for p in seeds], axis=0)
        for k in range(7):
            if (groups == k).any():
                seeds[k] = features[groups == k].mean(axis=0)
    palette = np.zeros((7, 16, 3), dtype=np.int32)
    for _ in range(4):
        for k in range(7):
            if not (groups == k).any():
                continue
            weights = np.bincount(ids[groups == k].ravel(), minlength=len(vals))
            keep = weights > 0
            palette[k, 1:] = fit_row(samples[keep], weights[keep]**0.7)
        groups, pixels = assign(samples, ids, palette)
    # Retouch after fitting. Do not let hand edits rearrange the palette or textural IDs.
    for key, row in overrides.items():
        require(key in "1 2 3 4 5 6 7".split() and isinstance(row, list) and len(row) == 16
                and all(isinstance(color, list) for color in row) and row[0] == [0, 0, 0],
                "Palette row or transparency")
        colors.pack_colors(dict(rgb5=row), 16)
        palette[int(key)-1] = row
    return palette, groups, pixels


def vectors(palette, groups, pixels):
    # All squared norms fit exactly in float32 at 5 bits per channel.
    return palette[groups[:, None], pixels].reshape(len(groups), -1).astype("f4")


def closest(vec, selection):
    """Choose in stable insertion order. Keep a modified tile even in a tie."""
    best = np.full(len(vec), np.inf, dtype="f4")
    choice = np.zeros(len(vec), dtype=np.int32)
    length = np.einsum("ij,ij->i", vec, vec)
    for i in selection:
        error = length+length[i]-2*np.einsum("ij,j->i", vec, vec[i])
        improve = error < best
        best[improve] = error[improve]
        choice[improve] = i
        choice[i] = i
    return choice, best


def representatives(vec, fixed, limit, *, refine=True):
    """Greedy coverage. Move nonfixed exemplars toward their cluster centers."""
    selected = list(dict.fromkeys(fixed))
    require(len(selected) <= limit, "Pinned edits exceed page budget")
    n = len(vec)
    if n <= limit:
        return np.arange(n)
    frozen = len(selected)
    length = np.einsum("ij,ij->i", vec, vec)
    choice, best = closest(vec, selected)
    while len(selected) < limit:
        p = int(best.argmax())
        if best[p] == 0:
            break
        selected.append(p)
        error = length+length[p]-2*np.einsum("ij,j->i", vec, vec[p])
        improve = error < best
        best[improve] = error[improve]
        choice[improve] = p
    if refine:
        for _ in range(2):
            for j in range(frozen, len(selected)):
                members = np.flatnonzero(choice == selected[j])
                if len(members) > 2:
                    subset = vec[members]
                    cost = ((subset-subset.mean(axis=0))**2).sum(axis=1)
                    selected[j] = members[cost.argmin()]
            choice, best = closest(vec, selected)
    return choice
