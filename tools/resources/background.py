"""Shared field/battle tile sources and the E8 attribute and dictionary format."""
from functools import partial
from itertools import groupby

from ..cartridge import BASE, require
from .archive import Unit
from .packing import Reader, lane_plan, pack_lane, read_lane, word
from .tiles import pixels, planar, tile, vram


def pack_directory(fields, expected, origin, size):
    entries = fields["targets"]
    require(entries==expected and all(type(n) is int and 0<=n-origin<1<<(size*8) for n in entries),
            "Invalid graphics pointer")
    return b"".join((n-origin).to_bytes(size,"little") for n in entries)


def directory(name, image, start, count, origin, width, reader):
    stream = Reader(image,start)
    targets = [origin+stream.number(width) for _ in range(count)]
    fields = dict(targets=targets.copy())
    return Unit(name,0,start,stream.p,fields,partial(pack_directory,expected=targets,origin=origin,size=width),
                (reader,),"5E"), [v-BASE for v in targets]


def read_page(stream):
    lanes = [read_lane(stream,1027)[0] for _ in range(4)]
    require(all(len(row)>=1024 for row in lanes), "Short graphics plane")
    return dict(tiles=[tile(b"".join(v[i:i+8] for v in lanes)) for i in range(0,1024,8)],
                spill=[list(v[1024:]) for v in lanes])


