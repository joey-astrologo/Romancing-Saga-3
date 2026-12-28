"""Residual C3/C5, D7, E6 and FE readers, including inline and overlapping tables."""
from functools import partial

from ..cartridge import require
from .archive import Unit
from .colors import colors,pack_colors,pack_tiles
from .fixed import table,columns
from .packing import Reader
from .records import decode,encode
from .tiles import pixels


def rows(image,name,start,count,stride,schema,*consumers,first=0):
    return table(image,"5N",name,start,count,stride,schema,*consumers,first=first)


def variable(image,name,start,end,schema,*consumers,slot=0):
    stream = Reader(image,start,end)
    fields = decode(schema,stream)
    require(stream.p==end,f"Trailing {name} data")
    return Unit(name,slot,start,end,fields,partial(encode,schema),consumers,"5N")


def palette(image,name,p,count,size,*readers):
    for i in range(count):
        q = p+2*size
        yield Unit(name,i,p,q,colors(image[p:q]),partial(pack_colors,count=size),readers,"5N")
        p = q


def tiles(image,name,start,count,depth,*readers):
    stride = depth*8
    end = start+count*stride
    grid = [pixels(image[p:p+stride]) for p in range(start,end,stride)]
    return Unit(name,0,start,end,dict(tiles=grid),partial(pack_tiles,count=count,depth=depth),readers,"5N")


def threshold(row):
    seen = set()
    for group in row.rows("actions",stop=255):
        action = group.value("action",maximum=254)
        require(action not in seen,"Duplicate battle animation action")
        seen.add(action)
        n = group.value("count",minimum=1)
        last = -1
        for entry in group.rows("steps",n):
            limit = entry.value("through")
            require(limit>last,"Reversed proficiency bands")
            last = limit
            entry.value("animation")
        # 08 compares the weapon itself, not proficiency.
        require(last==(4 if action==8 else 255),"No upper animation band")


def menu_packet(row):
    for packet in row.rows("labels",stop=255):
        packet.value("column",maximum=31)
        packet.value("line",maximum=31)
        n = packet.value("count",minimum=1)
        for cell in packet.rows("cells",n):
            cell.value("offset",2)


def menu(image):
    yield from rows(image,"OrderSounds",0x38C8D,3,1,columns("effect"),"PlayPartyOrderEffect")
    yield from rows(image,"CaptionBandSpeed",0x3ECDD,4,3,columns("fraction integer skipped"),"AdvanceCaptionBands")
    for i,(p,q,reader) in enumerate(((0x4360,0x43A8,"PrepareTechniquePanel"),
                                     (0x43A8,0x43B4,"PrepareTechniquePanel"),(0x45E9,0x45F7,"GatherKnownArts"))):
        yield variable(image,"TechniqueLabels",0x50000+p,0x50000+q,menu_packet,reader,slot=i)
    for name,p,n,key,reader in (
        ("TechniqueIcons",0x43B4,9,"sprite","DrawTechniqueIcons"),
        ("ArtGroups",0x45F7,15,"group","GatherKnownArts"),
        ("ArtClasses",0x46A5,16,"category","FindArtClass"),
        ("ArtSymbols",0x46B5,16,"sprite","FindArtClass"),
        ("SchoolOfferStarts",0x5090,4,"first_spell","ListSchoolOffers"),
        ("SchoolDisplay",0x51A4,8,"school","ResolveSchoolRow"),
        ("SchoolRestrictions",0x51AC,8,"ban_mask","ListAvailableSchools"),
        ("SchoolLabels",0x530E,6,"sprite","GetSchoolLabel"),
        ("ArmorColumns",0x6A48,8,"column","DrawArmorAttributes"),
        ("ArmorSpacing",0x6A50,8,"advance","DrawArmorFlags")):
        yield from rows(image,name,0x50000+p,n,1,columns(key),reader)
    yield from rows(image,"PanelPenalties",0x3E9FA2,8,2,columns("armor flags"),"CollectPanelStats")
    yield variable(image,"RestoredWeapons",0x3E9FB2,0x3E9FB8,
                   lambda r:[v.value("weapon",maximum=254) for v in r.rows("ids",stop=255)],"TestRestoredWeapon")


def battle(image):
    for name,p,count,first in (("ActionAnimations",0xE1E6,256,0),("OtherAnimations",0xE2E6,256,0),
                               ("SpellAnimations",0xE3E6,48,32),("GroupAnimations",0xE416,16,80)):
        yield from rows(image,name,0x170000+p,count,1,columns("animation"),"SelectBattleAnimation",first=first)
    for i,(p,q) in enumerate(((0xE426,0xE49D),(0xE49D,0xE4D4))):
        yield variable(image,"AnimationBands",0x170000+p,0x170000+q,threshold,"ChooseBattleAnimation",slot=i)
    yield from rows(image,"WeaponScales",0x17E4D4,32,1,lambda r:r.bits(skill=4,coefficient=4),"SetBattleWeaponLevel")
    yield from rows(image,"CombinedMasks",0x17E5AA,4,2,columns("command school_mask"),"MatchCombinationSchool")
    yield from rows(image,"SpellOrders",0x17E5B2,6,1,columns("default_spell"),"ChooseSpellOrder")
    yield from rows(image,"FormationPageIndex",0x17E5B8,6,2,columns("page",2),"FilterFormationPage",first=1)
    pages = [int.from_bytes(image[p:p+2],"little") for p in range(0x17E5B8,0x17E5C4,2)]
    require(pages==[0xE5C4,0xE5C6,0xE5C9,0xE5CD,0xE5D2,0xE5D2],"Wrong formation pages")
    for i,(p,q) in enumerate(zip(pages,pages[1:5]+[0xE5DE]),1):
        yield variable(image,"FormationPages",0x170000+p,0x170000+q,
                       lambda r:[v.value("formation",maximum=31) for v in r.rows("rows",stop=255)],
                       "FilterFormationPage",slot=i)
    yield from rows(image,"FormationTitles",0x17E5DE,5,1,columns("first"),"DrawNumberedFormationTitle",first=1)
    yield from rows(image,"DuelLabels",0x17E630,12,1,columns("label"),"ShowDuelSlot","LabelFormationPositions")
    # The reader wraps at 0400. Store each dividend at its actual index.
    yield from rows(image,"BattleRandom",0x17E63C,1024,1,columns("dividend"),"RollBattleRange")


