"""Secondary views over the D7 assembly and cross-checks against the staff readers."""
from functools import partial

from .. import credits
from ..cartridge import require
from .archive import Unit
from .fixed import table,columns
from .packing import word


def demo(row):
    row.value("mode",2)
    row.columns("formation backdrop")
    for actor in row.rows("party",5):
        actor.value("member")
    row.value("option")
    active = 0
    for i,enemy in enumerate(row.rows("enemies",5)):
        if enemy.value("id",2)!=65535:
            require(i==active,"Staff enemy after sentinel")
            active += 1
    require(active,"No staff enemies")


def action(row):
    require(row.value("command") in (2,4,5),"Staff command")
    slots = [v.value("source") for v in row.rows("actors",5)]
    n = row.value("count",maximum=5,minimum=1)
    require(max(slots[:n])<5 and slots[n:]==[255]*(5-n),"Staff actors")
    row.value("argument")
    for field in row.rows("packet_0f0c",5):
        field.value("value")
    row.value("all_targets",maximum=1)


def transfer(row):
    n,p,q = row.columns("bytes source vram",2)
    require(n and n%2==0 and p+n<=65536 and q+n//2<=32768,"Staff DMA")


def position(row):
    row.value("y",maximum=27)
    row.value("x",maximum=31)


def pack_card(fields,n):
    ids = fields["strings"]
    require(len(ids)==n and all(type(i) is int and 0<=i<69 for i in ids),"Staff line references")
    return bytes(ids+[255])


def views(image):
    for name,schema,reader in (("StaffDemos",demo,"PlaceStaffParty"),("StaffActions",action,"PlayStaffAction"),
                              ("EndTransfers",transfer,"TransferEndGraphics"),
                              ("EndObjects",columns("x y tile attributes"),"CopyEndSprites"),
                              ("StaffPositions",position,"LocateStaffLine")):
        start,count = credits.LAYOUTS[name][:2]
        size = credits.stride(name)
        credits.inspect(name,image[start:start+size*count],image)
        yield from table(image,"5L",name,start,count,size,schema,reader)
    for index,page in enumerate(credits.cards(image)):
        p = 0x17ED18+2*index
        start = page[0][4]-0xC00000
        def address(fields,ptr=start&65535):
            require(fields["pointer"]==ptr,"Moved staff page")
            return word(ptr)
        yield Unit("StaffPageIndex",index,p,p+2,dict(pointer=start&65535),address,("ShowStaffPage",),"5L")
        yield Unit("StaffCards",index,start,start+len(page)+1,dict(strings=[r[1] for r in page]),
                   partial(pack_card,n=len(page)),("ShowStaffPage",),"5L")
