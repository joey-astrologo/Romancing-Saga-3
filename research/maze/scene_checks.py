"""Compare real Snes9x frames to the actor pixels and the source foreground.

Only the independent reference pass forces sprites forward. It runs from
an in-memory copy and cannot become a launcher image.
"""
from struct import pack
import numpy as np

from enhanced.tests import retro
from research import require
from . import allrooms, starts, third_checks, trials


def foreground_copy(raw,symbols):
    data = bytearray(raw)
    for label,room in (("CheckTemple",922),("TempleRoom",920)):
        pos = symbols[label]
        require(data[pos:pos+4]==pack("<BHB",0xc9,room,0xd0) and data[pos+5]==0xe0,
                "Scene priority comparison moved")
        # Keep the room test. On a match, branch directly to InFront.
        data[pos+5:pos+8] = pack("<Bh",0x82,symbols["InFront"]-pos-8)
    return bytes(data)


def sample(raw,seed,times,positions=None):
    run = retro.play(times[-1],trials.buttons(third_checks.TALK),
                     times if positions is not None else [],times,seed=seed,raw=raw)
    require(run["save"]==seed,"Scene observation changed SRAM")
    frames = []
    for t in times:
        if positions is not None:
            w = run["ram"][t]
            positions[t] = (trials.word(w,0xd9ea),trials.word(w,0xd9ec))
        w,h,stride,fmt = run["frames"][str(t)]
        require((w,h,fmt)==(256,224,2),"Expected Snes9x RGB565 field output")
        # Remove the extra green bit for comparison with SFC RGB555.
        frames.append(np.frombuffer(run["video"][t],"<u2").reshape(h,stride//2)[:,:w]&0xffdf)
    return frames


def check_stairs(positions):
    # Source cells, including the +4 horizontal margin. Check every pixel
    # between the two rails, not just the start and end of the descent.
    points = [p for i,p in enumerate(positions) if not i or p!=positions[i-1]]
    expected = ([(216,y) for y in range(72,81)] +
                [(x,80) for x in range(215,208,-1)] +
                [(208-i,80+i) for i in range(25)] +
                [(x,104) for x in range(183,151,-1)] +
                [(152,y) for y in range(105,161)])
    require(expected[0] in points,"Missing stair entrance")
    start = points.index(expected[0])
    require(points[start:start+len(expected)]==expected,"Temple walk left the stairs or landing")


def temple_reference(rgb,mask):
    """Reconstruct the two gold tips in pixel space before checking the ROM."""
    # The upper left tower borrows its twin's silhouette. Its own artwork
    # retains the gold that was lost in the lower pair during tile reduction.
    mask[48:96,56:72] = mask[48:96,144:160]
    tip = mask[144:152,56:72]
    gold = rgb[48:56,56:72]
    require(tip.sum()==18 and np.array_equal(tip,mask[48:56,56:72]) and
            np.array_equal(tip,mask[144:152,144:160]),"Bell outlines differ")
    require((gold[tip,0]>=gold[tip,1]).all() and (gold[tip,0]>gold[tip,2]).all(),
            "Temple tip has grass colors")
    for x in (56,144):
        rgb[144:152,x:x+16][tip] = gold[tip]


def check(raw,story,julian):
    ref = foreground_copy(raw,story.symbols)
    _,scene = allrooms.stage(allrooms.TEMPLE)
    rgb,mask = scene.reference
    temple_reference(rgb,mask)
    view = np.s_[13:237,44:300]
    rgb = rgb[view].astype("u2")
    bg = rgb[:,:,0]<<11 | rgb[:,:,1]<<6 | rgb[:,:,2]
    ground = mask[view]
    flight = ground.copy()
    flight[:104,:38] = False
    # On the landing the actor is south of the upper bell's stone base.
    # His head passes in front of it before he reaches the lower bell.
    landing = ground.copy()
    landing[48-13:96-13,136-44:168-44] = False
    cases = starts.cases(story.vm)
    result = {}
    # Exclude Temple text over the masonry. Check the Woodland conversation
    # including its text, approach and departure.
    for key,ranges in [("boy-away",[(1300,2226),(2360,2552),(2630,3108)]),
                       ("woods-away",[(1720,2210)])]:
        seed = starts.seed(julian,cases[key])
        frames = [t for first,end in ranges for t in range(first,end)]
        hidden = 0
        positions = {}
        for i in range(0,len(frames),400):
            times = frames[i:i+400]
            live = sample(raw,seed,times,positions if key=="boy-away" and times[-1]>=2630 else None)
            front = sample(ref,seed,times)
            for t,frame,flat in zip(times,live,front):
                wanted = flat
                if key=="boy-away":
                    layer = flight if 1900<=t<2226 else ground
                    if t>=2630:
                        x,y = positions[t]
                        if x<176 and 104<=y<136:
                            layer = landing
                    wanted = np.where(layer,bg,flat)
                    hidden += int(np.count_nonzero(wanted!=flat))
                require(np.array_equal(frame,wanted),f"Unexpected occlusion in {key} at {t}")
        require(key!="boy-away" or hidden>0,"Missing foreground coverage")
        if key=="boy-away":
            check_stairs(list(positions.values()))
        result[key] = dict(frames=len(frames),ranges=ranges,covered_pixels=hidden)
    return result
