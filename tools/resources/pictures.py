"""C1 battle effect pages and composited enemy pictures. IDs are independent domains."""
from functools import partial
from struct import unpack_from

from ..cartridge import BASE, require
from .archive import Unit
from .packing import Reader, word
from .tiles import planar, read_zero, tile, zero_pack


def pack_pointers(fields, expected, mode, base):
    require(fields["addresses"] == expected, "Relocation not supported")
    out = bytearray()
    for address in fields["addresses"]:
        p = int(address,16)-BASE
        if mode=="word":
            out.extend(word(p-base))
        elif mode=="long":
            out.extend((BASE+p).to_bytes(3,"little"))
        else:
            out.extend(bytes([192+(p>>16)])+word(p&65535))
    return bytes(out)


def directory(image, name, start, count, mode, base, end, reader):
    stream = Reader(image,start)
    offsets = []
    for _ in range(count):
        if mode=="word":
            offset = base+stream.number()
        elif mode=="long":
            offset = stream.number(3)-BASE
        else:
            offset = (stream.byte()-192)*65536+stream.number()
        require(base<=offset<end and (not offsets or offsets[-1]<offset), f"{name} pointer out of order")
        offsets.append(offset)
    require(offsets[0]==base, f"Unexpected first {name} pointer")
    labels = [f"{p+BASE:06X}" for p in offsets]
    unit = Unit(name,0,start,stream.p,dict(addresses=labels.copy()),
                partial(pack_pointers, expected=labels, mode=mode, base=base),(reader,),"5D")
    return unit, list(zip(offsets,offsets[1:]+[end]))


def pack_page(fields, depth):
    require(fields["planes"] == depth and len(fields["tiles"])==32, "Invalid page dimensions")
    return b"".join(zero_pack(planar(rows,depth)) for rows in fields["tiles"])


def pages(image):
    directory_unit, ranges = directory(image,"EffectPageIndex",0x228000,256,"long",0x228300,
                                       0x23F453,"LocateEffectPage")
    yield directory_unit
    for i,(p,end) in enumerate(ranges):
        stream = Reader(image,p,end)
        depth = 2 if i < 64 else 3
        fields = dict(planes=depth,tiles=[tile(read_zero(stream,depth)) for _ in range(32)])
        require(stream.p == end-(2 if i==0x63 else 0) and (i!=0x63 or stream.p==0x22FFFE),
                f"Unexpected effect page end {i}")
        readers = ("LocateEffectPage","DecodeEffectTile","ExpandPaddedPage" if depth==2 else "ExpandThreePlanePage")
        yield Unit("EffectPages",i,p,stream.p,fields,partial(pack_page,depth=depth),readers,"5D")


def layer(stream):
    width,height = stream.byte(),stream.byte()
    require(1<=width<=16 and 1<=height<=20, f"Invalid layer dimensions {width} by {height}")
    cells = []
    for _ in range(width*height):
        raw = read_zero(stream,4)
        cells.append(tile(raw) if any(raw) else None)
    return dict(width=width,height=height,tiles=cells)


def pack_layer(fields, width, height):
    require((fields["width"],fields["height"]) == (width,height) and len(fields["tiles"]) == width*height,
            "Changed layer extent")
    data = bytearray((width,height))
    for entry in fields["tiles"]:
        if entry is None:
            data.extend((0,32))  # Transparent skip preserves previously drawn cells.
        else:
            raw = planar(entry,4)
            require(any(raw), "Use null for a skipped tile")
            data.extend(zero_pack(raw))
    return bytes(data)


def definition(stream):
    base,x,y,flags,n,h = stream.take(6)
    overlays = [dict(layer=stream.byte(),x=stream.byte(),y=stream.byte()) for _ in range(n)]
    clear = [dict(x=stream.byte(),y=stream.byte()) for _ in range(h)]
    colors = dict(layout=stream.byte(),pair=stream.byte()) if flags & 64 else None
    return dict(layer=base,x=x,y=y,mirror=bool(flags&128),variant=flags&63,overlays=overlays,
                clear=clear,colors=colors)


