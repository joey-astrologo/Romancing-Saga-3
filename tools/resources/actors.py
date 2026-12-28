"""F9 actor bindings, E1 field animation and shared DA..E1 tile storage."""
from functools import partial
from struct import pack, unpack_from

from ..cartridge import BANK, BASE, require
from .archive import Unit
from .packing import word
from .tiles import pixels, planar, vram

E1 = 0x210000
BINDINGS = 0x39A000
POSES = 0x100
FRAMES = 0x7AA
FOOT = 0xF82
OAM = 0xFF7
PATTERNS = 0x3345
END = 0x51DF


def sprite_source(actor):
    bank,offset = divmod(int(actor["source"],16)-BASE,BANK)
    require(0x1A<=bank<=0x21 and not offset%32 and 0<=actor["layout"]<64, "Invalid actor binding")
    return bank*BANK+offset


def pack_actors(fields):
    rows = fields["actors"]
    require(len(rows)==253, "Invalid actor count")
    out = bytearray()
    for r in rows:
        bank,offset = divmod(sprite_source(r),BANK)
        out.extend(pack("<BHB",r["layout"],offset+bank-0x1A,r["palette"]))
    return bytes(out)


def pack_layouts(fields,poses,shapes):
    rows = fields["layouts"]
    require(len(rows)==64 and all(r["pose"] in poses and r["footprint"] in shapes for r in rows),
            "Invalid field layout pointer")
    return b"".join(word(r["pose"])+word(r["footprint"]) for r in rows)


def pack_poses(fields, limits):
    base = fields["directory"]
    require(base in limits and len(fields["sequences"])>0, "Invalid pose directory")
    result = bytearray(word(base))
    for frames in fields["sequences"]:
        require(1<=len(frames)<=255 and all(0<=i<limits[base] for i in frames), "Invalid frame selector")
        result.extend([len(frames),*frames])
    return bytes(result)


def pack_frames(fields, patterns, pieces):
    out = bytearray()
    for f in fields["frames"]:
        require(f["pattern"] in patterns and f["pieces"] in pieces and f["tile_page"] in (0,1),
                "Invalid frame pointer")
        out.extend(word(f["pattern"]+32768*f["tile_page"])+word(f["pieces"]))
    return bytes(out)


def pattern_fields(data):
    w,h = data[0]&15,data[0]>>4
    require(w and h and len(data)==1+w*h, "Invalid tile pattern")
    rows = [["skip" if b==255 else "blank" if b==254 else b for b in data[p:p+w]] for p in range(1,len(data),w)]
    return dict(rows=rows)


def pack_pattern(fields):
    rows = fields["rows"]
    h,w = len(rows),len(rows[0]) if rows else 0
    require(1<=h<=15 and 1<=w<=15 and all(len(row)==w for row in rows), "Pattern dimensions")
    result = bytearray([16*h+w])
    for row in rows:
        for value in row:
            n = {"skip":255,"blank":254}.get(value,value)
            require(n!=value or type(value) is int and 0<=n<254, "Invalid tile reference")
            result.append(n)
    return bytes(result)


def piece(data, p):
    x,y,tile,flags = unpack_from("<hhBB",data,p)
    return dict(x=x,y=y,tile=tile,large=bool(flags&1),alternate=bool(flags&2),
                extra=(flags>>2)&15,flip_x=bool(flags&64),flip_y=bool(flags&128))


def pack_pieces(fields, shared):
    entries = fields["objects"]
    require(fields["following_bytes"] == shared and len(entries)+shared//6==fields["count"] and
            1<=fields["count"]<=128, "Invalid object extent")
    out = bytearray([fields["count"]])
    for o in entries:
        flags = int(o["large"])+2*o["alternate"]+4*o["extra"]+64*o["flip_x"]+128*o["flip_y"]
        require(-32768<=o["x"]<=32767 and -32768<=o["y"]<=32767 and 0<=o["tile"]<256
                and 0<=o["extra"]<16, "Invalid object fields")
        out.extend(pack("<hhBB",o["x"],o["y"],o["tile"],flags))
        require(piece(out,len(out)-6)==o, "Bad OAM flags")
    return bytes(out)


