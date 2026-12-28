"""FE:7F5B encounter descriptions. Mode selects parameter and formation readers."""
from functools import partial

from ..cartridge import require
from .archive import Unit
from .background import directory
from .packing import Reader
from .records import decode,encode


def enemy(row, name="enemy", empty=False):
    with row.child(name) as e:
        word = e.bits(2,id=13,flags=3)
        require(word&8191<320 or (empty and word==65535),"Invalid enemy selector")


def script(row):
    n = row.value("script")
    require(n==255 or n<8,"Unknown enemy script")


def record(row, short=False):
    mode = row.value("mode",maximum=20)
    require(row.value("messages") in (*range(8),255),"Bad battle text reference")
    row.bits(lead_scale=4,other_scale=4)
    row.value("flags",2)
    row.value("backdrop")
    if mode in (0,1,3):
        row.bits(lead_group=4,companion_group=4)
        row.bits(rank_delta=7,negative=1)
        if mode==3:
            enemy(row)
            row.value("layout",maximum=15)
    elif mode in (4,5,9,11,16,18):
        enemy(row)
        if mode==9:
            row.columns("condition_mask condition_offset")
        if mode in (5,11,16,18):
            row.columns("x y")
        if mode==11:
            enemy(row,"guest")
            row.columns("guest_x guest_y")
        if mode==16:
            row.columns("arrival_round period")
            row.value("layout",maximum=15)
            for slot in row.rows("reinforcements",5):
                enemy(slot)
    elif mode in (10,12,13,15,17,19,20):
        n = row.value("count",maximum=6 if mode==13 else 5,minimum=1)
        for slot in row.rows("roster",n):
            enemy(slot)
        if mode in (10,12):
            for point in row.rows("positions",n):
                point.columns("x y")
            if mode==12:
                enemy(row,"guest")
        elif mode!=13:
            row.value("layout",maximum=15)
            if mode==17:
                script(row)
            elif mode==20:
                row.value("initiative")
            else:
                row.columns("delay parameter exit_message")
    elif mode==14:
        row.value("layout",maximum=15)
        for slot in row.rows("initial",5):
            enemy(slot,empty=True)
        if short:
            # ID F2 ends here. ReadEncounterWaveFields reads eight bytes of F3
            # and four bytes of F4. SelectWaveScript reads F4 byte four.
            return
        for slot in row.rows("reserve",5):
            enemy(slot,empty=True)
        row.columns("refill_limit refill_chance")
        count = row.value("pattern_count")
        for pattern in row.rows("waves",count):
            for slot in pattern.rows("slots",5):
                enemy(slot,empty=True)
        for option in row.rows("choices",count):
            script(option)
    else:
        raise ValueError("Mode absent from directory")


def pack(fields, mode, short):
    require(fields["mode"]==mode,"Changing the spawn reader is unsafe")
    return encode(partial(record,short=short),fields)


def extract(image):
    table,starts = directory("EncounterIndex",image,0x3E7F5B,256,0xFE0000,2,"LocateEncounter")
    yield Unit(table.family,0,table.start,table.end,table.fields,table.encode,table.readers,"5G")
    require(starts==sorted(set(starts)) and starts[0]==table.end and starts[-1]==0x3E8C32,"Encounter directory")
    for i,(p,q) in enumerate(zip(starts,starts[1:]+[0x3E8C3A])):
        s = Reader(image,p,q)
        fields = decode(partial(record,short=i==242),s)
        require(s.p==q and (i!=242 or fields["mode"]==14),f"Encounter size {i}")
        yield Unit("Encounters",i,p,q,fields,partial(pack,mode=fields["mode"],short=i==242),
                   ("ReadEncounterHeader","AssembleEnemyGroup"),"5G")
