"""Editable tile strips and the Pidona 14px name cursor."""
from struct import pack
from tools.cartridge import require
from .lettering import paint


def tiles(rows,order):
    height=len(rows)
    width=len(rows[0])
    require(order in ("row","column") and height in (8,16) and 0<width<=512 and width%8==0,
            "Graphic dimensions")
    data=bytearray(height*width//4)
    for y,row in enumerate(rows):
        require(len(row)==width and set(row)<=set(".+#@"),"Invalid 2bpp color")
        for x,c in enumerate(row):
            tile=(y//8)*(width//8)+x//8 if order=="row" else (x//8)*(height//8)+y//8
            value=".+#@".index(c)
            p=tile*16+2*(y%8)
            for b in range(2):
                if value&(1<<b):
                    data[p+b]|=128>>(x%8)
    return bytes(data)


def tickets(catalog,places):
    pc,data,marks=catalog.compile([],["4F6"])[0]["4F6"]
    require(pc>>16==0x53,"Ticket event moved")
    table=bytearray()
    masks=bytearray()
    for i in (3,9,24,25,1,20,26,32):
        pos=0x3d1dc0+10*i
        raw=catalog.engine.stock[pos:pos+10]
        name=raw.rstrip(b"P")
        resume=(pc&65535)+data.index(bytes((59,i)))+2
        table+=pack("<HHH6s2sH",resume,(pc&65535)+len(data),0xd56d+len(name),raw[:6],
                    name[-2:],0xd200+len(masks))
        masks+=paint(catalog.font,"ticket",16*len(name),0,places[i])
    require(len(masks)==2560,"Ferry geometry")
    yield "TicketNames",0x5dd100,table
    yield "TicketArt",0x5dd200,masks


def render(catalog,places,sheets):
    for name,pos,data in tickets(catalog,places):
        yield name,pos,data,"tickets","english/art.py"
    for addr,group,kind,order,grid in sheets:
        yield f"Tiles_{group}_{addr:06X}",addr,tiles(grid,order),kind,"english/art.py"
