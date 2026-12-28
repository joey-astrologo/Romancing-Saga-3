"""C5 keyboard, menu map packets, roster and solo battle feedback."""
from string import ascii_uppercase, ascii_lowercase
from struct import pack
from itertools import groupby

from tools.cartridge import require
from .interface import digits
from .layout import pointer
from .lettering import paint
from .names import CODES

MAPS={0x17f510:11,0x57f510:11,0x17fe00:10,0x23fc00:12}
UPLOADS={0x5c3340:1,0x5cfe00:7}
POPUPS={0x22f773:(26,2),0x22f9be:(104,8),0x22fa26:(26,2),0x22fa40:(19,2)}


def encode(text):
    require(all(c in CODES for c in text),"Unsupported keyboard code")
    return bytes(CODES[c] for c in text)


def keys(stock,rows):
    require(len(rows)==8 and all(0<len(name)<=8 for name in rows),"Party default names")
    yield "PartyDefaults",0x529a0,b"".join(encode(name.ljust(8)) for name in rows)
    yield "KeyboardActions",0x52a00,encode("CAPSabc START:  OK")
    yield "KeyboardDelete",0x52a20,encode("B: DEL ")
    for page,chars in enumerate((ascii_uppercase,ascii_lowercase)):
        nav=0x585c9+page*99
        cursor=bytearray([255])*99
        codes=bytearray([80])*81
        for i,c in enumerate(chars):
            cell=i//5*11+i%5*2 if i<25 else 59
            index=stock[nav+cell]
            require(index<81 and codes[index]==80,"Invalid keyboard index")
            cursor[cell]=index
            codes[index]=CODES[c]
        yield f"KeyCursor_{page}",nav,cursor
        yield f"KeyCode_{page}",0x3dfaed+page*81,codes


def layouts(source):
    for p,n in MAPS.items():
        rows=source["maps"][str(p)]
        require(len(rows)==n,"Map rows")
        result=bytearray()
        for i,(x,y,tiles) in enumerate(rows):
            if p==0x17fe00 and i==9:
                result.append(255)  # Forget uses its own list
            require(0<=x<32 and 0<=y<32 and 0<len(tiles)<=12 and all(0<=t<1024 for t in tiles),"Menu map")
            result+=pack(f"<3B{len(tiles)}H",x,y,len(tiles),*tiles)
        # Sycamore leaves the existing sentinel in place.
        if p!=0x17f510:
            result.append(255)
        yield f"MenuLayout_{p:06X}",p,result
    for p,n in UPLOADS.items():
        rows=source["packets"][str(p)]
        require(len(rows)==n,"DMA row count")
        data=bytearray()
        for dest,tiles in rows:
            require(0x4800<=dest<0x4c00 and 0<len(tiles)<=12,"DMA destination")
            data+=pack("<HB",dest,len(tiles))
            for tile in tiles:
                require(0<=tile<1022,"DMA tile")
                data+=pack("<HH",0x2000+tile,0x2000+tile+2*bool(tile))
        yield f"ProfileUpload_{p:06X}",p,data+b"\xff\x00"
    yield "RosterDelays",0x23fc80,pack("<8H",1,1,1,1,1,1,4,3)
    yield "AgeDelays",0x3ffb00,pack("<HH",85,80)


def roster(stock):
    font=digits(stock)
    hp=bytes(10)+bytes(sum(128>>x for x,y in glyph if y==row)for glyph in font for row in range(3,13))
    low,high=0x2f3c3f,0x3d61c0
    yield "HPDigitsLow",low,hp[:60]
    yield "HPDigitsHigh",high,hp[60:]
    yield "HPDigitIndex",0xce9bc,b"".join(pointer(low+10*i if i<6 else high+10*(i-6))for i in range(11))
    masks={20:0x3ddfa1,22:0x3ddfbf,27:0x3ddfdd,33:0x225fb2,16:0x225fd0,19:0x3d97b2,24:0x3d97d0}
    for age,pos in masks.items():
        points={(11+10*i+x,y) for i,n in enumerate(divmod(age,10)) for x,y in font[n]}
        yield f"AgeMask_{age}",pos,bytes(sum(128>>j for j in range(8) if (col+j,y+r) in points)
                                         for r in range(5)for col in (8,16,24)for y in (3,8))
    yield "AgeJumpAndTable",0x3ffa22,b"\x4c"+pack("<H",0xf0aa)+b"".join(
        pointer(masks[age])for age in (20,20,16,22,33,27,19,24))+bytes(3)