def pack_mask(fields):
    rows = fields["bits"]
    width = len(rows[0])//8
    require(0<width<256 and 0<len(rows)<256 and
            all(len(r)==8*width and set(r)<={"0","1"} for r in rows), "Invalid footprint mask")
    return pack("<hhBB",fields["x"],fields["y"],width,len(rows))+b"".join(
        int(row,2).to_bytes(width,"big") for row in rows)


def pack_facings(fields, targets):
    require(len(fields["facing"])==4 and all(p in targets for p in fields["facing"]), "Bad footprint pointer")
    return b"".join(map(word,fields["facing"]))


def pack_graphics(fields):
    return b"".join(vram(planar(rows,4),4) for rows in fields["tiles"])


def pack_party(fields):
    require(len(fields["tiles"])==16,"Party pose needs 16 cells")
    out = bytearray()
    for cell in fields["tiles"]:
        if cell is None:
            out.extend((255,0))
        else:
            require(0<=cell["tile"]<=255 and (cell["tile"]!=255 or cell["mirror"])
                    and type(cell["mirror"]) is bool,"Bad party pose tile")
            out.extend((cell["tile"],cell["mirror"]))
    return bytes(out)


def arrays(image):
    actors = []
    for i in range(253):
        kind,source,color = unpack_from("<BHB",image,BINDINGS+i*4)
        p = 0xDA0000+(source&31)*BANK+(source&0xFFE0)
        actors.append(dict(layout=kind,source=f"{p:06X}",palette=color))
    return actors


def intervals(starts, end):
    ordered = sorted(starts)
    return list(zip(ordered,ordered[1:]+[end]))


