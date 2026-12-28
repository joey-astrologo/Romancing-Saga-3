"""Opening and ending palettes, time tables and incremental tilemap changes."""
from functools import partial

from ..cartridge import require
from .archive import Unit
from .colors import colors,pack_colors
from .fixed import columns,table
from .packing import Reader,word
from .records import decode,encode

# Reader seeks by FF FF, then uses the run count and VRAM word offset.
PATCHES = (
    (0x2A1E00,0x2A1FF0,19,"TickSceneFlash"),
    (0x2A2020,0x2A2251,19,"TickSceneFlash"),
    (0x2A2270,0x2A2483,19,"TickSceneFlash"),
    (0x2A24A0,0x2A2F77,13,"PatchSceneStrip"),
    (0x2A6E00,0x2A71AC,23,"PatchSecondScene"),
    (0x189800,0x18BEF2,32,"PatchMovieWipe"),
)


def frame(row):
    for run in row.rows("runs",stop=255):
        n = run.value("count",maximum=254,minimum=1)
        start = run.value("word",2)
        require(start+n<=1024,"Movie map overrun")
        for tile in run.rows("tiles",n):
            tile.bits(2,tile=10,palette=3,priority=1,flip_x=1,flip_y=1)
    row.marker(255)


def pack_frame(fields):
    data = encode(frame,fields)
    require(data.find(b"\xff\xff")==len(data)-2,"Ambiguous movie terminator")
    return data


def apply(data,fields):
    for run in fields["runs"]:
        pos = run["word"]*2
        for tile in run["tiles"]:
            value = (tile["tile"]+1024*tile["palette"]+8192*tile["priority"]+
                     16384*tile["flip_x"]+32768*tile["flip_y"])
            data[pos:pos+2] = value.to_bytes(2,"little")
            pos += 2


def points(row):
    for v in row.rows("objects",9):
        v.columns("tile attributes column row")
    row.marker(255)


def streaks(row):
    order = [v.value("slot") for v in row.rows("activation",40)]
    require(sorted(order)==list(range(40)),"Bad streak order")


def particle(row):
    kind = row.value("type",maximum=6)
    require(kind==0 or kind>=4,"Unexpected particle motion")
    row.columns("x y")


def extract(image):
    yield from visuals(image)
    for i,(p,q,count,reader) in enumerate(PATCHES):
        stream = Reader(image,p,q)
        for j in range(count):
            start = stream.p
            row = decode(frame,stream)
            yield Unit("MovieFrames",256*i+j,start,stream.p,row,pack_frame,(reader,"ApplySceneMapPatch"),"5L")
        require(stream.p==q,"Wrong movie frame count")
    for name,p,n,readers in (
        ("IntroColors",0x2B0000,56,("ShowOpeningScreen","AlternateLegendLoad","PrepareReturnColors",
                                    "PrepareBurstColors","PrepareOrbitBackdrop","LoadOrbitColors","LoadTitleMaps")),
        ("SceneOneColors",0x2A1000,16,("LoadFirstScene","RotateSceneColors")),
        ("SceneTwoColors",0x2A5000,16,("LoadSecondScene","PulseMovieRed")),
        ("WipeColors",0x188C00,2,("LoadMovieWipe",)),
        ("WipeSavedColors",0x19C040,12,("LoadMovieWipe",)),
        ("ArmyMapColors",0x39D800,66,("LoadArmyMapColors",)),
        ("TroopPalettes",0x39E100,30,("LoadArmyTroopColors",)),
        ("OverlayColors",0x3ABA00,16,("SetOverlayColors",)),
    ):
        for i in range(n):
            pos = p+32*i
            yield Unit(name,i,pos,pos+32,colors(image[pos:pos+32]),partial(pack_colors,count=16),readers,"5L")
    def emit(name,p,n,width,schema,*readers):
        return table(image,"5L",name,0x2A0000+p,n,width,schema,*readers)
    yield from emit("MovieActors",0x844A,6,5,columns("group x y tile attributes"),"DrawSceneActors")
    yield from emit("MovieParticles",0x8557,38,3,particle,"SpawnSceneParticles")
    yield from emit("ParticleCurve",0x867F,19,2,columns("duration rise"),"StepSceneMotion","RaiseSceneParticle")
    yield from emit("PairCurve",0x8738,29,2,columns("duration rise"),"StepSceneMotion","RaiseScenePair")
    yield from emit("FlashSequence",0x88C7,18,2,columns("kind stage"),"TickSceneFlash")
    yield from emit("FlashSounds",0x88EB,20,1,columns("selector"),"TickSceneFlash")
    yield from emit("FlashArguments",0x88FF,4,1,columns("value"),"TickSceneFlash")
    yield from emit("WaveSteps",0x8A40,16,1,columns("increment"),"ScrollSceneWave")
    yield from emit("SceneFall",0x8F4E,9,1,columns("y_low"),"FinishFirstSequence")
    yield from emit("MovieTileSteps",0x91F9,32,1,columns("speed"),"ScrollMovieTiles")
    def ray(row):
        row.value("start_tick",2)
        row.columns("dx dy angle limit")
    yield from emit("MovieRays",0x9318,8,6,ray,"DrawMovieRay","SelectMovieRays")
    yield from emit("MovieGroup",0x9437,1,37,points,"DrawMovieGroup")
    yield from emit("ZoomObjects",0x94AD,8,2,columns("tile attributes"),"ZoomSecondScene")
    yield from emit("SlidingObjects",0xA36A,8,4,columns("tile attributes column row"),"SlideMovieGroup")
    yield from emit("StreakSpeeds",0xA44C,40,1,columns("speed"),"SeedMovieStreaks")
    yield from emit("StreakOrder",0xA474,1,40,streaks,"ActivateMovieStreak")
    yield from emit("WindowRadius",0x1E800,256,1,columns("multiplier"),"DrawSceneWindow")
    yield from emit("RasterStretch",0x1E900,256,1,columns("line"),"StretchSceneRaster")
    yield from table(image,"5L","CaptionOffset",0x3AAF78,56,1,columns("displacement"),"ReadCaptionOffsets")