def notices(font,labels):
    banks=[bytearray(),bytearray()]
    idx=bytearray()
    for i,(line,n,_) in enumerate(labels["battle"]["growth"][3:]):
        require(line.endswith(" Level Up!"),"Unknown growth variant")
        text=line[:-10]+" Up!"
        col,span,shift={11:(22,136,-2),10:(21,120,-1),8:(21,104,0),7:(20,96,-3)}[n]
        width=font.size(text)
        require(width<=span-8,"Solo growth clipped")
        bank=int(i>=6)
        idx.extend([col,n,128+shift+(span-width)//2,bank*128+len(banks[bank])])
        banks[bank]+=bytes(c-128 for c in font.encode(text))+b"\xff"
    require(len(idx)==44 and [len(x)for x in banks]==[96,77],"Solo message lengths")
    yield "GainOffsets",0xff84,idx
    yield "PhysicalSkillGains",0x3ded91,banks[0]
    yield "MagicSkillGains",0x3a5f93,banks[1]
    # Two original C5:2F00 lookups. Two zero words terminate each reader pass.
    data=bytearray(0xa0-0x51)
    offset=0xe00
    for group in (((0x2856,10),(0x286a,10),(0x28ec,10),(0x2c0c,10)),
                  ((0x62b6,7),(0x62dc,10),(0x62ea,4),(0x6843,10),(0x6852,8))):
        for native,n in group:
            data+=pack("<HBH",native,n,offset)
            offset+=2*n
        data+=bytes(2)
    yield "OpeningTechniqueRecords",0x52f51,data
    pair=bytes((33,1))
    notice=(bytes((60,1))+4*pair+b"$"+6*b"Q"+b"$"+6*b"Q"+bytes((37,96,47))+
            4*pair+b"QQ$8"+pair+b"$"+2*pair+5*b"Q"+b"7.")
    for i in range(2):
        yield f"StrategyNotice_{i}",0x69a500+128*i,notice
    yield "StrategyVerb",0x69a480,encode("develops")


def popups(source):
    for p,(size,n) in POPUPS.items():
        rows=source["sprites"][str(p)]
        require(len(rows)==n,"Popup sprite count")
        out=bytearray()
        for grid in rows:
            require(len(grid)==8 and all(len(line)==8 and set(line)<=set("01234567") for line in grid),"Popup pixels")
            planes=bytes(sum(((int(c)>>plane)&1)<<(7-x)for x,c in enumerate(line))for plane in range(3)for line in grid)
            for nonzero,group in groupby(planes,bool):
                run=bytes(group)
                out+=run if nonzero else bytes([0,len(run)])
        require(len(out)==size,"Popup compressed size")
        yield f"Popup_{p:06X}",p,out


def render(stock,font,source,labels):
    yield from keys(stock,source["names"])
    yield from layouts(source)
    yield from roster(stock)
    yield from notices(font,labels)
    yield from popups(source)
    yield "InventorySize",0x5f5a4,bytes([18,1,4,3,255])
    yield "InventoryCells",0x3df8a0,bytes([38,39,40,58,0])
    tiles=paint(font,"mask",80,15,source["inventory"])
    require(not any(tiles[:32]),"Heading left edge")
    layer=bytearray(320)
    layer[:256:2]=tiles[32:]
    yield "InventoryHeading",0x5a6100,layer
