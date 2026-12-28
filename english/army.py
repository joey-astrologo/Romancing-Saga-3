"""Army matchup labels and cursor-based tile transfers."""
from struct import pack, unpack_from
from tools.cartridge import require
from .combat import take, exclude
from .interface import compose


def opponents(stock):
    for i in range(30):
        ptr=unpack_from("<H",stock,0x2fc756+2*i)[0]
        start=0x2fc070+ptr
        p=start+1+2*stock[start]
        require(0x2fc070<=start<=p<0x2fc5c9,"Battle groups")
        yield stock[p]


def glyph(i):
    return (i//8)*256+(i%8)*16


def draw(data,mask,index,n):
    for u,y in mask:
        require(0<=u<14*n+2 and 1<=y<=14,"Captain label overflow")
        cell=min(n-1,u//14)
        dx=u-cell*14
        pos=glyph(index+cell)+8*(dx//8)+128*((y-1)//8)+(y-1)%8
        data[pos]|=128>>(dx%8)


def matchup(font,stock,inputs):
    army=inputs["army"]
    require(list(opponents(stock))==army["opponents"],"Opponent dispatch")
    gaps=inputs["windows"]["match"].copy()
    code=[(addr,army["reserved"][str(addr)]) for addr in (0x1820,0x2300,0x2960)]
    for addr,size in [*code,(0x3930,0x320),(0x5d00,2048),(0x2d00,256)]:
        exclude(gaps,addr,addr+size)
    def ink(text):
        return compose(font,text)[0]
    def word(n):
        return pack("<H",n)
    digits=bytearray(0x320)
    for i in range(10):
        for j,x in enumerate((8,4)):
            pos=10*j+i
            digits[32*j+2*i:32*j+2*i+2]=word(0x3990+glyph(pos))
            draw(memoryview(digits)[0x60:],{(u+x,y)for u,y in ink(str(i))},pos,1)
    yield "ArmyDigits",0x663930,digits
    table=bytearray(2048)
    seen={}
    for i,(text,n) in army["captains"]:
        pixels=ink(text)
        left=min(1,14*n+1-max(x for x,y in pixels))
        require(left>=0,"Captain width")
        key=text,n
        if key not in seen:
            mask=bytearray(256 if i==255 else 128+16*n)
            draw(mask,{(x+left,y)for x,y in pixels},0,n)
            pos=0x2d00 if i==255 else take(gaps,len(mask))
            if i==255:
                require(n==5,"Reserve cell six for totals")
                draw(mask,{(x+4,y) for x,y in ink("/")},5,1)
            seen[key]=pos
            yield f"Captain_{i}",0x660000+pos,mask
        if i!=255:
            for j in range(n):
                off=256+16*i+2*j
                table[off:off+2]=word(seen[key]+glyph(j))
    yield "CaptainIndex",0x665d00,table
    strip=bytearray(256)
    draw(strip,{(x-1,y)for x,y in ink(army["soldiers"])},0,3)
    for j in (0,10):
        draw(strip,{(x+j,y)for x,y in ink('0')},4,2)
    draw(strip,{(x+10,y)for x,y in ink('0')},6,2)
    yield "Soldiers",0x660600,strip
    slots=bytearray(512)
    for pos in (0x9d,0xb7):
        for i,delta in enumerate((2,3,5,13)):
            off=2*(pos+delta)
            slots[off:off+2]=word(0x600+glyph(i))
    for pos in [0xa6,0xa8,0xc0,0xc2]:
        slots[pos*2:pos*2+2]=word(0x640 if pos in (0xa6,0xc0) else 0x650)
    for pos in [0xac,0xad,0xae]:
        slots[pos*2:pos*2+2]=word(0x630)
    yield "SoldiersIndex",0x660400,slots


def descriptor(y,x,tile,n,ptr,short,ahead):
    require(n in (2,3,4) and (not short or n==2) and tile%16+n<=16,"Transfer width")
    dest=0x6800+tile*8
    if n==4:
        require(ahead is None,"Nested prefetch")
        values=(dest+2,ptr+4,ptr+68,8,48,12,dest+8,ptr+16,ptr+80)
    elif ahead:
        require(n==3,"Prefetch carrier")
        other,start=ahead
        values=(0x6800+8*other,start,start+64,6,48,14,dest,ptr,ptr+48)
    else:
        values=(dest,ptr,ptr+16*n,2*n,16*n,1 if short else 68-18*n)
    require(sum(values[3:6])*2==(74 if short else 136),"Transfer budget")
    return pack("<BBH",y,x,0x2100+tile)+pack(f"<{len(values)}H",*values)


def picture(grid,notice):
    """Notices store eight 16px cells per page in two separated halves.
    Wide calls use two planes per 8px tile with the next row after all columns.
    """
    width=len(grid[0])
    require(len(grid)==16 and all(len(row)==width for row in grid),"Ragged army tiles")
    if notice:
        require(width==128,"Notice sheet")
        data=bytearray(256)
    else:
        require(width in (16,24,32),"Army transfer tiles")
        data=bytearray(width*4)
    for y,row in enumerate(grid):
        for x,c in enumerate(row):
            if c=='.':
                continue
            if notice:
                require(c=='#',"Notice pixel")
                data[128*(y//8)+8*(x//8)+y%8]|=128>>(x%8)
            else:
                require(c in '+#',"Army pixel")
                p=(y//8)*2*width+16*(x//8)+2*(y%8)
                data[p+1]|=128>>(x%8)
                if c=='#':
                    data[p]|=128>>(x%8)
    return data


def image_bank(bank,ptr):
    return {0x65:0x7c,0x56:0x51,0x58:0x58 if ptr<0x5000 else 0x54}[bank]


def render(source):
    images={}
    transfers=set()
    for addr,grid in source["tiles"]:
        data=picture(grid,addr>>16==0x71)
        images[addr]=len(data)
        yield f"ArmyArt_{addr:06X}",addr,data,"army-tiles","english/army.py"
    for addr,y,x,tile,n,ptr,short,ahead in source["transfers"]:
        bank=image_bank(addr>>16,ptr)
        require(images.get(bank<<16|ptr)==n*32,"Unbound army art")
        if ahead:
            require(images.get(bank<<16|ahead[1])==128,"Unbound prefetch")
        transfers.add(addr)
        yield f"ArmyDMA_{addr:06X}",addr,descriptor(y,x,tile,n,ptr,short,ahead),"army-dma","english/army.py"
    pages=source["pages"]
    require(len(pages)==len({p for p,_ in pages})==24,"Army pages")
    yield "ArmyPageIndex",0x651200,pack("<24H",*(p for p,_ in pages)),"army-index","english/army.py"
    for i,(pos,commands) in enumerate(pages):
        row=[0]*256
        for j,kind,target in commands:
            require(0<=j<256 and row[j]==0,"Repeated army cursor")
            if kind in ("wide","call","report"):
                require(target in transfers,"Missing transfer")
                if kind=="report":
                    require(target>>16==0x58 and target%2,"Odd descriptor")
                    word=(target&65535)//2
                else:
                    require(target>>16==(0x56 if kind=="call" else 0x65) and not target%2,"Even descriptor")
                    word=65535-((target&65535)+(0x8200 if kind=="call" else 0))//2
            elif kind=="mask":
                page,offset=target
                require(images.get(page)==256 and 0<=offset<128,"Notice pointer")
                word=(page&65535)+offset
            elif kind=="phase":
                require(0<=target<32,"Phase ID")
                word=0x3700+target
            else:
                require(kind=="live" and 0<target<0x130,"Live army field")
                word=target
            row[j]=word
        yield f"ArmyCursors_{i}",0x650000+pos,pack("<256H",*row),"army-index","english/army.py"


def captains(font,source):
    """8-phase prototype and the final fixed-time 21-phase lookup.

    The final atlas has four 46-phase continuations in place of the
    earlier 179-position trailing verb.
    """
    legacy=bytearray(11648)
    sizes=bytearray(256)
    old=bytearray(512)
    table=bytearray(512)
    advance=bytearray(512)
    masks=bytearray(28)
    letters=source["letters"]
    require(len(dict(letters))==len(letters)==52,"Captain alphabet")

    def frames(points,first):
        pos=0x3400+len(masks)-28*first
        for shift in range(first,14):
            for y in range(1,15):
                masks.extend(pack("<H",sum(0x8000>>(x+shift-1)
                       for x,row in points if row==y and 0<=x+shift-1<14)))
        return pos

    for i,(c,code) in enumerate(letters):
        w=font.width[c]
        off=(code-0x50)*2
        (sizes if off<256 else old)[off%256]=w
        pos=224*i
        old[2*code:2*code+2]=pack('<H',0xce00+pos)
        for x,y in font.ink[c]:
            require(1<=x<=8 and 1<=y<=14,"Captain glyph")
            for shift in range(8):
                cell=pos+28*shift+2*(y-1)
                legacy[cell+1-(x-1+shift)//8]|=128>>((x-1+shift)%8)
        table[2*code:2*code+2]=pack("<H",frames(font.ink[c],-7))
        advance[2*code:2*code+2]=pack("<H",28*w)
    require(0x3400+len(masks)==0xab8c,"Suffix origin")
    for text in source["suffixes"]:
        frames(compose(font,text)[0] if text else set(),-32)
    require(0x3400+len(masks)<=0xc000,"Army phase overflow")
    yield "EarlyCaptainGlyphs",0x69ce00,legacy
    yield "EarlyCaptainWidths",0x69bb00,sizes
    yield "EarlyCaptainIndex",0x69bc00,old
    yield "CaptainAdvance",0x6b2800,advance
    yield "CaptainShifts",0x6b2c00,table
    yield "CaptainStarts",0x6b3000,pack("<16h",*((2-14*i)*28 for i in range(16)))
    yield "CaptainGlyphs",0x6b3400,masks


def orders(font,stock,source):
    initial=source["initial"]
    names=dict(source["labelsBySlot"])
    require(len(names)==45 and len(initial)==6,"Army orders")
    directory=bytearray(2048)
    for slots,base,size in ((initial,0xb700,1280),([i for i in names if i not in initial],0xe000,7680)):
        art=bytearray(size)
        for i,slot in enumerate(slots):
            pos=0x3d52c0+12*slot
            for j in range(6):
                pos+=1+(stock[pos]<0x24)
                offset=2*(pos-0x3d5200)
                require(0<=offset<len(directory) and not any(directory[offset:offset+2]),"Order overlap")
                directory[offset:offset+2]=pack("<H",base+glyph(6*i+j))
            label=names[slot]
            ink,width=compose(font,label.replace('+','±'))
            if '+' in label:
                pen=0
                for c in label:
                    if c=='+':
                        shape=font.ink['±']
                        top=min(y for x,y in shape)
                        ink.difference_update((x+pen,y) for x,y in shape if y>=top+5)
                    pen+=font.width['±' if c=='+' else c]
            left=(96-width)//2-1
            for x,y in ink:
                x+=left
                require(1<=x<=94 and 1<=y<=14,"Order width")
                y-=1
                p=glyph(i*6+x//16)+8*(x//8%2)+128*(y//8)+y%8
                art[p]|=128>>(x%8)
        if base==0xb700:
            yield "EarlyCommandIndex",0x68b000,directory[:1536]
        yield f"CommandArt_{base:04X}",0x680000+base,art
    yield "CommandIndex",0x68d100,directory