def overlay(fields):
    from .packing import pack_lane
    cells = fields["rows"]
    require(len(cells)==64 and all(len(r)==64 for r in cells),"Bad Mode 7 layout")
    raw = bytes(cells[y][x] for dy in (0,32) for dx in (0,32)
                for y in range(dy,dy+32) for x in range(dx,dx+32))
    return pack_lane(raw)


def overlay_rows(raw):
    require(len(raw)==4096,"Missing quadrant")
    return dict(rows=[[raw[(y//32*2+x//32)*1024+(y%32)*32+x%32] for x in range(64)] for y in range(64)])


def freeze(fields,offsets):
    require(fields["offsets"]==offsets,"Changed display directory")
    return b"".join(word(i) for i in offsets)


def visuals(image):
    from .packing import read_lane
    from .tiles import pixels
    from .colors import pack_tiles
    for family,p,n,reader in (("ArmyPlaneIndex",0x39B000,12,"LoadArmyMap"),
                              ("CaptionPlaneIndex",0x2FE000,2,"LoadCaptionScene"),
                              ("OverlayIndex",0x3AB9F0,5,"LoadCaptionScene")):
        stream = Reader(image,p)
        values = [stream.number() for i in range(n)]
        require(values==sorted(set(values)) and values[0]==0,"Invalid display directory")
        yield Unit(family,0,p,stream.p,dict(offsets=values.copy()),partial(freeze,offsets=values),(reader,),"5L")
    for i,(p,q) in enumerate(zip(values,values[1:])):
        start,end = 0x3ABC00+p,0x3ABC00+q
        stream = Reader(image,start,end)
        raw,_ = read_lane(stream,4096)
        require(stream.p==end,"Trailing overlay bytes")
        yield Unit("ModeSevenMaps",i,start,end,overlay_rows(raw),overlay,("ExpandOverlayMap","UploadOverlayMap"),"5L")
    for name,p,count,reader in (("ArmyTiles",0x2E0000,64,"LoadArmyBackgroundTiles"),
                                ("ArmyObjects",0x2E8000,16,"LoadArmyObjectTiles"),
                                ("TroopFrames",0x2EA000,32,"AnimateArmyTiles")):
        for i in range(count):
            pos = p+512*i
            fields = dict(tiles=[pixels(image[x:x+32]) for x in range(pos,pos+512,32)])
            yield Unit(name,i,pos,pos+512,fields,partial(pack_tiles,count=16,depth=4),
                       (reader,"QueueCaptionPattern"),"5L")
    for i in range(56):
        p = 0x39E4C0+32*i
        yield Unit("CaptionColors",i,p,p+32,colors(image[p:p+32]),partial(pack_colors,count=16),
                   ("CopyCaptionColors","ApplyArmyPalettes"),"5L")
    def cell(row):
        row.bits(2,tile=10,palette=3,priority=1,flip_x=1,flip_y=1)
    yield from table(image,"5L","ArmyPanelTiles",0x3AAEC1,64,2,cell,"LoadArmyMap")
    yield from table(image,"5L","ArmyPaletteRows",0x3AAF41,11,5,columns("bg1 bg2 bg3 bg4 bg5"),"ApplyArmyPalettes")
    yield from table(image,"5L","OverlayObjects",0x3AB2EF,16,2,columns("x y"),"PlaceOverlaySprites")
    yield from table(image,"5L","OverlayBias",0x3AB30F,256,1,columns("palette_base"),"ConvertOverlayTiles")
    yield from table(image,"5L","CaptionRotation",0x3AAE09,7,16,
                     columns("color0 color1 color2 color3 color4 color5 color6 color7",2),"QueueCaptionPattern")