def pack_definition(row):
    colors = row["colors"]
    require(0<=row["layer"]<115 and 0<=row["variant"]<64 and type(row["mirror"]) is bool,
            "Invalid enemy base or variant")
    flags = row["variant"]+128*row["mirror"]+64*(colors is not None)
    out = bytearray([row["layer"],row["x"],row["y"],flags,len(row["overlays"]),len(row["clear"])])
    for entry in row["overlays"]:
        require(0<=entry["layer"]<120, "Invalid overlay")
        out.extend((entry["layer"],entry["x"],entry["y"]))
    for entry in row["clear"]:
        out.extend((entry["x"],entry["y"]))
    if colors is not None:
        require(0<=colors["layout"]<7 and 0<=colors["pair"]<8, "Invalid palette reference")
        out.extend((colors["layout"],colors["pair"]))
    require(definition(Reader(out))==row, "Invalid composition fields")
    return bytes(out)


def pack_dimensions(fields):
    shapes = fields["blocks"]
    require(len(shapes)==320 and all(1<=x<=4 and 1<=y<=5 for x,y in shapes), "Invalid enemy dimensions")
    return bytes(x+(y<<4) for x,y in shapes)


def pack_colors(fields):
    w,h = fields["width"],fields["height"]
    require(1<=w<=4 and 1<=h<=5 and len(fields["quadrants"])==w*h, "Invalid map geometry")
    data = bytearray((w,h))
    for row in fields["quadrants"]:
        require(len(row)==4 and all(0<=v<4 for v in row), "Invalid quadrant color")
        data.append(sum(v<<(6-2*i) for i,v in enumerate(row)))
    return bytes(data)


def enemies(image):
    for family, start, count, mode, base, end, reader in (
        ("EnemyBases",0x26FA00,115,"bankFirst",0x240000,0x26936F,"LoadPictureBase"),
        ("EnemyOverlays",0x26FD00,120,"word",0x270000,0x27FDE0,"LoadPictureOverlays"),
        ("EnemyComposition",0x26E580,320,"word",0x26D000,0x26DB4E,"BuildEnemyPicture"),
        ("EnemyColorMap",0x26FF00,7,"word",0x26E800,0x26E888,"SetPicturePalettes"),
    ):
        table,ranges = directory(image,family+"Index",start,count,mode,base,end,reader)
        yield table
        for i,(p,limit) in enumerate(ranges):
            stream = Reader(image,p,limit)
            if family=="EnemyComposition":
                fields,encoder = definition(stream),pack_definition
                readers = (reader,"ClearPictureHoles")
            elif family=="EnemyColorMap":
                w,h = stream.take(2)
                fields = dict(width=w,height=h,quadrants=[[(v>>k)&3 for k in (6,4,2,0)]
                                                          for v in stream.take(w*h)])
                encoder,readers = pack_colors,(reader,"ExpandEnemyOverlay")
            else:
                fields = layer(stream)
                encoder = partial(pack_layer,width=fields["width"],height=fields["height"])
                readers = (reader,"ExpandEnemyLayer","UnpackEnemyTile")
            expected = {32:0x24FF32,93:0x25FCDD}.get(i,limit) if family=="EnemyBases" else limit
            require(stream.p==expected, f"Unexpected end of {family}/{i}")
            yield Unit(family,i,p,stream.p,fields,encoder,readers,"5D")
    fields = dict(blocks=[[n&15,n>>4] for n in image[0x26E400:0x26E540]])
    yield Unit("EnemyDimensions",0,0x26E400,0x26E540,fields,pack_dimensions,("BuildEnemyPicture",),"5D")


def extract(image):
    yield from pages(image)
    yield from enemies(image)
