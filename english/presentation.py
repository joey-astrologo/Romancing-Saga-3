"""Destination, star and closing card generators adapted from world_map and staff_roll."""
from struct import pack

from tools.cartridge import require
from .combat import take
from .interface import compose, quadrant


def tiles(font,name):
    ink,width=compose(font,name)
    blocks=(width+15)//16
    require(1<=blocks<=7 and all(0<y<15 for x,y in ink),'Map label bounds '+name)
    outline={(x+i,y+j) for x,y in ink for i in (-1,0,1) for j in (-1,0,1)}
    out=bytearray(blocks*64)
    for x,y in outline:
        j=x//16*64+y//8*32+x%16//8*16+y%8*2
        out[j+1]|=128>>(x%8)
        if (x,y) in ink:
            out[j]|=128>>(x%8)
    return bytes(out)


def destinations(font,stock,menu,free):
    names=menu["places"]
    ids={row[3] for row in menu["routes"]}
    require(len(ids)==52 and max(ids)==89,"Map names")
    parts={}
    table=bytearray(4*len(names))
    waits=bytearray(2*len(names))
    for i in sorted(ids):
        data=tiles(font,names[i])
        n=len(data)//64
        addr=take(free,len(data))
        parts[0x790000+addr]=data
        table[4*i:4*i+4]=pack('<HBB',addr,n,30-2*n)
        source=stock[0x3d1dc0+10*i:0x3d1dca+10*i].rstrip(b'P')
        count=j=0
        while j<len(source):
            j+=1+(source[j]<0x24)
            count+=1
        require(j==len(source) and 2<=count<=8,'Map source length')
        # Match the map loop's busy period across the original source lengths.
        # The 16-bit DEY loop compensates for native rendering time per
        # character less the cost of each new 16-pixel tile transfer.
        waits[2*i:2*i+2]=pack('<H',2600*count-230*n)
    parts[0x790300]=waits
    parts[0x790400]=table
    return parts


def cards(font,lines):
    for page in range(1,19):
        group=[row for row in lines if row[0]==page]
        pairs=[labels for *_,labels in group if len(labels)==2]
        if pairs:
            a,b=[max(font.size(text) for text in col)for col in zip(*pairs)]
            start=(256-a-b-12)//2
        total=0
        for _,k,slot,y,ids,labels in group:
            if len(labels)==2:
                runs=[(start,labels[0]),(start+a+12,labels[1])]
            else:
                runs=[((256-font.size(labels[0]))//2,labels[0])]
            ink={(x+dx,v) for dx,s in runs for x,v in compose(font,s)[0]}
            left=min(x for x,v in ink)//8
            n=(max(x for x,v in ink)-8*left)//16+1
            if left+2*n>32:
                left=32-2*n
            require(0<=left and all(8<=x<248 and 0<=v<=15 for x,v in ink),'Staff width')
            data=bytearray(32*n)
            for x,v in ink:
                x-=8*left
                data[32*(x//16)+16*(v//8)+8*(x//8%2)+v%8]|=128>>(x%8)
            total+=n
            require(total<=63,'Staff VRAM')
            yield page,k,slot,y,ids,runs,ink,left,bytes(data)


def compile_labels(font,stock,inputs):
    menu=inputs["menu"]
    for p,v in destinations(font,stock,menu,inputs["windows"]["map"].copy()).items():
        yield f"Map_{p:06X}",p,v
    stars=bytearray([255])  # Preserve the last destination sentinel
    for pair in menu["stars"]:
        for text,n in zip(pair,(4,3)):
            data=bytearray(32*n)
            for x,y in compose(font,text)[0]:
                require(1<=x<=n*16,"Star overflow")
                data[quadrant(x-1,y)]|=128>>((x-1)%8)
            stars+=data
    require(len(stars)==1121,"Star masks")
    yield "CreationStars",0x3999e8,stars
    free=inputs["windows"]["staff"].copy()
    directory=bytearray()
    for page,k,slot,y,ids,runs,ink,left,data in cards(font,menu["staff"]):
        require(k==len(directory)//4 and slot==k+6*(k>=53),"Staff slot")
        addr=take(free,len(data))
        yield f"Staff_{page}_{slot}",0x790000+addr,data
        directory+=pack("<HBB",addr,left,len(data)//32)
    require(len(directory)==252,"Staff rows")
    yield "StaffDirectory",0x790780,directory
