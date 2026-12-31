"""Fit scene silhouettes without changing any visible background pixel."""
from collections import defaultdict
import numpy as np

from research import require
from . import depth,ground,native,palette,verify


def display(r):
    rgb = mask = None
    # Native BG1 wins equal priority. Store the transparent overlay first.
    for layer in reversed(r.layers):
        img,alpha = verify.raster(r.pages,layer,r.palettes,with_indices=True)
        front = (layer&depth.HIGH!=0).repeat(8,0).repeat(8,1)
        if rgb is None:
            require(alpha.min()>0,"Hole in scene backing")
            rgb,mask = img>>3,front
        else:
            require(not (mask & (alpha!=0) & ~front).any(),"Backing over overlay")
            rgb[alpha!=0] = (img>>3)[alpha!=0]
            mask[alpha!=0] = front[alpha!=0]
    return rgb,mask


def fit(g,r,priority=None):
    source,mask = r.reference
    if len(r.layers)==2:
        r.layers.reverse()
    base = r.layers[0]
    initial,_ = display(r)
    y,x = np.indices(base.shape)
    dx,dy = np.subtract(g.nav["offset"],ground.OFFSETS[g.name])
    if r.bounds:
        a,b,c,d = r.bounds
        view = ((x>=a)&(x<=c)&(y>=b)&(y<=d)).repeat(8,0).repeat(8,1)
        require(np.array_equal(initial[view],source[view]),"Approved artwork changed")
    else:
        require(np.array_equal(initial,source),"Grid differs from approved artwork")

    # A scene pad outside the native camera can repeat an arbitrary fill
    # word. Keep the sampled mask on the actual picture.
    full,edges = depth.split(mask)
    if g.name=="d40ev2":
        r.layers[-1][~full] &= 0xdfff
    else:
        base &= 0xdfff
        base[full] |= depth.HIGH
    free = set(range(640))
    for layer in r.layers:
        free.difference_update((layer&1023).flat)
    walk = g.grid<30
    near = np.logical_or.reduce([np.roll(walk,(i,j),(0,1)) for i in range(-4,2) for j in range(-2,3)])
    cx,cy = g.check(ground.STARTS[g.name])
    if g.name!="d40ev2" and edges.any():
        _,ids = verify.raster(r.pages,base,r.palettes,with_indices=True)
        art = palette.blocks(ids[:,:,None],8).reshape(*base.shape,64)
        if len(r.layers)==1:
            r.layers.append(np.full_like(base,int(base[0,0])&0xdfff))
        back = r.layers[1]
        candidates = defaultdict(list)
        weight = defaultdict(int)
        for y,x in np.argwhere(edges.any(2)).tolist():
            edge,pattern = edges[y,x],art[y,x]
            require(not (edge & (pattern==0)).any(),"Uncovered canopy")
            area = int(edge.sum())
            delta = int((pattern!=0).sum())-area
            if area>=delta:
                base[y,x] |= depth.HIGH
            if delta and pattern.min() and (near[y,x] or priority and (x,y) in priority):
                tile = np.where(edge,pattern,0).astype("u1")
                data,word = native.encode([tile],[(int(base[y,x])>>10&7)-1],(1,1))
                if priority and (x,y) in priority:
                    weight[data] += 100000
                candidates[data].append((y,x,int(word[0,0])))
                weight[data] += min(area,delta)*(100 if abs(cx-x)<=1 and cy-3<=y<=cy else 1)
        chars = bytearray(r.chars())
        for i,tile in zip(sorted(free),sorted(candidates,key=lambda raw:-weight[raw])):
            chars[i*32:i*32+32] = tile
            for y,x,word in candidates[tile]:
                back[y,x] = int(base[y,x])&0xdfff
                base[y,x] = word|i|depth.HIGH
        r.pages = native.pack_pages(bytes(chars))
    image,high = display(r)
    require(np.array_equal(initial,image),"Foreground changed backdrop")
    error = (mask!=high)&near.repeat(8,0).repeat(8,1)
    r.art = dict(mixed=int(edges.any(2).sum()),mismatch=int(error.sum()),
                 foreground=int(mask.sum()),walkable=int(walk.sum()))
    r.reference = image,high
