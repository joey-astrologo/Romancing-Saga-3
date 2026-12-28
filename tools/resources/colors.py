"""SNES 15-bit colors, palette bindings and direct VRAM sources."""
from functools import partial
from struct import iter_unpack

from ..cartridge import require
from .archive import Unit
from .packing import word
from .tiles import pixels, planar, vram

# Group by the stride of the reader. Some copy a whole screen in one DMA.
PALETTES = (
    ("ActorPalettes",0x2C8000,256,16,"AppendObjectPalette"),
    ("ThirdPalettes",0x2CA000,32,16,"LoadThirdColors"),
    ("FieldPalettes",0x2CA400,736,16,"WriteFieldColors"),
    ("EnemyPalettes",0x1D400,320,16,"CopyPictureColors"),
    ("EnemyExtraPalettes",0x1FC00,8,32,"CopyPictureColors"),
    ("BackdropPalettes",0x269800,53,48,"LoadBackdropColors"),
    ("AlternatePalettes",0x26AC00,7,48,"LoadAlternateBackdropColors"),
    ("MenuPalette",0x2D9C00,1,256,"UploadMenuVideo"),
    ("RegionPalette",0x196A00,1,256,"LoadRegionColors"),
    ("RegionTints",0x390300,9,96,"LoadRegionColors"),
    ("EnvironmentColors",0x227A50,7,8,"CycleEnvironmentColors"),
    ("EnvironmentSeed",0x227AC0,1,16,"SeedBattleEnvironment"),
)

# Physical ranges, including a second, compressed view touching D9:0000.
PATTERNS = (
    ("RegionTiles",0x190000,256,4,"LoadRegionView"),
    ("RegionAtlas",0x192000,512,4,"LoadRegionView"),
    ("RegionObjects",0x196000,80,4,"LoadRegionView"),
    ("TopObjects",0x3FC32B,16,4,"ClearVram6000"),
    ("PalWarning",0x3FD90B,96,2,"ShowPalScreen"),
)


def colors(data):
    require(len(data)%2==0, "Partial color")
    return dict(rgb5=[[v&31,v>>5&31,v>>10] for v, in iter_unpack("<H",data)])


def pack_colors(fields, count):
    require(len(fields["rgb5"])==count, "Palette length")
    out = bytearray()
    for channels in fields["rgb5"]:
        require(len(channels)==3 and all(type(c) is int and 0<=c<32 for c in channels), "Invalid RGB5")
        r,g,b = channels
        out.extend(word(r|g<<5|b<<10))
    return bytes(out)


def pack_set(fields):
    indices = fields["indices"]
    require(len(indices)==7 and all(type(i) is int and 0<=i<256 for i in indices), "Invalid color row")
    return bytes(indices)


def field_rows(layout, fields):
    ids = [layout*256+i for i in pack_set(fields)]
    require(0<=layout<3 and max(ids)<736, "Palette outside EC")
    return ids


def pack_tiles(fields, count, depth):
    require(len(fields["tiles"])==count,"Native tile count")
    return b"".join(vram(planar(t,depth),depth) for t in fields["tiles"])


def extract(image):
    for family,start,count,n,reader in PALETTES:
        for index in range(count):
            p = start+index*2*n
            yield Unit(family,index,p,p+2*n,colors(image[p:p+2*n]),partial(pack_colors,count=n),(reader,),"5E")
    for i in range(256):
        p = 0x3CF400+i*7
        yield Unit("FieldColorSets",i,p,p+7,dict(indices=list(image[p:p+7])),pack_set,
                   ("QueueFieldColors","WriteFieldColors"),"5E")
    for family,start,count,depth,reader in PATTERNS:
        stride = depth*8
        end = start+count*stride
        tiles = [pixels(image[p:p+stride]) for p in range(start,end,stride)]
        yield Unit(family,0,start,end,dict(tiles=tiles),partial(pack_tiles,count=count,depth=depth),(reader,),"5E")
