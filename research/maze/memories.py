"""8G1b2. Rework the five still scenes without rewriting the original comparisons."""
import json
import os

import numpy as np
from PIL import Image

from research import checked, require
from tools.resources import colors, tiles
from . import EDITS, OUTPUT, ROOMS, depth, memory_fit, native, review, verify, woodland
from .navigation import project

CELLS = {"d40ev1": (18, 58), "d40ev2": review.VIEWS["d40ev2"], "d40ev3": (16, 10),
         "d40ev4": (32, 59), "d40ev5": review.VIEWS["d40ev5"]}
PATCHES = EDITS.with_name("memory-edits.json")


def load(path):
    return json.loads(path.read_text())


def retouch(art, groups, banks, patch, priority=None):
    """Stable addresses in art space. Regenerate dining cutouts after painting."""
    require(isinstance(patch, dict) and set(patch) <= {"tiles", "palettes"}
            and all(isinstance(v, dict) for v in patch.values()), "Memory edit keys")
    for key, row in patch.get("palettes", {}).items():
        require(key in "1 2 3 4 5 6 7".split() and isinstance(row, list)
                and all(isinstance(c, list) for c in row) and row and row[0] == [0, 0, 0], "Palette row")
        colors.pack_colors(dict(rgb5=row), 16)
        banks[int(key)-1] = row
    n, h, w = groups.shape
    fixed = []
    for key, entry in patch.get("tiles", {}).items():
        coords = key.split("/")
        require(len(coords) == 3 and all(t.isdecimal() and str(int(t)) == t for t in coords), "Tile key")
        z, x, y = map(int, coords)
        require(z < n and x < w and y < h and isinstance(entry, dict)
                and set(entry) == ({"bank", "rows", "front"} if z else {"bank", "rows"})
                and type(entry["bank"]) is int and 1 <= entry["bank"] <= 7
                and isinstance(entry["rows"], list) and all(isinstance(s, str) for s in entry["rows"]),
                "Invalid memory tile "+key)
        tiles.planar(entry["rows"], 4)
        pattern = native.indices(entry["rows"]).ravel()
        if z:
            require(priority is not None and type(entry["front"]) is bool, "Scenery priority")
            priority[z, y, x] = entry["front"]
        else:
            require(pattern.all(), "Transparent ground")
            fixed.append(y*w+x)
        groups[z, y, x], art[z, y, x] = entry["bank"]-1, pattern
    return fixed


def editable(folder, art, groups, banks, priority=None):
    patches = {}
    for z, y, x in np.ndindex(groups.shape):
        rows = ["".join(tiles.DIGITS[i] for i in line) for line in art[z, y, x].reshape(8, 8)]
        t = dict(bank=int(groups[z, y, x])+1, rows=rows)
        if z:
            t["front"] = bool(priority[z, y, x])
        patches[f"{z}/{x}/{y}"] = t
    rows = {str(i+1): row.tolist() for i, row in enumerate(banks)}
    (folder/"editable.json").write_text(json.dumps({folder.parent.name: dict(tiles=patches, palettes=rows)}))


def motifs(folder, pinned):
    """Read the editable first-pass colors and patterns before tile substitution."""
    book = load(OUTPUT/(folder.name+"-tiles.json"))
    rows = load(OUTPUT/(folder.name+"-palettes.json"))
    banks = np.array([rows[str(i)] for i in range(1, 8)])
    keys = np.array(load(folder/"motifs.json"))
    h, w = keys.shape
    tiles8 = np.stack([native.indices(book[k]["rows"]).ravel() for k in keys.ravel()])
    groups = np.array([book[k]["bank"]-1 for k in keys.ravel()])
    return banks, tiles8.reshape(h, w, 64), groups.reshape(h, w), np.isin(keys, list(pinned))


def paintings(out, number, mask, banks, tiles8, groups, locked, patch):
    h, w = groups.shape
    fixed = np.flatnonzero(locked).tolist()
    fixed += retouch(tiles8[None], groups[None], banks, patch)
    full, edges = depth.split(mask)
    # Reserve a blank and at most one extra character per mixed cell in ev2.
    # Large organic silhouettes use a separate offline stencil until 8G1c.
    second = number == 2
    limit = 640-(1+int(edges.any(axis=2).sum()) if second else 0)
    require(limit > 0 and full.shape == groups.shape, "Edge budget or dimensions")
    art, groups = memory_fit.reduce_tiles(number, tiles8.reshape(-1, 64), groups.ravel(),
                                           banks, groups.shape, fixed, limit)
    art, groups = art.reshape(h, w, 64), groups.reshape(h, w)
    editable(out, art[None], groups[None], banks)
    return depth.stack(art, groups, full, edges, second)


def pair(a, b):
    require(a.size == b.size, "Comparison dimensions")
    side = Image.new("RGB", (a.width*2+4, a.height), "#907e64")
    side.paste(a)
    side.paste(b, (a.width+4, 0))
    return side


def hidden(sprite, xy, mask):
    x, y = xy
    rgba = np.array(sprite)
    blocked = mask[y:y+sprite.height, x:x+sprite.width] & (rgba[:, :, 3] != 0)
    rgba[blocked, 3] = 0
    return Image.fromarray(rgba), int(blocked.sum())


def errors(image, target):
    delta = np.asarray(image)-target
    # Difference of neighboring residuals across each interior 8-pixel seam.
    borders = np.concatenate([np.diff(delta, axis=d).swapaxes(0, d)[7::8].ravel() for d in (0, 1)])
    return [round(float(np.sqrt(np.mean(v**2))), 3) for v in (delta, borders)]


