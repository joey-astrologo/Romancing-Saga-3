"""Offline staging. Model whole-tile priority separately from fractional coverage."""
from struct import pack

import numpy as np
from PIL import Image

from research import require
from tools.resources import colors
from . import native, palette

HIGH = 0x2000


def coverage(folder, info):
    """Test a figure behind both mask layers. No assumptions about actor sorting."""
    w, h = [i//18*8 for i in info["canvas"]]
    mask = np.zeros((h, w), bool)
    for layer in info["layers"]:
        key = layer["name"]
        if key in ("bg2", "bg3"):
            with Image.open(folder/(key+".png")) as img:
                require(img.size == tuple(info["canvas"]) and img.mode == "L", "Mask dimensions")
                mask |= np.asarray(img.resize((w, h), Image.Resampling.NEAREST)) >= 128
    return mask


def split(mask):
    h, w = mask.shape
    bits = palette.blocks(mask[:, :, None], 8).reshape(h//8, w//8, 64)
    full = bits.all(axis=2)
    return full, bits & ~full[:, :, None]


def stencil(edges):
    """Offline only. Row-major position and eight one-bit rows per mixed tile."""
    return b"".join(pack("<H", i)+np.packbits(row).tobytes()
                    for i, row in enumerate(edges.reshape(-1, 64)) if row.any())


def stack(base, groups, full, edges, second):
    if not second:
        return base[None], groups[None], full[None], stencil(edges)
    # Copy colors from the fitted base so putting the extra layer over it
    # leaves the picture unchanged everywhere outside the figure.
    return (np.stack([base, np.where(edges, base, 0)]), np.stack([groups, groups]),
            np.stack([full, edges.any(axis=2)]), b"")


def pixels(tiles):
    h, w, _ = tiles.shape
    return tiles.reshape(h, w, 8, 8).transpose(0, 2, 1, 3).reshape(h*8, w*8)


def compose(art, groups, banks, priority):
    h, w = groups.shape[1:]
    rgb = np.zeros((8*h, 8*w, 3), dtype="u1")
    high = np.zeros((8*h, 8*w), dtype=bool)
    for layer, rows, front in zip(art, groups, priority):
        visible = pixels(layer) != 0
        plane = palette.assemble(palette.display(banks[rows[:, :, None], layer]), w)
        rgb[visible] = plane[visible]
        high[visible] = front.repeat(8, 0).repeat(8, 1)[visible]
    return rgb, high


def export(folder, art, groups, banks, priority, extra):
    """One shared set of pages and colors across the planes. No cartridge writes."""
    n, h, w = groups.shape
    require(1 <= n <= 2 and art.shape == (n, h, w, 64) and priority.shape == groups.shape
            and np.all(art[0]) and banks.shape == (7, 16, 3) and not banks[:, 0].any(), "Layer geometry")
    pal = colors.pack_colors(dict(rgb5=banks.reshape(-1, 3).tolist()), 112)
    require(colors.colors(pal)["rgb5"] == banks.reshape(-1, 3).tolist(), "Palette readback")
    chars, flat = native.encode(art.reshape(-1, 64), groups.ravel(), (n*h, w))
    refs = flat.reshape(groups.shape)
    refs[priority] |= HIGH
    files = {"colors.pal": pal, "pages.rle": native.pack_pages(chars), "edges.bin": extra}
    expected = palette.assemble(palette.display(banks[groups[:, :, :, None], art]), w)
    require(np.array_equal(native.decode(chars, flat, pal), expected), "Layer color mismatch")
    for i, plane in enumerate(refs):
        blob, dims = native.program(plane)
        files[f"plane{i}.layout"] = blob
    for filename, data in files.items():
        (folder/filename).write_bytes(data)
    page_count = (len(chars)+4095)//4096
    return dict(tiles=len(chars)//32, planes=n, rows=len(np.unique(groups)), cgram=len(pal),
                high_words=int(priority.sum()), upload=page_count*4096, plane_dimensions=dims,
                plane_wram=n*2*dims[0]*dims[1], packed=sum(map(len, files.values())),
                payload={k: len(v) for k, v in files.items()})
