"""Pre-rendered Bold labels. Dimensions and inset are part of the DMA contract."""
from tools.cartridge import require
from .interface import compose, quadrant
from .combat import strips

FRAME=bytes((252,133,252,134))*4


def paint(font,kind,width,inset,text):
    require(width and width%8==0 and width<=(368 if kind=="mask" else 256),"Invalid lettering extent")
    ink={(x+inset,y) for x,y in compose(font,text)[0]}
    require(all(0<=x<width and 0<=y<16 for x,y in ink),"Clipped lettering")
    if kind in ("mask","glyph","stamp","columns"):
        require(width%16==0,"Mask cell alignment")
        scale=2 if kind=="stamp" else 1
        data=bytearray(width*2*scale)
        for x,y in ink:
            if kind=="columns":
                p=x//8*16+y
            elif kind=="glyph":
                p=y//8*width+x//8*8+y%8
            else:
                p=quadrant(x,y)
            data[scale*p]|=128>>(x%8)
        return bytes(data)
    if kind in ("name","ticket"):
        if kind=="ticket":
            ink={(x+2*(x//14),y) for x,y in ink}
        outline=ink|{(x+i,y+j)for x,y in ink for i,j in ((0,-1),(0,1),(-1,0),(1,0))}
        data=bytearray(width*4)
        for x,y in outline:
            require(0<=x<width and 0<=y<16,"Name edge")
            p=x//8*32+2*y
            data[p]|=128>>(x%8)
            if (x,y) in ink:
                data[p+1]|=128>>(x%8)
        return bytes(data)
    require(kind in ("shout","action","command"),"Unknown strip")
    edge=FRAME if kind=="command" else b""
    a,b=strips(ink,width,kind=="shout")
    return edge+a+edge+b


def render(font,source):
    for pos,producer,runs in source:
        data=b"".join(paint(font,*run) for run in runs)
        yield f"Type_{producer}_{pos:06X}",pos,data,"lettering","english/lettering.py"


def fragments(font,rows):
    """Prepared names also include selected cells of longer joined strings."""
    for pos,producer,text,first,count in rows:
        width=((font.size(text)+15)//16)*16
        data=paint(font,"name",width,0,text)
        require(0<=first<first+count<=width//16,"Name continuation")
        yield (f"Join_{producer}_{pos:06X}",pos,data[64*first:64*(first+count)],
               "name-cells","english/lettering.py")


def boundaries(rows,events):
    for name,p,n,value,origin in rows:
        if name.startswith("End_"):
            require(events.get(name[4:])==p and n==1 and value==0,"Displaced event terminator")
            kind="terminator"
        else:
            require(n>0 and value in (0,255),"Invalid reserve")
            kind="padding"
        yield name,p,bytes([value])*n,kind,origin