def extract(image):
    def w(offset):
        return unpack_from("<H",image,E1+offset)[0]

    actors = arrays(image)
    yield Unit("FieldActors",0,BINDINGS,BINDINGS+1012,dict(actors=actors),pack_actors,
               ("LoadActorGraphics","CopyPartyBasePalette"),"5D")
    layouts = [dict(pose=w(i),footprint=w(i+2)) for i in range(0,POSES,4)]
    poses = {r["pose"] for r in layouts}
    masks = {r["footprint"] for r in layouts}|{0xF8C}
    require(min(poses)==POSES and min(masks)==FOOT and len(poses)==62, "Layout directory")
    yield Unit("FieldLayouts",0,E1,E1+POSES,dict(layouts=layouts),
               partial(pack_layouts,poses=poses,shapes=masks),("LoadActorGraphics",),"5D")
    directories = {w(p) for p in poses}
    limits = {p:(q-p)//4 for p,q in intervals(directories,FOOT)}
    require(min(directories)==FRAMES and sum(limits.values())==502, "Frame directory boundaries")
    reached = set()
    for p,q in intervals(poses,FRAMES):
        cursor = p+2
        groups = []
        while cursor<q:
            n = image[E1+cursor]
            group = list(image[E1+cursor+1:E1+cursor+1+n])
            groups.append(group)
            reached.update(w(p)+4*i for i in group)
            cursor += 1+n
        require(cursor==q, "Pose boundary")
        yield Unit("FieldPoses",p,E1+p,E1+q,dict(directory=w(p),sequences=groups),
                   partial(pack_poses,limits=limits),("QueueSpritePose",),"5D")
    require(reached==set(range(FRAMES,FOOT,4)), "Unresolved frame links")
    patterns = {w(p)&32767 for p in reached}
    pieces = {w(p+2) for p in reached}
    require(min(patterns)==PATTERNS and min(pieces)==OAM and len(patterns)==369 and len(pieces)==228,
            "Pattern and OAM directories")
    frames = {}
    for p,q in intervals(directories,FOOT):
        for j in range(p,q,4):
            frames[j] = dict(pattern=w(j)&32767,tile_page=w(j)>>15,pieces=w(j+2))
        yield Unit("FieldFrames",p,E1+p,E1+q,dict(frames=[frames[j] for j in range(p,q,4)]),
                   partial(pack_frames,patterns=patterns,pieces=pieces),("SelectSpritePattern",),"5D")

    targets = {w(p+2*k) for p in masks for k in range(4)}
    for p in sorted(masks):
        yield Unit("FieldFacings",p,E1+p,E1+p+8,dict(facing=[w(p+2*k) for k in range(4)]),
                   partial(pack_facings,targets=targets),("LocateFootprint","TestProposedFootprint"),"5D")
    for p,q in intervals(targets,OAM):
        x,y,width,height = unpack_from("<hhBB",image,E1+p)
        require(q-p==6+width*height, "Mask boundary")
        bits = ["".join(f"{b:08b}" for b in image[E1+j:E1+j+width]) for j in range(p+6,q,width)]
        yield Unit("FieldMasks",p,E1+p,E1+q,dict(x=x,y=y,bits=bits),pack_mask,
                   ("LocateFootprint","StampFootprint"),"5D")

    for p,q in intervals(pieces,PATTERNS):
        n = image[E1+p]
        length = 1+6*n
        overlap = max(0,p+length-q)
        require(overlap==(12 if p==0x2D4D else 0), "Unexpected OAM overlap")
        items = [piece(image,E1+p+1+6*j) for j in range(n-overlap//6)]
        fields = dict(count=n,objects=items,following_bytes=overlap)
        yield Unit("FieldPieces",p,E1+p,E1+p+length-overlap,fields,partial(pack_pieces,shared=overlap),
                   ("SelectFieldSpritePieces","DrawFieldSpritePieces"),"5D")
    cells = {}
    for p,q in intervals(patterns,END):
        fields = pattern_fields(image[E1+p:E1+q])
        cells[p] = {i for row in fields["rows"] for i in row if type(i) is int}
        yield Unit("FieldPatterns",p,E1+p,E1+q,fields,pack_pattern,
                   ("SelectSpritePattern","QueueSpritePatternRow"),"5D")

    party = set()
    for i in range(26):
        p = 0x26B700+i*32
        indices = image[p:p+32:2]
        party.update(set(indices)-{255})
        fields = dict(tiles=[None if v==255 else dict(tile=v,mirror=False) for v in indices])
        yield Unit("PartyPoses",i,p,p+32,fields,pack_party,("ComposePartyPose","DecodePartyPoseTile"),"5D")
    # Compute actual tile addresses from the complete frame domain. Do not
    # assume that every actor has a private allocation up to the next base.
    indices = {}
    for p,q in intervals(directories,FOOT):
        indices[p] = {v+128*frames[j]["tile_page"] for j in range(p,q,4) for v in cells[frames[j]["pattern"]]}
    addresses = set()
    for actor in actors:
        source = sprite_source(actor)
        pose = layouts[actor["layout"]]["pose"]
        selected = indices[w(pose)]
        if actor["layout"]==0:
            selected = selected|party
        for i in selected:
            addresses.add(source//BANK*BANK+(source+32*i)%BANK)
    for p in sorted(addresses):
        if p%BANK and p-32 in addresses:
            continue
        q = p+32
        while q%BANK and q in addresses:
            q += 32
        fields = dict(tiles=[pixels(image[j:j+32]) for j in range(p,q,32)])
        yield Unit("ActorGraphics",p,p,q,fields,pack_graphics,
                   ("QueueSpritePatternRow","DecodePartyPoseTile"),"5D")

    yield Unit("OamHighBits",0,0x26BA40,0x26BC40,dict(objects=128,per_byte=4),pack_high_bits,
               ("PackEffectSpriteX","EmitPartyHighBits","EmitOverlayHighBit"),"5D")
    start = 0x3FC1EB
    fields = dict(tiles=[pixels(image[p:p+32]) for p in range(start,start+192,32)])
    yield Unit("FieldMarkers",0,start,start+192,fields,pack_graphics,("LoadFieldMarkerTiles",),"5D")


def pack_high_bits(fields):
    require(fields==dict(objects=128,per_byte=4), "OAM layout changed")
    offsets = b"".join(word(i//4) for i in range(fields["objects"]))
    masks = bytes(1<<(i%8) for i in range(2*fields["objects"]))
    return offsets+masks
