"""Inline FF display programs, C4 sprite resources and FA army sequences."""
from functools import partial

from ..cartridge import require
from ..spc import vector
from .fixed import columns
from .residual_battle import rows,variable
from .residual_field import tile_row


def motion(row):
    for step in row.rows("steps",stop=255):
        x,y = step.columns("dx dy")
        require(x!=255,"Ambiguous army motion terminator")
        if x==0 and y==255:
            step.value("wait",2)
        else:
            step.value("tile")
            step.bits(low=1,palette=3,reserved=2,toggle_x=1,toggle_y=1)


def panel(row):
    for v in row.rows("commands",stop=255):
        v.value("handler",maximum=9)


def army(image):
    for name,p,n,width,schema,reader in (
        ("PanelMargins",0xAE79,1,1,columns("inset"),"SetArmyPanelWindow"),
        ("EnemyTail",0xAE81,13,2,columns("left right"),"DrawEnemyPanelTail"),
        ("PartyTail",0xAE9B,13,2,columns("left right"),"DrawPartyPanelTail"),
        ("ArmyIndicators",0xAEB5,6,2,columns("x y"),"SetArmyIndicators"),
        ("MotionIndex",0xB069,3,2,columns("program",2),"QueueArmyMotion"),
        ("ArmySpace",0xB1EA,1,1,columns("space"),"MeasureArmyLabel"),
        ("ArmyDigitGlyphs",0xB1EB,10,2,columns("lead digit"),"DrawArmyDigit"),
        ("ArmyDigitObjects",0xB24C,10,2,columns("tile attributes"),"SetArmyObjectDigits"),
        ("MatrixSteps",0xB40F,112,2,columns("zoom_delta",2),"BuildArmyLineMatrices"),
        ("ArmyRandom",0xB4EF,256,1,columns("value"),"StepArmyRandom"),
        ("ArmyQuadrant",0xB5EF,129,2,columns("sine cosine"),"SignedArmyTrig"),
        ("ArmyAngle",0xB6F1,32,2,columns("ratio",2),"FindArmyAngle")):
        yield from rows(image,name,0x3A0000+p,n,width,schema,reader)
    offsets = [vector(image,p) for p in range(0x3AB069,0x3AB06F,2)]
    require(offsets==[0,65,230],"Wrong army motion offsets")
    for p,q in zip(offsets,offsets[1:]+[379]):
        yield variable(image,"ArmyMotions",0x3AB06F+p,0x3AB06F+q,motion,"TickArmyMotions","ApplyArmyMotion",slot=p)
    for p,q in ((0xB26F,0xB273),(0xB273,0xB278),(0xB278,0xB27C),(0xB27C,0xB27F)):
        yield variable(image,"ArmyPanelScripts",0x3A0000+p,0x3A0000+q,panel,"RunArmyPanel",slot=p)


def portrait(row):
    for cell in row.rows("cells",16):
        cell.value("tile")
        cell.bits(unused=5,blank=1,mirror=1,upper=1)


def pointer_effect(row):
    for sprite in row.rows("frames",stop=0):
        sprite.value("ticks",minimum=1)
        sprite.columns("dx dy tile attributes")


def hdma(row,fields):
    for run in row.rows("runs",stop=0):
        run.value("line_count",minimum=1)
        run.columns(fields)


def trade(image):
    yield from rows(image,"TradeFill",0x4C738,1,1,columns("fill"),"FillTradeRam","FillTradeVram")
    yield from rows(image,"CoinPositions",0x4C746,2,24,
                    lambda row:[slot.value("x") for slot in row.rows("slots",24)],
                    "SpawnSmallTradeCoin","SpawnLargeTradeCoin")
    for p,q,names,reader in (
        (0xC7AE,0xC7CD,"mode mosaic screen_a screen_b","LoadNegotiationTiles"),
        (0xC7CD,0xC7E0,"scroll_low scroll_high","LoadNegotiationTiles"),
        (0xC7E0,0xC7E7,"pointer_low pointer_high","InitNegotiationDisplay"),
        (0xC7E7,0xC7EE,"pointer_low pointer_high","InitNegotiationDisplay"),
        (0xC7EE,0xC7FB,"pointer_low pointer_high","OpenTradeChallenge"),
        (0xC7FB,0xC808,"pointer_low pointer_high","InitTradeDashboard"),
        (0xC808,0xC815,"main sub","LoadTradeDashboard"),
        (0xC815,0xC81F,"main sub","InitNegotiationDisplay")):
        yield variable(image,"TradeHdma",0x40000+p,0x40000+q,partial(hdma,fields=names),reader,slot=p)
    yield from rows(image,"PortraitLayouts",0x4C977,39,32,portrait,"BuildTradePortrait")
    for p in (0xC73A,0xC740):
        yield variable(image,"TradePointer",0x40000+p,0x40006+p,pointer_effect,"AnimateTradePointer",slot=p)
    yield from rows(image,"CoinHeights",0x4C776,24,1,columns("initial_y"),"InitTradeCoins")
    yield from rows(image,"CoinArcs",0x4C7A6,2,4,columns("base curve",2),"SpawnSmallTradeCoin","SpawnLargeTradeCoin")


