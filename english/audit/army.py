"""Lift army graphics and cursor assignments from individual source compiler writes."""
from struct import unpack, unpack_from
from tools.cartridge import require
from english.army import descriptor, image_bank, render
from .history import OUT, read, emit
from .index import products


def grid(data,notice):
    if notice:
        return [''.join('#' if data[128*(y//8)+8*(x//8)+y%8]&(128>>(x%8)) else '.'
                        for x in range(128)) for y in range(16)]
    width=len(data)//4
    rows=[]
    for y in range(16):
        row=''
        for x in range(width):
            p=(y//8)*2*width+16*(x//8)+2*(y%8)
            mask=128>>(x%8)
            row+='#' if data[p]&mask else '+' if data[p+1]&mask else '.'
        rows.append(row)
    return rows


def decode(addr,data):
    y,x,t,dest,ptr,other,count,span,delay,*rest=unpack('<BB'+'H'*(len(data)//2-1),data)
    tile=t-0x2100
    n=count//2
    ahead=None
    if n==4:
        ptr-=4
    elif rest:
        ahead=[(dest-0x6800)//8,ptr]
        ptr=rest[1]
    args=[y,x,tile,n,ptr,delay==1,ahead]
    require(descriptor(*args)==data,"Army transfer")
    return [addr,*args]


def collect():
    raw,writes,_=products()
    parts={}
    tiles={}
    transfers={}
    banks=bytearray(0x10000)
    for a,b,name,k,offset,source in read(OUT/"resources.json")["other"]:
        if not name.startswith("army_"):
            continue
        data=raw[k][offset:offset+b-a]
        parts[a]=data
        bank=a>>16
        if bank==0x65:
            banks[a%65536:a%65536+len(data)]=data
        if bank in (0x56,0x58,0x65) and len(data) in (16,22) and 0x2100<=unpack_from("<H",data,2)[0]<0x2400:
            transfers[a]=decode(a,data)
        if bank==0x71 and len(data)==256:
            tiles[a]=grid(data,True)
    sheets=sorted(tiles)
    for a,_,_,_,n,ptr,_,ahead in transfers.values():
        bank=image_bank(a>>16,ptr)
        p=bank<<16|ptr
        require(len(parts[p])==32*n,"Army tiles")
        if p not in tiles:
            tiles[p]=grid(parts[p],False)
    pages=[]
    for page in unpack_from("<24H",banks,0x1200):
        commands=[]
        for j,word in enumerate(unpack_from("<256H",banks,page)):
            if not word:
                continue
            if word>=0xb000:
                index=2*(65535-word)
                kind,target=("wide",0x650000+index) if index<0x8200 else ("call",0x560000+index-0x8200)
            elif 0x1b00<=word<0x3700:
                kind,target="report",0x580001+word*2
            elif 0x3700<=word<0x3720:
                kind,target="phase",word-0x3700
            elif word<0x130:
                kind,target="live",word
            else:
                p=next(p for p in sheets if 0<=0x710000+word-p<128)
                kind,target="mask",[p,0x710000+word-p]
            commands.append([j,kind,target])
        pages.append([page,commands])
    source=dict(pages=pages,transfers=sorted(transfers.values()),tiles=sorted(tiles.items()))
    for name,pos,data,*_ in render(source):
        if pos>>16==0x65:
            require(data==banks[pos%65536:pos%65536+len(data)],name)
        else:
            require(data==parts[pos],name)
    print(len(tiles),"tile groups",len(transfers),"descriptors",sum(len(v)for p,v in pages),"commands")
    emit(OUT/"collected/army.json",source)


if __name__=="__main__":
    collect()