def preview(folder, out, info, rgb, sprite, source_mask, front):
    revised = Image.fromarray(rgb)
    revised.save(out/"scene.png")
    with Image.open(folder/"scene.png") as raw:
        source = raw.resize(revised.size, Image.Resampling.LANCZOS)
    with Image.open(folder/"sfc.png") as raw:
        before = raw.copy()
    with Image.open(folder/"unlimited.png") as raw:
        target = np.array(raw, dtype=float)
    cell = CELLS[folder.name]
    x, y = project(cell, info["navigation"]["offset"], 8)
    left, top = min(max(x-124, 0), revised.width-256), min(max(y-116, 0), revised.height-224)
    xy = (x-8, y-24)
    view = dict(box=[left, top, 256, 224], cell=list(cell), sprite=list(xy))
    require(info.get("view", view) == view, "8G1b framing changed")
    stats = dict(view=view, marker_pixels=int(np.count_nonzero(np.asarray(sprite)[:, :, 3])),
                 mask_pixels=int(source_mask.sum()), front_pixels=int(front.sum()),
                 mask_overlap=int((source_mask & front).sum()))
    for label, mask, image in [("source-", source_mask, source), ("", front, revised)]:
        figure, covered = hidden(sprite, xy, mask)
        stats[label+"hidden"] = covered
        figure.save(out/(label+"figure.png"))
        overlay = Image.new("RGBA", revised.size, (51, 212, 255))
        overlay.putalpha(Image.fromarray(mask.astype("u1")*122))
        overlay.save(out/(label+"mask.png"))
        if label == "":
            Image.fromarray(mask).save(out/"priority.png")
        image.paste(figure, xy, figure)
    for label, image in (("before", before), ("after", Image.fromarray(rgb))):
        stats[label+"_rms"], stats[label+"_seam_rms"] = errors(image, target)
    before.paste(sprite, xy, sprite)
    box = (left, top, left+256, top+224)
    pair(before, revised).save(out/"comparison.png")
    pair(before.crop(box), revised.crop(box)).save(out/"before-after.png")
    pair(source.crop(box), revised.crop(box)).save(out/"viewport.png")
    if folder.name == "d40ev2":
        x, y = xy
        detail = (x-32, y-8, x+56, y+48)
        # Hold the fitted picture constant. Only the chair back should change.
        flat = Image.fromarray(rgb)
        flat.paste(sprite, xy, sprite)
        crop = pair(flat.crop(detail), revised.crop(detail))
        crop.resize((crop.width*4, crop.height*4), Image.Resampling.NEAREST).save(out/"chairs.png")
    return stats


def convert(name, info, sprite, forest, pinned, patch):
    folder = OUTPUT/name
    out = folder/"revised"
    out.mkdir(exist_ok=True)
    mask = depth.coverage(folder, info)
    banks, tiles8, rows, locked = motifs(folder, pinned)
    if name == "d40ev5":
        require(isinstance(patch, dict) and isinstance(patch.get("tiles", {}), dict), "Memory edit keys")
        art, groups, priority, edges = woodland.clearing(
            forest[0], mask, banks, tiles8, rows, locked, len(patch.get("tiles", {})))
        retouch(art, groups, banks, patch, priority)
        editable(out, art, groups, banks, priority)
        edges &= (art[1] != 0) & ~priority[1, :, :, None]
        extra = depth.stencil(edges)
    else:
        art, groups, priority, extra = paintings(out, int(name[-1]), mask, banks, tiles8, rows, locked, patch)
    stats = depth.export(out, art, groups, banks, priority, extra)
    grid = info["navigation"]["grid"]
    stats["wram"] = grid[0]*grid[1]*5//2+stats["plane_wram"]+len(extra)
    require(stats["wram"] <= 65536 and stats["upload"] <= 20480, "Field model overflow")
    rgb, front = verify.read_scene(out, stats, groups.shape[1:])
    expected, high = depth.compose(art, groups, banks, priority)
    expected_front = (high | depth.pixels(edges)) if name == "d40ev5" else mask
    require(np.array_equal(rgb, expected) and np.array_equal(front, expected_front),
            "Packed art or priority changed")
    stats.update(preview(folder, out, info, rgb, sprite, mask, front))
    stats.update(before_packed=info["conversion"]["packed"], edits=len(patch.get("tiles", {})))
    if name == "d40ev5":
        counts = np.count_nonzero(art[1], axis=2)
        stats.update(scenery_cells=int((counts > 0).sum()), scenery_pixels=int(counts.sum()),
                     cutout_cells=int(((counts > 0) & (counts < 64)).sum()),
                     palette_edits=len(patch.get("palettes", {})))
    return stats


def generate(rooms, rom, pinned, summary):
    forest = woodland.opening(rom)
    sprite = native.actor(rom)
    changes = load(PATCHES) if PATCHES.exists() else {}
    require(isinstance(changes, dict) and set(changes) <= set(CELLS), "Unknown memory")
    report = {}
    for name in CELLS:
        row = convert(name, rooms[name], sprite, forest, pinned, changes.get(name, {}))
        report[name] = row
        print(name, row["tiles"], "tiles,", row["packed"], "bytes,", row["hidden"], "marker pixels hidden")
    result = dict(forest=forest[-1], rooms=report)
    if "packed_with_sharing" in summary:
        result["packed_with_sharing"] = summary["packed_with_sharing"]+sum(
            r["packed"]-r["before_packed"] for r in report.values())
    (OUTPUT/"memories.json").write_text(json.dumps(result, indent=2, sort_keys=True)+"\n")
    review.viewer(OUTPUT, {name: rooms[name] for name in ROOMS}, report)


if __name__ == "__main__":
    os.umask(0o077)
    data = load(OUTPUT/"inventory.json")
    pinned = load(EDITS).get("tiles", {}) if EDITS.exists() else {}
    generate(data["rooms"], checked("build/rs3.sfc").read_bytes(), pinned, data["summary"])
