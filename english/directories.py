"""Panel coordinates and reader-specific table layouts."""
from struct import pack
from tools.cartridge import require
from .controls import encode
from .layout import pointer
from .commands import slots


def words(*values):
    return pack(f"<{len(values)}H",*values)


def finance(stock):
    origins={4:280,19:8,20:81,21:160,22:264,23:337,24:416,29:128,30:160,31:240,32:288,
             36:72,37:132,38:160,39:224,43:288,44:320}
    for i,x in origins.items():
        yield f"TradeOrigin_{i}",0x43af3+i*4,words(x)
    yield "NegotiationEntries",0x44b72,pointer(0x44b8e,local=0xc4)*10
    for i,(p,n) in enumerate(((0x4884b,3),(0x489ce,6))):
        yield f"HandPositions_{i}",p,bytes([13,93,173])*n
    yield "TradeHeadingRows",0x49a0b,words(104,109,114,136,141,146)
    for i,(left,limit,used,tiles) in enumerate(((1,32,(2,3,6,7,8,9,10,16,17,18,24,25,26,27,28,29),
                                        (*range(160,176,2),*range(192,208,2))),
                                       (5,19,(5,6,10,11,15,16,17,18),range(192,208,2)))):
        columns={x:0x2300+tile for x,tile in zip(used,tiles)}
        yield f"TradeHeadingMap_{i}",0x6c3f80+i*64,words(*(columns.get(x,0x2000)for x in range(left,limit)))
    yield "TradeHighlight",0x6c1100,words(274,282,292,210,220,230,4,5,6,5,5,5)
    yield "CompanyHeadingSuffix",0x6cb660,encode(" Company")


def characters(stock,catalog,controls):
    out=bytearray()
    for actor in range(8):
        p=0x3d1480+8*actor
        count=len(stock[p:p+8].rstrip(b"P"))
        n=count*32+16
        if actor in (0,6):
            dest=0x189200 if actor==0 else 0x19ed40
        dest+=2*n
        out+=pack("<BBHHH",count,0xc0+(dest>>16),n-2,dest%65536-2,0)
    yield "BattleHeaderActors",0x1891c0,out
    yield "PortraitUpperRow",0x5c3300,pack("<HB",0x4847,8)+words(*range(0x23de,0x23fe,2))
    yield "PortraitErase",0x5c3e40,pack("<HHHB",100,0,256,0)
    yield "ProfileDelays",0x23fb30,words(14,14,14,4,9,14,3,2)
    yield "EntryDelays",0x26e3f0,bytes((5,2,16,5,6,3,5,10,8))
    yield "EntryOffsets",0x26e3e0,words(*(224*i for i in range(5)))
    yield "EntryTiming",0x3ff3fc,words(8,16)
    yield "AbilityTabs",0x658280,bytes(62+12*i for i in (0,1,2,3,4,4,5,5))
    rows=bytearray()
    for x,y,tiles in controls["maps"][str(0x23fc00)][:3]:
        rows+=bytes([x,y,len(tiles)])+words(*tiles)
    yield "CreationStats",0x23fb00,rows+b"\xff"
    heading=bytearray()
    pos=0
    for x,y,tiles in controls["maps"][str(0x17fe00)][:9]:
        n=64*len(tiles)
        heading+=words(pos,n)
        pos+=n
    yield "CategoryCopies",0x2b0750,heading
    for i,(p,dest,tile) in enumerate(((0x12ffde,0x4915,0x2238),(0x3d9dc8,0x48ff,0x2218))):
        yield f"BlankMP_{i}",p,pack("<HB",dest,3)+words(0x2000,0x2000,*range(tile,tile+8,2))
    yield "MPTail",0x12fff7,bytes([0x22])+words(0x2000,0x2000)
    yield "SpellHelpFinal",0x52fd1,pack("<HBHHHBHH",0x2f36,10,0x598,0,0x6e68,8,0x5ac,0)
    yield "EquipmentHPJump",0x2a4bf2,pointer(0x2d5f60)+bytes(11)
    yield "InventoryHeadingIndex",0x3df808,words(21)
    yield "DuplicateHeading",0x3df8b5,bytes([51])
    for i,(event,offset) in enumerate(((0x842,0),(0x400,4),(0x40d,6),(0xb61,10),(0x412,12))):
        r=catalog.index[f"{event:03X}"]
        yield f"DialogueEnd_{event:03X}",0x67a500+offset,words((r["start"]+r["length"])%65536)+(words(130) if not i else b"")


def armies(source):
    for key,p,count in (("castle",0x580f4c,40),("totalRows",0x58244d,6),("captains",0x587576,38),
                          ("units",0x58340d,64),("unitTotals",0x5834fc,6),("awards",0x6bc402,8)):
        table=source[key]
        require(len(table)==count,"Army table "+key)
        yield "ArmyTable_"+key,p,words(*table)
    yield "ArmyTotalStrips",0x582cef,words(*(0x3b95+16*i for i in range(20)))
    yield "ArmyWideQueue",0x653f20,pack("<HHBHHHHH",8,33,0x68,0x6dd8,0x6df8,4,32,1)


def remaining(source):
    for p,row,art,wait in ((0x6a9780,1,0xa000,1277),(0x6a9790,2,0xa000,1551),
                           (0x6a98a0,1,0x94c0,1557),(0x6a98b0,2,0x94c0,1566),(0x6a9990,2,0x94c0,1321)):
        origin,n,dest=slots(row,5,176,art,wait)
        yield f"MoveSchedule_{p:06X}",p,words(10,5,origin,row,n,dest,art,wait)
    out=bytearray()
    for line in source["mp"]:
        require(len(line)==8 and set(line)<=set("0123"),"MP tile")
        out.extend(sum((int(c)>>plane&1)<<(7-x) for x,c in enumerate(line))for plane in range(2))
    require(len(out)==16,"MP label height")
    yield "CombatMPTile",0x3ef9c0,out


def render(stock,catalog,controls,source):
    yield from finance(stock)
    yield from characters(stock,catalog,controls)
    yield from armies(source)
    yield from remaining(source)