def curve(row,repeat_axis):
    a = row.value("repeat" if repeat_axis else "count",minimum=1)
    b = row.value("count" if repeat_axis else "repeat",minimum=1)
    require(a*b<=256,"Line buffer overflow")
    for item in row.rows("samples",b if repeat_axis else a):
        item.value("value")


def effects(image):
    yield from palette(image,"BlendTargets",0x26B000,18,16,"FxLoadE6BlendTarget")
    yield from palette(image,"FlashingColors",0x26B400,2,16,"AlternateEnemyHighlights")
    yield from palette(image,"CyclingColors",0x26B440,8,16,"CycleEnemyColorsA","CycleEnemyColorsB")
    for name,p,reader in (("ArcA",0xBC40,"MeasureArc"),("ArcB",0xBD40,"MeasureArc"),
                          ("WaveHeights",0xBE40,"FxWaveTargetColumns")):
        yield from rows(image,name,0x260000+p,256,1,columns("amplitude"),reader)
    yield from rows(image,"AngleLimits",0x26BF40,256,2,columns("ratio",2),"FindTrackAngle")
    for lo,hi,axis,readers in ((0xC140,0xC34A,True,("FxRepeatScrollCurve","FxPrepareScrollSteps","BuildTargetBand")),
                               (0xC34A,0xC635,False,("FxLoadLineTargets","FxLoadLineColors"))):
        p = lo
        while p<hi:
            q = p+2+image[0x260000+p+int(axis)]
            yield variable(image,"ScrollCycles" if axis else "LineRuns",0x260000+p,0x260000+q,
                           partial(curve,repeat_axis=axis),*readers,slot=p)
            p = q
        require(p==hi,"Wrong curve region")
    yield tiles(image,"StatusTiles",0x26EE00,32,4,"UploadStatusTiles")
    yield tiles(image,"BattleSymbols",0x26F200,64,4,"UploadBattleSymbols")
    yield tiles(image,"FrameTiles",0x3EF000,192,2,"CopyBattleFrame","PrepareShiftedFrame")
    yield from palette(image,"FrameAccents",0x3EFC00,1,16,"SetBattleAccentColors")
    yield from palette(image,"PanelColors",0x3EFC20,2,16,"LoadBattlePanelColors")


# The second grammar adds two repeat counts ahead of a single shared grid.
# Physical order switches twice. Derive the starts independently of the users.
GRIDS = ((0xCA00,0xE16C,False),(0xE16E,0xE594,False),(0xE594,0xF9E2,True),
         (0xF9E2,0xFB6D,False),(0xFB6D,0xFF1A,True))


def grid(row,repeated):
    if repeated:
        row.value("repeat_x",maximum=32,minimum=1)
        row.value("repeat_y",maximum=32,minimum=1)
    width = row.value("width",maximum=32,minimum=1)
    height = row.value("height",maximum=32,minimum=1)
    for line in row.rows("lines",height):
        for cell in line.rows("cells",width):
            cell.bits(tile=6,flip_x=1,flip_y=1)


def patterns(image):
    from . import tracks
    starts = set()
    for p,end,repeated in GRIDS:
        while p<end:
            starts.add(p)
            t = 0x280000+p+2*int(repeated)
            q = t+2+image[t]*image[t+1]-0x280000
            require(q<=end,"Effect grid overruns its pool")
            readers = ("StampEffectPattern","StampEffectBlock") if repeated else (
                "DrawEffectSprite","EmitEffectRows","EmitFlippedEffectRows")
            yield variable(image,"EffectStamps" if repeated else "EffectSprites",0x280000+p,
                           0x280000+q,partial(grid,repeated=repeated),*readers,slot=p)
            p = q
    _,live = tracks.discover(image,tracks.descriptors(image))
    refs = {tracks.get(image,p+1) for p in live if 1<=image[p]<=6}
    require(len(refs)==756 and refs<=starts and 0xDC30 in starts,"Invalid E8 grid pointer")
    require({tracks.get(image,p+2) for p in live if image[p]==0xE7}=={0xFF25,0xFF31},"E8 window pointer")
    yield from rows(image,"EffectWindows",0x28FF25,8,3,columns("control low high"),"FxLoadWindowRecords")
    # 7A50..7ADF is also selected via effect opcode 3F. Keep the 5E owners.
    yield from palette(image,"EffectFour",0x227200,48,4,"FxLoadFourColors")
    yield from palette(image,"EffectEight",0x227380,109,8,"FxLoadEightColors")
    yield from palette(image,"EffectEightTail",0x227AE0,2,8,"FxLoadEightColors")
    yield from palette(image,"EffectSixteen",0x227B00,40,16,"FxLoadSixteenColors","FxRecolorResults")


def extract(image):
    yield from menu(image)
    yield from battle(image)
    yield from effects(image)
    yield from patterns(image)
