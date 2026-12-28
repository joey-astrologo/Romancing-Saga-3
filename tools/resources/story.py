"""Dialogue chrome, journal tests, new game defaults and timed map sequences."""
from functools import partial

from ..cartridge import require
from .archive import Unit
from .colors import colors,pack_colors,pack_tiles
from .fixed import table,columns
from .packing import Reader
from .records import decode,encode
from .tiles import pixels


def journal(row):
    row.value("flag")
    v = row.bits(maximum=4,minimum=4)
    require(v>>4<=v&15,"Invalid journal bounds")
    n = row.value("entry")
    require(n<64 or (n==255 and v==255),"Invalid journal ID")


def window(row):
    row.columns("left top frame_width frame_height attribute tail tail_position inset_x inset_y columns rows")
    for _ in range(5):
        row.marker(0)


def flag(row):
    row.bits(odd=4,even=4)


def bag(row):
    row.value("item")
    row.value("quantity",maximum=99)


def timed(row):
    for command in row.rows("commands",stop=255):
        code = command.value("code",maximum=254)
        if code==254:
            command.value("delay")
        elif code==253:
            command.value("cue")
        elif code<251:
            command.columns("column row")


def timed_index(row):
    last = 0xEE00
    for item in row.rows("sequences",64):
        last = item.value("offset",2,minimum=last,maximum=0xF27A)


def pack_index(fields,starts):
    require([v["offset"] for v in fields["sequences"]]==starts,"Unsafe timed sequence relocation")
    return encode(timed_index,fields)


def sequences(image):
    p = 0x3CED80
    index = decode(timed_index,Reader(image,p,p+128))
    starts = [item["offset"] for item in index["sequences"]]
    require(starts[0]==0xEE00 and starts[-1]==0xF27A,"Timed sequence limits")
    yield Unit("TimedMapIndex",0,p,p+128,index,partial(pack_index,starts=starts),("StartTimedSequence",),"5J")
    positions = sorted(set(starts))
    for a,b in zip(positions,positions[1:]+[0xF27B]):
        stream = Reader(image,0x3C0000+a,0x3C0000+b)
        fields = decode(timed,stream)
        require(stream.p==stream.end,"Timed map sequence tail")
        yield Unit("TimedMapScripts",a,0x3C0000+a,stream.end,fields,partial(encode,timed),
                   ("StepTimedStream","DrawTimedStamp"),"5J")


def initial(image):
    def rows(name,p,n,width,schema,first=0):
        return table(image,"5J",name,0x3DEE00+p-0xF30E,n,width,schema,
                     "InitializeFixedLeader","InitializeChosenLeader",first=first)
    yield from rows("StartingWallet",0xF319,1,3,lambda r:(r.value("party_size",maximum=6),r.value("funds",2)))
    yield from rows("StartingBag",0xF32A,32,2,bag)
    yield from rows("StartingStorage",0xF36A,256,1,columns("quantity"))
    yield from rows("StartingFlags",0xF46A,128,1,flag)
    yield from rows("StartingArts",0xF50A,32,1,columns("learned_msb_first"))
    yield from rows("StartingCombinations",0xF52E,4,1,columns("learned_msb_first"))
    yield from rows("StartingRanks",0xF532,17,1,columns("rank"))
    yield from rows("StartingOptions",0xF543,1,4,columns("schools repeat sound saved_sound"))
    yield from rows("StartingReturn",0xF547,1,4,lambda r:(r.value("map",2),r.columns("x y")))
    yield from rows("StartingBattleCount",0xF54C,1,2,columns("count",2))


def extract(image):
    yield from sequences(image)
    yield from initial(image)
    yield from table(image,"5J","JournalRules",0x3DFD46,41,3,journal,"GatherJournalEntries")
    yield from table(image,"5J","WindowPresets",0x3DEB00,41,16,window,"PositionWindow","InitializeTextSlot")
    start = 0x3DE000
    fields = dict(tiles=[pixels(image[p:p+16]) for p in range(start,start+2048,16)])
    yield Unit("WindowTiles",0,start,start+2048,fields,partial(pack_tiles,count=128,depth=2),
               ("LoadFieldTextTiles","UploadDiagramTiles"),"5J")
    for i in range(4):
        p = 0x3DE802+i*32
        yield Unit("WindowColors",i,p,p+30,colors(image[p:p+30]),partial(pack_colors,count=15),
                   ("LoadFieldTextTiles","QueueFieldTextTiles"),"5J")
