"""Run from the repository root with python3 -B -m research.maze."""
from collections import Counter, defaultdict
from hashlib import sha256
import json
import os
from zlib import compress

import numpy as np
from PIL import Image

from research import checked, require
from research.floors import maps
from tools.resources import colors, tiles
from . import OUTPUT, EDITS, ROOMS, memories, native, palette, review
from .navigation import navigation, script_entries
from .source import archive, Effects, scenery, terrain_table


def save(path, value):
    path.write_text(json.dumps(value, indent=2, sort_keys=True, allow_nan=False)+"\n")


def group(name):
    return "depths" if name.startswith("d40in") and name not in ("d40in1", "d40in22") else name


def motifs(rgb, size):
    return [sha256(a.tobytes()).hexdigest() for a in palette.blocks(np.asarray(rgb), size)]


def cells(array):
    return len({a.tobytes() for a in array})


def measure_mask(active):
    # Compare a bounding rectangle against a sparse set of changed words.
    y, x = np.where(active)
    if not x.size:
        return dict(active=0, rounded=0, extent=[0, 0])
    w, h = (int(a.max()-a.min()+1) for a in (x, y))
    rounded = 2*((w+31)//32*32)*((h+31)//32*32)
    return dict(active=len(x), rounded=rounded, extent=[w, h])


def scan(name, read, fx, floors, table, scripts, library, sources):
    folder = OUTPUT/name
    folder.mkdir(parents=True, exist_ok=True)
    info, rgb, active = scenery(name, read, fx, folder)
    nav = navigation(name, read, floors, table, info, folder, scripts)
    info.update(navigation=nav, overlay=measure_mask(active))
    base = motifs(rgb, 18)
    sources.update(base)
    info["static"] = dict(cells=len(base), unique18=len(set(base)), unique36=len(set(motifs(rgb, 36))),
                          colors=len(rgb.getcolors(1 << 24)), reused_cells=len(base)-len(set(base)))
    rgb.save(folder/"original.png", compress_level=2)
    image = review.staged(rgb, info, fx, folder)
    image.save(folder/"scene.png", compress_level=2)
    scaled = palette.grade(image)
    samples = palette.blocks(scaled, 8)
    # The ID includes the actual cell and its resampling neighborhood result.
    # Repainting one reusable motif does not depend on catalog order.
    keys = []
    for raw, sample in zip(motifs(image, 18), samples):
        key = group(name)+"-"+sha256(bytes.fromhex(raw)+sample.tobytes()).hexdigest()[:24]
        keys.append(key)
        library.setdefault(key, sample.copy())
    return info, keys


def edits(path, libraries):
    if not path.exists():
        return {}, {}
    obj = json.loads(path.read_text())
    require(isinstance(obj, dict) and set(obj) <= {"tiles", "palettes"}, "Edit file keys")
    corrections, rows = obj.get("tiles", {}), obj.get("palettes", {})
    require(isinstance(corrections, dict) and isinstance(rows, dict) and rows.keys() <= libraries.keys()
            and all(isinstance(group_rows, dict) for group_rows in rows.values()),
            "Unknown palette group")
    all_keys = {key for lib in libraries.values() for key in lib}
    require(corrections.keys() <= all_keys, "Stale motif ID, keep the edit file and rebase it")
    for key, patch in corrections.items():
        require(isinstance(patch, dict) and set(patch) == {"bank", "rows"}
                and isinstance(patch["rows"], list) and all(isinstance(s, str) for s in patch["rows"])
                and type(patch["bank"]) is int
                and 1 <= patch["bank"] <= 7, f"Invalid correction {key}")
        tiles.planar(patch["rows"], 4)
        require("0" not in "".join(patch["rows"]), "Opaque base requires indices 1..F")
    return corrections, rows


def train(label, library, corrections, overrides):
    ids = list(library)
    banks, groups, pixels = palette.fit(np.stack(list(library.values())), overrides)
    out = {}
    for i, key in enumerate(ids):
        if key in corrections:
            patch = corrections[key]
            groups[i] = patch["bank"]-1
            pixels[i] = native.indices(patch["rows"]).ravel()
        out[key] = dict(bank=int(groups[i])+1, rows=[
            "".join(tiles.DIGITS[v] for v in row) for row in pixels[i].reshape(8, 8)])
    save(OUTPUT/(label+"-tiles.json"), out)
    save(OUTPUT/(label+"-palettes.json"), {str(i+1): row.tolist() for i, row in enumerate(banks)})
    pal = colors.pack_colors(dict(rgb5=banks.reshape(-1, 3).tolist()), 112)
    require(colors.colors(pal)["rgb5"] == banks.reshape(-1, 3).tolist(), "Color mismatch")
    Image.fromarray(palette.display(banks)).resize((256, 112), 0).save(OUTPUT/(label+"-palette.png"))
    index = {k: i for i, k in enumerate(ids)}
    vectors = palette.vectors(banks, groups, pixels)
    common = None
    if label == "depths":
        # Four pages held across floors, one page available to each floor.
        chosen = palette.representatives(vectors, [], 512, refine=False)
        shared = list(dict.fromkeys(native.canonical(pixels[i])[0] for i in np.unique(chosen)))
        for pattern in pixels:
            if len(shared) == 512:
                break
            raw = native.canonical(pattern)[0]
            if raw not in shared:
                shared.append(raw)
        require(len(shared) == 512, "Short common library")
        chars, _ = native.encode([], [], (0, 0), shared)
        (OUTPUT/"common.rle").write_bytes(native.pack_pages(chars))
        common = (chosen, shared)
    return banks, groups, pixels, pal, index, vectors, common


def loss_map(path, target, actual):
    height, width = target.shape[0]//8, target.shape[1]//8
    diff = (target.astype(int)-actual)**2
    rms = diff.reshape(height, 8, width, 8, 3).mean(axis=(1, 3, 4))**0.5
    heat = np.zeros((height, width, 4), dtype="u1")
    heat[:, :, :3] = [255, 111, 25]
    heat[:, :, 3] = np.minimum(210, rms*12)
    Image.fromarray(heat).resize((8*width, 8*height), 0).save(path)
    return dict(substituted_cells=int((rms > 0).sum()), worst_cell_rms=round(float(rms.max()), 2),
                room_rms=round(float(diff.mean()**0.5), 2))


def project_plane(words, nav, folder):
    """Rebase an art plane into the original grid, retaining every margin exception."""
    w, h = nav["grid"]
    dx, dy = nav["offset"]
    y, x = np.indices(words.shape)
    x -= dx
    y -= dy
    visible = (x >= 0) & (y >= 0) & (x < w) & (y < h)
    fill = Counter(words.ravel().tolist()).most_common(1)[0][0]
    clipped = np.full((h, w), fill, dtype="<u2")
    clipped[y[visible], x[visible]] = words[visible]
    margin = (~visible) & (words != fill)
    patches = np.stack((x[margin], y[margin], words[margin]), axis=1).astype(int).tolist()
    restored = np.full(words.shape, fill, dtype="<u2")
    restored[visible] = clipped[y[visible], x[visible]]
    for a, b, ref in patches:
        restored[b+dy, a+dx] = ref
    require(np.array_equal(restored, words), "Lost art at grid boundary")
    blob, dims = native.program(clipped)
    require(dims == [w, h], "Unexpected grid rounding")
    (folder/"grid.layout").write_bytes(blob)
    save(folder/"margins.json", dict(fill=fill, patches=patches))
    return dict(words_outside_grid=len(patches), grid_layout_bytes=len(blob))


def shared_variant(folder, ids, lookup, book, locked, shape, target):
    banks, groups, pixels, pal, index, vectors, (chosen, shared) = book
    # The common pages already cover the nearest representative of each motif.
    # Extend that codebook with just the highest-error local motifs.
    subset, inverse = np.unique(np.concatenate([chosen[ids], ids]), return_inverse=True)
    fixed = np.unique(inverse.ravel()[:len(ids)]).tolist()
    locals_ = inverse.ravel()[len(ids):]
    extra = [int(locals_[i]) for i in locked if locals_[i] not in fixed]
    if len(extra) > 128:
        return dict(skipped="More than 128 local corrections")
    selected = palette.representatives(vectors[subset], fixed+extra, len(fixed)+128, refine=False)
    refs = subset[selected[locals_[lookup]]]
    chars, words = native.encode(pixels[refs], groups[refs], shape, shared)
    base = native.pack_pages(chars[:16384])
    path = OUTPUT/"common.rle"
    require(path.read_bytes() == base, "Nonidentical shared pages")
    layout, _ = native.program(words)
    local = native.pack_pages(chars[16384:])
    (folder/"fifth.rle").write_bytes(local)
    (folder/"shared.layout").write_bytes(layout)
    rgb = native.decode(chars, words, pal)
    require(np.array_equal(rgb, palette.assemble(palette.display(
        banks[groups[refs, None], pixels[refs]]), shape[1])), "Shared reconstruction")
    Image.fromarray(rgb).save(folder/"shared.png")
    return dict(common=len(base), extra=len(local), layout=len(layout), tiles=len(chars)//32,
                **loss_map(folder/"shared-loss.png", target, rgb))


def convert(name, info, keys, book, corrections, sprite, pool):
    folder = OUTPUT/name
    banks, groups, pixels, pal, index, vectors, common = book
    width, height = (i//18 for i in info["canvas"])
    shape = (height, width)
    ids, lookup = np.unique([index[k] for k in keys], return_inverse=True)
    lookup = lookup.ravel()
    changes = {index[k] for k in corrections if k in index}
    locked = [i for i, v in enumerate(ids) if v in changes]
    # Never introduce texture into the large featureless void.
    mode = int(np.bincount(lookup).argmax())
    if (lookup == mode).sum() > len(lookup)//4 and mode not in locked:
        locked.append(mode)
    rows, patterns = groups[ids], pixels[ids]
    exact_count = len({native.canonical(t)[0] for t in patterns})
    choice = (np.arange(len(ids)) if exact_count <= 640 else
              palette.representatives(vectors[ids], locked, 640, refine=common is None))
    refs = choice[lookup]
    target = palette.assemble(palette.display(banks[rows[lookup, None], patterns[lookup]]), width)
    chars, words = native.encode(patterns[refs], rows[refs], shape)
    fields, dimensions = native.program(words)
    blobs = {"tiles.chr": chars, "colors.pal": pal, "plane.map": words.tobytes(),
             "pages.rle": native.pack_pages(chars), "plane.layout": fields}
    for filename, data in blobs.items():
        (folder/filename).write_bytes(data)
    save(folder/"motifs.json", [keys[i:i+width] for i in range(0, len(keys), width)])
    rendered = native.decode((folder/"tiles.chr").read_bytes(),
                             np.fromfile(folder/"plane.map", "<u2").reshape(shape),
                             (folder/"colors.pal").read_bytes())
    expected = palette.assemble(palette.display(banks[rows[refs, None], patterns[refs]]), width)
    require(np.array_equal(expected, rendered), "Tile/palette/map round trip")
    Image.fromarray(target).save(folder/"unlimited.png")
    loss = loss_map(folder/"loss.png", target, rendered)
    projection = project_plane(words, info["navigation"], folder)
    pool.update(chars[i:i+32] for i in range(0, len(chars), 32))
    grid_area = np.prod(info["navigation"]["grid"]).item()
    count = len(chars)//32
    occupied = 4096*((count+127)//128)
    packed = len(blobs["pages.rle"])+len(fields)+len(pal)
    info["conversion"] = dict(pool=group(name), shapes=len(ids), assigned_rows=len(set(rows[refs])),
        unique_index_patterns=cells(patterns), exact_flip_tiles=exact_count, tiles=count,
        reuse=len(refs)-count, **loss, **projection,
        palette_luminance=native.levels(palette.display(banks[:, 1:])),
        payload={k: len(v) for k, v in blobs.items()}, packed=packed,
        deflate_reference=len(compress(chars+pal+words.tobytes(), 9)), plane_dimensions=dimensions,
        padded_page_upload=occupied, full_catalog_upload=20480, cgram=224,
        plane_wram=2*dimensions[0]*dimensions[1], projected_single_wram=grid_area*9//2,
        projected_double_wram=grid_area*13//2, plane_plus_grid_wram=grid_area*5//2+2*dimensions[0]*dimensions[1])
    if common:
        info["shared"] = shared_variant(folder, ids, lookup, book, locked, shape, target)
    review.compare(name, folder, info, Image.fromarray(rendered), sprite)
    save(folder/"room.json", info)
    print(f"{name:9} {exact_count:4} -> {count:3} tiles, {packed:6} B, {loss['substituted_cells']} substitutions",
          flush=True)


def main():
    os.umask(0o077)
    rom = checked("build/rs3.sfc").read_bytes()
    checked("build/english/english/rs3.sfc")
    floors, _ = maps()
    scripts = script_entries()
    table = terrain_table()
    OUTPUT.mkdir(parents=True, exist_ok=True)
    sprite = native.actor(rom)
    sprite.save(OUTPUT/"scale.png")
    reference = native.reference(rom, OUTPUT)
    records, ids = {}, {}
    sources, pool = Counter(), Counter()
    libraries = defaultdict(dict)
    with archive() as read:
        fx = Effects(read)
        for name in ROOMS:
            records[name], ids[name] = scan(name, read, fx, floors, table, scripts[name],
                                             libraries[group(name)], sources)
        save(OUTPUT/"effects.json", fx.models)
    corrections, overrides = edits(EDITS, libraries)
    for label, library in libraries.items():
        book = train(label, library, corrections, overrides.get(label, {}))
        for name in ROOMS:
            if group(name) == label:
                convert(name, records[name], ids[name], book, corrections, sprite, pool)
    summary = dict(reference=reference, source_total=sum(sources.values()), source_distinct=len(sources),
                   distinct_characters=len(pool), motifs={k: len(v) for k, v in libraries.items()},
                   corrections=len(corrections), packed=sum(r["conversion"]["packed"] for r in records.values()))
    shared = [v["shared"] for v in records.values() if "shared" in v]
    if all("common" in s for s in shared):
        other = sum(r["conversion"]["packed"] for r in records.values() if "shared" not in r)
        summary["packed_with_sharing"] = other+shared[0]["common"]+224+sum(
            s["extra"]+s["layout"] for s in shared)
    save(OUTPUT/"inventory.json", dict(summary=summary, rooms=records))
    memories.generate(records, rom, corrections, summary)
    print(OUTPUT/"index.html", summary)


if __name__ == "__main__":
    main()
