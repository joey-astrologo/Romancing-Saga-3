"""Region navigation, global exits and the two native 8bpp atlas screens."""
from functools import partial

from ..cartridge import require
from .archive import Unit
from .background import directory
from .layouts import tile_ref, tile_word
from .maps import exit_record
from .packing import Reader, word
from .records import decode, encode
from .tiles import pixels,planar,vram


def region(row):
    row.value("palette",maximum=8)
    for point in row.rows("points",stop=255):
        point.value("reveal",maximum=254)
        point.columns("name command argument")
        point.bits(width=4,height=4)
        point.bits(palette=3,large=1,second_palette=3,second_large=1)
        point.columns("x y icon offset_x offset_y second_icon")


def pack_request(fields,counts):
    i,j = fields["page"],fields["point"]
    require(type(i) is int and 0<=i<len(counts) and type(j) is int and 0<=j<counts[i],"Bad region link")
    return bytes((i,j))



def split_atlas(data):
    return [[(int(b,16)<<4)|int(a,16) for a,b in zip(low,high)]
            for low,high in zip(pixels(data[:32]),pixels(data[32:]))]


def join_atlas(fields):
    tiles = fields["tiles"]
    require(len(tiles)==512, "Atlas tile count")
    buf = bytearray()
    for tile in tiles:
        require(len(tile)==8 and all(len(row)==8 and all(type(c) is int and 0<=c<256 for c in row)
                                      for row in tile), "Atlas indices")
        for k in (0,4):
            rows = ["".join(f"{(c>>k)&15:X}" for c in row) for row in tile]
            buf.extend(vram(planar(rows,4),4))
    return bytes(buf)


def screen(fields):
    require(len(fields["rows"])==32 and all(len(r)==32 for r in fields["rows"]),"Atlas dimensions")
    return b"".join(word(tile_word(c)) for row in fields["rows"] for c in row)


def extract(image):
    for i in range(256):
        p = 0x3CFB00+5*i
        data = decode(exit_record,Reader(image,p,p+5))
        yield Unit("LocationExits",i,p,p+5,data,partial(encode,exit_record),("QueueLocationTransfer",),"5F")
    for name,p,consumer in (("RegionPages",0x390000,"LoadRegionPage"),
                            ("RegionPointIndex",0x390040,"ExpandRegionPoints")):
        table,starts = directory(name,image,p,27,0xF90000,2,consumer)
        yield Unit(name,0,p,table.end,table.fields,table.encode,table.readers,"5F")
    counts = {}
    locations = sorted(set(starts))
    require(len(locations)==20 and min(starts)==0x39915D, "Invalid region directory")
    for p,q in zip(locations,locations[1:]+[0x3999E9]):
        s = Reader(image,p,q)
        fields = decode(region,s)
        require(s.p==q,"Region point terminator")
        counts[p] = len(fields["points"])
        yield Unit("RegionPoints",p&65535,p,q,fields,partial(encode,region),
                   ("ExpandRegionPoints","PlaceRegionSprites"),"5F")
    encoder = partial(pack_request,counts=[counts[p] for p in starts])
    for i in range(128):
        p = 0x390080+i*2
        data = dict(page=image[p],point=image[p+1])
        yield Unit("RegionRequests",i,p,p+2,data,encoder,("LoadRegionPage",),"5F")
    for i in range(2):
        p = 0x39F000+2048*i
        s = Reader(image,p,p+2048)
        data = dict(rows=[[tile_ref(s.number()) for _ in range(32)] for _ in range(32)])
        yield Unit("AtlasScreens",i,p,s.p,data,screen,("FindAtlasSourcePixel","PrepareAtlasVideo"),"5F")
    data = dict(tiles=[split_atlas(image[p:p+64]) for p in range(0x180000,0x188000,64)])
    yield Unit("AtlasTiles",0,0x180000,0x188000,data,join_atlas,("FindAtlasSourcePixel","PrepareAtlasVideo"),"5F")
