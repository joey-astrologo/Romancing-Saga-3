"""Additional pose roots, terrain, field effects, menu and scene transfer sources."""
from functools import partial

from ..cartridge import require
from . import actors
from .archive import Unit
from .residual_battle import palette,rows,tiles
from .fixed import columns

E1 = 0x210000


def special(image,pose,directory,pieces,first,end,reader):
    """Immediate layout pointers bypass the 64-entry field table."""
    frame_count = (pieces-directory)//4
    pos = pose+2
    sequences = []
    while pos<directory:
        n = image[E1+pos]
        sequences.append(list(image[E1+pos+1:E1+pos+n+1]))
        pos += n+1
    require(pos==directory and set().union(*map(set,sequences))==set(range(frame_count)),
            "Invalid special pose selection")
    yield Unit("SpecialPoses",pose,E1+pose,E1+directory,dict(directory=directory,sequences=sequences),
               partial(actors.pack_poses,limits={directory:frame_count}),(reader,"QueueSpritePose"),"5N")
    starts = []
    pos = first
    while pos<end:
        starts.append(pos)
        shape = image[E1+pos]
        size = 1+(shape&15)*(shape>>4)
        fields = actors.pattern_fields(image[E1+pos:E1+pos+size])
        yield Unit("SpecialPatterns",pos,E1+pos,E1+pos+size,fields,actors.pack_pattern,
                   ("QueueSpritePatternRow",),"5N")
        pos += size
    require(pos==end and len(starts)==frame_count,"Special pattern bounds")
    frames = [dict(pattern=p,pieces=pieces,tile_page=0) for p in starts]
    yield Unit("SpecialFrames",directory,E1+directory,E1+pieces,dict(frames=frames),
               partial(actors.pack_frames,patterns=starts,pieces={pieces}),("SelectSpritePattern",),"5N")
    count = image[E1+pieces]
    objects = [actors.piece(image,E1+pieces+1+6*i) for i in range(count)]
    yield Unit("SpecialObjects",pieces,E1+pieces,E1+first,dict(count=count,objects=objects,following_bytes=0),
               partial(actors.pack_pieces,shared=0),("SelectSpritePattern",),"5N")


def terrain(row):
    row.bits(east=1,west=1,south=1,north=1,layer_mask=2,layer_override=2)
    row.value("upper_mask")
    # Forced walks reinterpret the bits otherwise used for passability.
    row.bits(low=1,pace=2,direction=2,other=1,actor_layer=1,forced=1)
    row.value("slope_high")


def tile_row(row,n):
    for cell in row.rows("cells",n):
        cell.bits(2,tile=10,palette=3,priority=1,flip_x=1,flip_y=1)


def reverse(fields):
    require(fields==dict(width=8,order="reverse"),"Unexpected bit permutation")
    return bytes(int(f"{i:08b}"[::-1],2) for i in range(256))


def extract(image):
    yield from special(image,0x51DF,0x5205,0x520D,0x521A,0x5224,"AdjustFieldPose")
    yield from special(image,0x5224,0x5285,0x52CD,0x52D4,0x5526,"InitLinkedEffect")
    yield tiles(image,"RunTiles",0x3FC2AB,4,4,"AdjustFieldPose","QueueSpritePatternRow")
    yield tiles(image,"LinkedTiles",0x215781,6,4,"InitLinkedEffect","QueueSpritePatternRow")
    yield Unit("ReverseTileBits",0,0x215526,0x215626,dict(width=8,order="reverse"),reverse,
               ("ReflectTimedBits",),"5N")
    yield from rows(image,"QuarterCircle",0x215626,91,1,columns("factor"),"FieldCosine")
    yield from rows(image,"IrisProfile",0x215681,256,1,columns("radius_factor"),"SampleIrisProfile","DrawFieldIris")
    yield from rows(image,"TerrainCells",0x39A400,256,4,terrain,"ReadTerrainCell","ApplySlopeFlags","CheckTerrainEdge")
    # The direct 1000-byte upload from C52B overlaps the 128-tile conversion at C8AB.
    yield tiles(image,"DescentStart",0x3FC52B,27,4,"StartFieldDescent")
    yield from palette(image,"DescentObjects",0x3FC88B,1,16,"StartFieldDescent")
    yield tiles(image,"DescentZoom",0x3FC8AB,128,4,"StartFieldDescent","ExpandZoomTile")
    yield from palette(image,"DescentColors",0x3FD8CB,1,16,"StartFieldDescent","FillDescentPattern")
    yield from palette(image,"WarningColors",0x3FE00B,1,4,"ShowPalScreen")
    yield from palette(image,"ThirdSceneBase",0x18D180,1,256,"LoadThirdScene")
    yield from palette(image,"ThirdSceneCycle",0x18DF00,6,16,"CycleThirdSceneColors")
    yield from palette(image,"SceneStrips",0x18EE00,8,32,"CycleSceneStrip")
    yield from palette(image,"AtlasColorStart",0x19C000,2,16,"PrepareAtlasVideo","ExpandAtlasPalettes")
    yield from palette(image,"AtlasColorEnd",0x19C1C0,2,16,"PrepareAtlasVideo","ExpandAtlasPalettes")
    yield from rows(image,"AtlasPairs",0x19C200,128,4,columns("axis_a axis_b",2),"AtlasRotationPair")
    for name,base,n,width,reader in (
        ("BidDigits",0x2D56C1,10,16,"RefreshTradeDigits"),
        ("BidOptions",0x2D5801,12,16,"RenderBidOptions"),
        ("BidPrompt",0x2D5981,4,16,"DrawBidPrompt"),
        ("BidResult",0x2D5A01,6,22,"PrepareTradeResult")):
        yield from rows(image,name,base,n,width*2,partial(tile_row,n=width),reader)
    yield tiles(image,"MenuObjects",0x2DA000,168,4,"UploadMenuVideo")
    yield tiles(image,"MenuIcons",0x2DB500,8,4,"UploadMenuVideo")
    yield tiles(image,"MenuOverlays",0x2DB8A0,74,2,"OverlayMenuTiles")
    yield tiles(image,"HelpTiles",0x2DBE80,20,2,"CopyHelpGlyph")
    yield tiles(image,"GearSigns",0x2DBFC0,8,2,"LoadEquipmentPage")
    yield tiles(image,"MenuStrips",0x2DC240,24,2,"RenderMenuGlyph","OverlayMenuTiles")
    yield tiles(image,"TradeHeading",0x2D5B09,8,2,"DrawTradeHeading","DrawNegotiationLayers")
    yield from rows(image,"MenuGraphicIndex",0x2A0000,5,2,columns("relative_to_0080",2),"LoadMenuGraphic")
    # Explicit all-one transfers must survive a future fill-policy change.
    yield from rows(image,"WipeWhite",0x188C40,32,2,
                    lambda r:r.bits(2,red=5,green=5,blue=5,unused=1),"LoadMovieWipe")
    from .residual_battle import menu_packet,variable
    for p,q,reader in ((0xA3A4,0xA3B4,"DrawVaultRows"),(0xA60E,0xA616,"DrawShopPanels"),
                       (0xA616,0xA61E,"DrawShopPanels"),(0xA61E,0xA62C,"ChooseShopSide"),
                       (0xA62C,0xA63A,"ChooseShopSide"),(0xCAFB,0xCB2A,"DrawBracketHighlight")):
        yield variable(image,"PanelLabels",0x50000+p,0x50000+q,menu_packet,reader,slot=p)
