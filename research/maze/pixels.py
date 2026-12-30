"""Cold check of Mesen output against the approved art and the actual moving OBJ."""
import json
import numpy as np
from PIL import Image

from research import require
from tools.resources import tiles
from . import OUTPUT, depth, native, ground


def reference(number, *, floor=None, offset=(0,0), hub=False, unlimited=False):
    """Use logical grid origins. Preserve the full reference and its offstage art."""
    name, filename = (floor, "shared.png") if floor else {341: ("d40ev2","revised/scene.png"), 885: ("d40in1","sfc.png"),
                      552: ("d40in12","shared.png"), 530: ("d40in12","shared.png")}[number]
    if unlimited:
        filename = "unlimited.png"
    folder = OUTPUT/name
    info = json.loads((folder/"room.json").read_text())
    w, h = [8*v for v in info["navigation"]["grid"]]
    w = 8*ground.WIDTHS.get(name,w//8)
    x, y = [8*v for v in info["navigation"]["offset"]]
    x, y = x-offset[0]*8, y-offset[1]*8
    require(x>=0 and y>=0, "Reference origin")
    with Image.open(folder/filename) as image:
        rgb = np.asarray(image) >> 3
    high = np.zeros(rgb.shape[:2], bool)
    if hub:
        high = depth.coverage(folder, info)
    if number == 341:
        with Image.open(folder/"revised/priority.png") as image:
            high = np.asarray(image, bool)
    if number == 530 or floor:
        high = depth.coverage(folder, info)
        if info["doors"]:
            with Image.open(folder/"doors.png") as image:
                high |= np.asarray(image.resize(high.shape[::-1], Image.Resampling.NEAREST))[:, :, 3] >= 128
    # Floor 11's logical bottom extends six rows beyond the source. The
    # exporter pads them with the dominant fill, which the camera can show.
    picture = np.full((h,w,3), rgb[0,0], dtype="u1")
    mask = np.zeros((h,w), bool)
    view = rgb[y:y+h,x:x+w]
    picture[:len(view),:view.shape[1]] = view
    mask[:len(view),:view.shape[1]] = high[y:y+h,x:x+w]
    return picture, mask


def actor(oam, video, palette, *, front=False):
    """Mode 1, OBSEL $23. One 32-square body and three 8-square foot pieces."""
    require(len(oam) == 544 and oam[512] == 2 and set(oam[17:512:4]) == {240}, "Unexpected OBJ")
    rgb = np.zeros((224, 256, 3), dtype="u1")
    mask = np.zeros(rgb.shape[:2], bool)
    above = np.zeros_like(mask)
    colors = np.frombuffer(palette, "<u2")
    for i in reversed(range(4)):
        x, y, k, attr = oam[4*i:4*i+4]
        require(attr in ((0x30,0x70) if front and i==0 else (0x20,0x60)) and k == (0,4,20,36)[i], "Unexpected Julian pattern")
        side = 1 if i else 4
        def char(j):
            return native.indices(tiles.pixels(video[32*j:32*j+32]))
        pix = np.block([[char(k+16*r+c) for c in range(side)] for r in range(side)])
        if attr & 64:
            pix = pix[:, ::-1]
        dy, dx = np.where(pix)
        X, Y = x+dx, (y+dy) % 256
        keep = (X < 256) & (Y < 224)
        pos = Y[keep], X[keep]
        values = colors[pix[dy[keep], dx[keep]]]
        # Terrain $24 lifts the body, while the three foot pieces retain priority 2.
        above[pos] = (attr & 0x30) == 0x30
        mask[pos] = True
        rgb[pos] = (values[:, None] >> [0,5,10]) & 31
    require(mask.any(), "Lost the moving sprite")
    return rgb, mask, above


def composite(ref, xy, pose):
    """The fixed 32-column dining grid wraps the right edge into its left margin."""
    x, y = xy
    rgb, high = ref
    require(0 <= x < rgb.shape[1] and 0 <= y and y+224 <= len(rgb), "Off-stage viewport")
    index = np.s_[y:y+224, np.arange(x,x+256) % rgb.shape[1]]
    figure, opaque, above = pose
    hidden = opaque & high[index] & ~above
    flat = np.where(opaque[:, :, None], figure, rgb[index])
    result = np.where(hidden[:, :, None], rgb[index], flat)
    return result, flat, int(hidden.sum()), int(opaque.sum())


def match(screen, ref, origin, recent, *, front=False):
    """Match a whole presented frame to one coherent hardware sample, never individual regions."""
    for t, registers, data in recent:
        xy = [base+((v+32768) % 65536-32768) for base,v in zip(origin, registers)]
        result, flat, hidden, total = composite(ref, xy, actor(*data,front=front))
        if np.array_equal(screen, result):
            return dict(sample=t, camera=xy, hidden=hidden, opaque=total), flat
    raise ValueError("Full-frame mismatch with the measured scroll and OBJ history")
