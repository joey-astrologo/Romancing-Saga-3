"""Reader-bounded products from the residual review. No expansion into adjacent owners."""
from ..cartridge import require
from .archive import Unit
from .fixed import table
from .tiles import pixels, planar, vram


def pack_tile(fields):
    return vram(planar(fields["pixels"],4),4)


def clear_source(row):
    row.value("fill",maximum=0)


def search_prefix(row):
    # FindArtClass skips FE:38CF, consumes the count at 38D0 and compares
    # through 39A4 on a miss. The last 122 comparisons borrow other tables.
    count = row.value("comparisons",minimum=212,maximum=212)
    for test in row.rows("local_tests",count-122):
        test.value("action")


def extract(image):
    require(image[0x50453:0x50456]==bytes.fromhex("a9 00 c4") and
            image[0x5045A:0x5045D]==bytes.fromhex("a9 a0 16") and
            image[0x50463:0x50465]==bytes.fromhex("a9 d9"),"Atlas OBJ DMA changed")
    for i in range(181):
        p = 0x19C400+32*i
        yield Unit("AtlasObjectTiles",i,p,p+32,dict(pixels=pixels(image[p:p+32])),
                   pack_tile,("UploadAtlasObjects",),"6C")
    require(image[0x2BF0AC:0x2BF0AF]==bytes.fromhex("a9 d5 f0") and
            image[0x2BF0BC:0x2BF0BE]==bytes.fromhex("a9 09"), "Staff DMA mode changed")
    yield from table(image,"6C","StaffClearSource",0x2BF0D5,1,1,clear_source,"ClearStaffVram")
    yield from table(image,"6C","ArtSearchPrefix",0x3E38D0,1,91,search_prefix,"FindArtClass")