def layout(row,wide):
    w = row.value("columns",minimum=1,maximum=32)
    h = row.value("height",minimum=1,maximum=32)
    for line in row.rows("rows",h):
        for cell in line.rows("cells",w):
            if wide:
                cell.value("tile")
                cell.bits(page=1,palette=3,priority=2,mirror=1,invert=1)
            else:
                cell.value("pattern")


def offsets(image,base,count,end,table,reader,wide=True):
    roots = sorted({vector(image,0x3F0000+base+i*2) for i in range(count)})
    require(roots[0]==base+count*2 and roots[-1]<end,"Misplaced legend pattern")
    for p,q in zip(roots,roots[1:]+[end]):
        yield variable(image,table,0x3F0000+p,0x3F0000+q,partial(layout,wide=wide),reader,slot=p)


def bands(row):
    lengths = row.columns("height0 height1 height2 height3 height4",2)
    ends = row.columns("end0 end1 end2 end3 end4",2)
    require([sum(lengths[:i+1]) for i in range(4)]==ends[:4],"Broken band edges")
    for v in row.rows("starts",5):
        n = v.value("offset",2,18)
        require(n%2==0,"Misaligned band phase")
    for v in row.rows("periods",5):
        v.value("reload",2)
    for v in row.rows("wave",10):
        v.value("displacement",2)
    row.value("restart",2,32768,32768)


def field(image):
    def ff(name,pos,n,stride,schema,reader):
        return rows(image,name,0x3F0000+pos,n,stride,schema,reader)
    yield from ff("OpeningStrip",0x5A7A,12,1,columns("tile"),"ShowOpeningScreen")
    yield from ff("ChoiceCells",0x6321,27,2,partial(tile_row,n=1),"QueueTitleChoices")
    yield from ff("DetailCells",0x6357,35,2,partial(tile_row,n=1),"QueueTitleDetails")
    yield from ff("WalkWidths",0x65C3,9,1,columns("step"),"SetObjectPace")
    yield from ff("WalkTicks",0x65CC,8,1,columns("ticks"),"SetObjectPace")
    yield from ff("WalkDelays",0x65D4,16,1,columns("delay"),"SetObjectPace")
    yield from ff("VerticalScroll",0x6DC2,9,2,columns("y_or_restart",2),"AdvanceVerticalScroll")
    yield from ff("MapScroll",0x6E2A,5,4,columns("x_or_restart y",2),"AdvanceMapScroll")
    for name,p,n,key,reader in (
        ("BandAHeight",0x6E3E,13,"lines","RunBandsA"),("BandAEnd",0x6E58,13,"end","RunBandsA"),
        ("BandClocks",0x6E72,11,"mask","ResetBandClocks"),("BandAStep",0x6E88,11,"delta","RunBandsA"),
        ("BandBHeight",0x6E9E,13,"lines","RunBandsB"),("BandBEnd",0x6EB8,13,"end","RunBandsB"),
        ("BandBStep",0x6EE8,11,"delta","RunBandsB")):
        yield from ff(name,p,n,2,columns(key,2),reader)
    yield from ff("FiveBands",0x6EFE,3,62,bands,"ResetFiveBands")
    yield from ff("InsetWindow",0x6FB8,16,2,columns("left right"),"PrepareInsetSprites")
    for name,p,n,reader in (("LinePhaseA",0x6FD8,64,"AdvanceLinePhaseA"),
                            ("ReversePhase",0x7058,64,"ReverseLinePhase"),
                            ("WaveD",0x70D8,64,"AdvanceWaveD"),
                            ("LinePhaseB",0x7158,64,"AdvanceLinePhaseB"),
                            ("Distortion",0x71D8,32,"ComputeFieldDistortion"),
                            ("ThirdWave",0x7218,32,"AdvanceThirdWave"),
                            ("TwoAxis",0x7258,32,"RunTwoAxisLines"),
                            ("WaveE",0x7298,64,"AdvanceWaveE"),
                            ("ColumnWave",0x7464,16,"WaveFieldColumns"),("LineWave",0x7484,16,"WaveFieldLines")):
        yield from ff(name,p,n,2,columns("displacement",2),reader)
    yield from ff("WindowPulse",0x7318,16,1,columns("delta"),"PulseWindowLines")
    yield from ff("BandCurve",0x7BA1,16,1,columns("factor"),"MakeBackdropBands")
    yield from ff("WindowMask",0x91B0,25,1,columns("width_or_stop"),"ShapeFieldWindow")
    yield from ff("DescentIndex",0x88C9,3,2,columns("source",2),"StampDescentTiles")
    yield from offsets(image,0x88C9,3,0x892A,"DescentStamps","StampDescentTiles",False)
    yield from offsets(image,0x36F9,14,0x38E5,"LegendObjects","BuildLegendObjects")
    yield from offsets(image,0x8609,8,0x8863,"LegendOverlays","DrawLegendOverlay")


def extract(image):
    yield from army(image)
    yield from trade(image)
    yield from field(image)
