"""Private walking trial. Retain foreground silhouettes and soft light boundaries."""
from collections import defaultdict

import numpy as np

from research import require
from tools.resources import colors
from . import board, depth, ground, memory_fit, native, palette, pixels, verify


def swatches(room):
    return np.array(colors.colors(room.palettes)["rgb5"]).reshape(7,16,3)


def backing_tiles(room, edges, rgb, need):
    """Spend the hub's approximation budget only underneath mixed silhouettes.

    A tile used exclusively in mixed cells can give up its slot if every
    exposed fragment has an adequate match among the opaque tiles. Score
    all flips and palette choices only where the actor may see the backing.
    """
    base, = room.layers
    mixed = edges.any(axis=2)
    ids = base & 1023
    fixed = np.unique(ids[~mixed])
    patterns = np.stack([native.indices(t) for _,page in board.pages(room.pages) for t in page])
    variants = memory_fit.mirrors(patterns[fixed])
    rows = np.repeat(np.arange(7),len(variants))
    samples = palette.vectors(swatches(room), rows, np.tile(variants,(7,1)))
    candidates = defaultdict(list)
    for y,x in np.argwhere(mixed):
        i = ids[y,x]
        if i in fixed:
            continue
        delta = (samples-rgb[y,x].ravel()) * (~edges[y,x]).repeat(3)
        loss = np.einsum("ij,ij->i",delta,delta)
        best = loss.argmin()
        flip,slot = divmod(int(best)%len(variants),len(fixed))
        word = flip<<14 | (int(rows[best])+1)<<10 | int(fixed[slot])
        candidates[i].append((int(loss[best]),y,x,word))
    require(0<=need<=len(candidates),"Insufficient hub backing patterns")
    def cost(i):
        return sum(v[0] for v in candidates[i])
    for i in sorted(candidates,key=cost)[:need]:
        for _,y,x,word in candidates[i]:
            yield y,x,word