def page_lanes(fields):
    require(len(fields["tiles"])==128 and len(fields["spill"])==4, "Invalid page or plane count")
    raw = [planar(rows,4) for rows in fields["tiles"]]
    return [b"".join(t[i:i+8] for t in raw)+bytes(fields["spill"][i//8]) for i in range(0,32,8)]


def pack_page(fields, spill):
    require(fields["spill"]==spill, "Unsafe spill edit")
    return b"".join(pack_lane(data) for data in page_lanes(fields))


def third_plane(stream):
    rows = []
    while True:
        command = stream.byte()
        if not command:
            break
        count = 1+(command&127)
        require(len(rows)+count<=1024, "Third layer overflow")
        if command&128:
            rows.extend(stream.take(2) for _ in range(count))
        else:
            rows.extend([stream.take(2)]*count)
    require(len(rows)==1024, "Incomplete BG3 page")
    return dict(tiles=[pixels(b"".join(rows[i:i+8])) for i in range(0,1024,8)])


def pack_third(fields):
    require(len(fields["tiles"])==128, "BG3 tile count")
    data = b"".join(vram(planar(t,2),2) for t in fields["tiles"])
    output = bytearray()
    i = 0
    for n in lane_plan([data[j:j+2] for j in range(0,len(data),2)]):
        output.append(128+n-1 if n>0 else -n-1)
        output.extend(data[i:i+2*(n if n>0 else 1)])
        i += 2*abs(n)
    return bytes(output)+b"\0"


def pack_sets(fields):
    require(len(fields["pages"])==5 and all(type(k) is int and 0<=k<224 for k in fields["pages"]),
            "Invalid field page selector")
    return bytes(fields["pages"])


def graphics(image):
    table, offsets = directory("GraphicSources",image,0x39AD00,232,0,3,"LoadFieldGraphicPage")
    yield table
    table, e2 = directory("BackdropSources",image,0x220000,9,0xE20020,2,"LocateE2Backdrop")
    yield table
    require(len(set(offsets))==232 and min(offsets)==0xD0000 and max(offsets)<0x170000
            and e2==sorted(set(e2)) and e2[-1]==0x225FB1, "Graphics source range")
    ends = sorted(offsets)+[0x170000]+e2
    limits = dict(zip(ends,ends[1:]))
    for p in offsets:
        limits[p] = min(limits[p],(p//65536+1)*65536)
    for family,addresses in (("FieldPages",offsets),("BackdropPages",e2[:-1])):
        for i,p in enumerate(addresses):
            stream = Reader(image,p,limits[p])
            if family=="FieldPages" and i>=0xE0:
                fields = third_plane(stream)
                encoder,readers = pack_third,("WriteThirdGraphics","QueueThirdGraphics")
                name = "ThirdPages"
            else:
                fields = read_page(stream)
                encoder = partial(pack_page,spill=[s.copy() for s in fields["spill"]])
                readers = ("WritePagePlanes","DecodeBackdropPlanes") if family=="FieldPages" else ("LocateE2Backdrop",)
                name = family
            # Sixteen duplicate empty pages have no directory IDs. Leave them unowned.
            blanks = ((stream.p,stream.end)==(0xD0C21,0xD1061) and
                      image[stream.p:stream.end]==(b"\x7f\0"*8+b"\0")*64)
            require(stream.p==stream.end or stream.end%65536==0 or blanks, f"Unexplained graphics gap at {stream.p:06X}")
            yield Unit(name,i,p,stream.p,fields,encoder,readers,"5E")
    for i in range(256):
        p = 0x39A800+i*5
        yield Unit("FieldPageSets",i,p,p+5,dict(pages=list(image[p:p+5])),pack_sets,
                   ("LoadFieldGraphicPages",),"5E")


def expand_runs(stream, bits):
    result = []
    while len(result)<1024:
        value = stream.byte()
        count = (value & ((1<<bits)-1)) or 256
        result.extend([value>>bits]*count)
    require(len(result)==1024, "Invalid backdrop run")
    return result


def pack_runs(values, bits):
    data = bytearray()
    for v,group in groupby(values):
        count = len(list(group))
        while count:
            n = min((1<<bits)-1,count)
            data.append(v<<bits|n)
            count -= n
    return bytes(data)


def backdrop(stream):
    flips,colors,page = [expand_runs(stream,bits) for bits in (6,6,7)]
    keys = stream.take(256)
    dictionary = [stream.take(4) for _ in range(max(keys)+1)]
    rows = []
    for y in range(32):
        cells = []
        for i in range(y*32,y*32+32):
            number = dictionary[keys[i//4]][i%4]+256*page[i]
            cells.append(dict(tile=number,palette=colors[i]+2,h=bool(flips[i]&1),v=bool(flips[i]&2)))
        rows.append(cells)
    return dict(rows=rows)


def map_parts(fields):
    require(len(fields["rows"])==32 and all(len(row)==32 for row in fields["rows"]), "Backdrop dimensions")
    flips,colors,page,low = [],[],[],[]
    for row in fields["rows"]:
        for cell in row:
            require(set(cell)=={"tile","palette","h","v"} and type(cell["tile"]) is int and
                    0<=cell["tile"]<512 and type(cell["palette"]) is int and 2<=cell["palette"]<=5 and
                    type(cell["h"]) is bool and type(cell["v"]) is bool, "Invalid backdrop cell")
            flips.append(cell["h"]+2*cell["v"])
            colors.append(cell["palette"]-2)
            page.append(cell["tile"]>>8)
            low.append(cell["tile"]&255)
    return flips,colors,page,low


def pack_map(fields):
    flips,colors,page,low = map_parts(fields)
    dictionary, keys = {},bytearray()
    for i in range(0,1024,4):
        block = bytes(low[i:i+4])
        number = dictionary.setdefault(block,len(dictionary))
        require(number<256, "Too many tile groups")
        keys.append(number)
    return pack_runs(flips,6)+pack_runs(colors,6)+pack_runs(page,7)+keys+b"".join(dictionary)


def maps(image):
    table,offsets = directory("BackdropMapIndex",image,0x280000,53,0xE80080,2,"DecodeBackdropMap")
    require(offsets[0]==0x280080 and offsets==sorted(set(offsets)), "Backdrop map offsets")
    yield table
    for i,p in enumerate(offsets):
        end = offsets[i+1] if i+1<len(offsets) else 0x28C86B
        stream = Reader(image,p,end)
        fields = backdrop(stream)
        require(stream.p==end, "Map dictionary extent")
        yield Unit("BackdropMaps",i,p,end,fields,pack_map,("DecodeBackdropMap","ExpandBackdropDictionary"),"5E")


def extract(image):
    yield from graphics(image)
    yield from maps(image)