def confirm(room, expected, mask):
    """Check packed lanes, flips, transparency, palette and repeated backing."""
    base,back = room.layers
    copies = tuple(a//b for a,b in zip(base.shape,back.shape))
    top,ids = verify.raster(room.pages,base,room.palettes,with_indices=True)
    bottom = verify.raster(room.pages,np.tile(back,copies),room.palettes)
    high = ((base & depth.HIGH)!=0).repeat(8,0).repeat(8,1)
    require(np.array_equal(expected, np.where((ids!=0)[:,:,None],top,bottom)>>3)
            and np.array_equal(high & (ids!=0),mask),"Packed view or priority changed")
    room.reference = expected,mask


def hub(room):
    source,mask = pixels.reference(885,hub=True)
    full,edges = depth.split(mask)
    base, = room.layers
    original,indices = verify.raster(room.pages,base,room.palettes,with_indices=True)
    require(np.array_equal(original>>3,source) and indices.min()>0,"Unexpected hub source")
    h,w = base.shape
    # A 32-row backing aliases the ceiling and the railings. Retain all 64.
    back = np.full((h,32),base[0,0],dtype="<u2")
    mixed = edges.any(axis=2)
    ids = palette.blocks(indices[:,:,None],8).reshape(h,w,64)
    cut = np.where(edges[mixed],ids[mixed],0).astype("u1")
    rows = ((base[mixed]>>10)&7)-1
    slots = len({native.canonical(t)[0] for t in cut})
    need = max(0,slots+len(np.unique(base&1023))-640)
    substitutions = list(backing_tiles(room,edges,palette.blocks(source,8).reshape(h,w,64,3),need))
    for y,x,word in substitutions:
        base[y,x] = word
    y,x = np.where(mixed)
    require(len(set(zip(y,x%32)))==len(x),"Overlapping hub backing")
    back[y,x%32] = base[mixed]
    under = native.decode(room.chars(),base,room.palettes)>>3
    expected = np.where(mask[:,:,None], source, under)
    delta = expected.astype(int)-source
    changed = int((delta!=0).any(axis=2).sum())
    require(changed<=1800 and abs(delta).max()<=8,"Hub backing error budget")
    used = set((base&1023).flat)
    free = sorted(set(range(640))-used)
    chars = bytearray(room.chars())
    data,words = native.encode(cut,rows,(1,len(cut)))
    require(len(data)==32*slots and len(free)>=slots,"Hub slot count")
    for i,j in enumerate(free[:slots]):
        chars[32*j:32*j+32] = data[32*i:32*i+32]
    base[full] |= depth.HIGH
    base[mixed] = (words[0]&0xfc00) | np.array(free,dtype="<u2")[words[0]&1023] | depth.HIGH
    room.pages = native.pack_pages(bytes(chars))
    room.layers.append(back)
    room.art = dict(mixed=len(y),cutouts=slots,freed=need,changed_pixels=changed)
    confirm(room,expected,mask)


def falloff(rgb):
    """Compare fine stone texture and the light level over adjoining 4x4 areas."""
    tiles = rgb.astype("f4").reshape(-1,64,3)
    local = tiles.reshape(-1,2,4,2,4,3).mean(axis=(2,4))
    return np.concatenate([tiles.reshape(-1,192),8*local.reshape(-1,12)],axis=1)


def shadows(items,names,common,free,pool):
    """Recover dim motifs lost to the flat fill during shared-page fitting.
    Exclude the foreground and preserve every exact tile, including the void.
    """
    samples,rooms = [],[]
    for (room,mask),key in zip(items,names):
        base, = room.layers
        source,high = pixels.reference(room.number,floor=key,offset=ground.OFFSETS[key])
        target,_ = pixels.reference(room.number,floor=key,offset=ground.OFFSETS[key],unlimited=True)
        current = verify.raster(room.pages,base,room.palettes)>>3
        require(np.array_equal(source,current) and np.array_equal(high,mask),"Unexpected floor source")
        ref = palette.blocks(target,8)
        dim = (ref.max(axis=2)<=4).sum(axis=1)>=8
        eligible = dim & (ref!=palette.blocks(source,8)).any(axis=(1,2))
        eligible &= ~palette.blocks(mask[:,:,None],8).any(axis=(1,2))
        samples.append(ref[eligible])
        rooms.append((room,source,target,eligible,high))
    # Preserve space for mixed door patterns. All corrections share the same
    # four pages. Leave the local fifth pages untouched.
    limit = min(256,len(free)-16)
    require(limit>0,"No free shadow slots")
    if not pool:
        tiles = np.unique(np.concatenate(samples),axis=0)
        chosen = np.unique(palette.representatives(falloff(tiles),[],limit))
        pool.append(tiles[chosen])
    tiles = pool[0]
    chosen = (np.arange(len(tiles)) if len(tiles)<=limit else
              np.unique(palette.representatives(falloff(tiles),[],limit)))
    banks = swatches(rooms[0][0])
    values,index = np.unique(tiles[chosen].reshape(-1,3),axis=0,return_inverse=True)
    rows,ids = palette.assign(values.astype(int),index.reshape(-1,64),banks)
    require(np.array_equal(tiles[chosen],banks[rows[:,None],ids]),"Light uses unknown color")
    data,words = native.encode(ids,rows,(1,len(rows)))
    places = sorted(free)[:len(data)//32]
    for i,j in enumerate(places):
        common[32*j:32*j+32] = data[32*i:32*i+32]
        free.remove(j)
    refs = (words[0]&0xfc00) | np.array(places,dtype="<u2")[words[0]&1023]
    options = np.concatenate([refs ^ (i<<14) for i in range(4)])
    rgb = tiles[chosen].reshape(-1,8,8,3)
    variants = np.concatenate([rgb,rgb[:,:,::-1],rgb[:,::-1],rgb[:,::-1,::-1]]).reshape(-1,64,3)
    features = falloff(variants)
    for room,source,target,eligible,high in rooms:
        base, = room.layers
        current = palette.blocks(source,8).copy()
        ideal = palette.blocks(target,8)[eligible]
        old = current[eligible]
        cost = memory_fit.distance(falloff(ideal),features)
        # Reject a closer brightness match if it increases pixel error.
        goal = ideal.astype("f4").reshape(-1,192)
        error = memory_fit.distance(goal,variants.reshape(-1,192).astype("f4"))
        before = ((goal-old.reshape(-1,192))**2).sum(axis=1)
        cost[error>=before[:,None]] = np.inf
        select = cost.argmin(axis=1)
        use = cost.min(axis=1) < ((falloff(ideal)-falloff(old))**2).sum(axis=1)
        positions = np.flatnonzero(eligible)[use]
        base.flat[positions] = options[select[use]]
        current[positions] = variants[select[use]]
        after = ((goal-current[eligible].reshape(-1,192))**2).sum(axis=1)
        require(after.sum() < before.sum() and (after<=before).all(),
                "Tile fitting worsened a shadow")
        room.art = dict(dim_tiles=int(eligible.sum()),corrected=len(positions),
                        error_before=int(before.sum()),error_after=int(after.sum()),
                        shadow_slots=places)
        room.reference = palette.assemble(current,base.shape[1]),high
    return native.pack_pages(bytes(common))
