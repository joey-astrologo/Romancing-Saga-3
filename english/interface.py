"""Page help and numeric atlases. Based on help_atlas and the three digits trials."""
from struct import pack, pack_into, unpack_from

from tools.cartridge import require
from .layout import pointer


def compose(font,text):
    pen=0
    ink=set()
    for c in text:
        if c in "[]":
            edge=(0,1) if c=="[" else (2,3)
            ink.update((pen+x+1,y) for x in range(4) for y in range(1,15)
                       if x in edge or y in (1,14))
            pen+=5
        else:
            require(c in font.ink,f"Unmapped glyph {c!r}")
            ink.update((pen+x,y) for x,y in font.ink[c])
            pen+=font.width[c]
    require(ink,"Blank label")
    return ink,max(x for x,y in ink)+2


def quadrant(x,y):
    return (x//16)*32+(y//8)*16+(x//8%2)*8+y%8


def help_line(font,line):
    data=bytearray(13*32)
    for x,y in compose(font,line)[0]:
        x-=1
        require(0<=x<208 and 1<=y<=14,"Help overflow")
        data[quadrant(x,y)] |= 128>>(x%8)
    return data


def help_pages(font,stock,records):
    require(len({r["k"] for r in records})==len(records)==145,"Incomplete help")
    directory=bytearray(2048)
    pages={}
    for record in records:
        k,lines=record["k"],record["lines"]
        slot=stock[0x3e94c3+k]
        start=0x6200+unpack_from("<H",stock,0x3d6000+2*slot)[0]
        require(slot!=255 and record["native"]==f"FD:{start:04X}" and 2<=len(lines)<=4,
                f"Wrong help slot {k}")
        ptrs=[]
        for i in range(0,len(lines),2):
            data=help_line(font,lines[i])
            data+=help_line(font,lines[i+1]) if i+1<len(lines) else bytes(416)
            for bank in range(0x46,0x50):
                pos=bank*65536+(0x2000 if bank<0x48 else 0)
                section=pages.setdefault(pos,bytearray())
                if pos%65536+len(section)+len(data)<=0x8000:
                    break
            else:
                raise ValueError("Help banks full")
            ptrs.append(pointer(pos+len(section)))
            section+=data
        mode={"Skill help":3,"Spell help":4}[record["group"]]
        directory[8*k:8*k+8]=bytes((mode,len(ptrs)-1))+ptrs[0]+ptrs[-1]
    yield "HelpRows",0x4567c0,b'\x60'*13+b'\x50'+b'\x60'*13
    yield "HelpIndex",0x456800,directory
    for pos,section in pages.items():
        yield f"Help_{pos>>16:02X}",pos,section


def digits(stock):
    out=[]
    for i in range(10):
        p=0x2dba40+64*i
        tile=stock[p:p+64]
        pts={(x,y) for x in range(16) for y in range(16)
             if tile[2*quadrant(x,y)]&(128>>(x%8))}
        require(not any(tile[1::2]) and {y for x,y in pts}==set(range(3,13)),"Digit source")
        lo,hi=min(x for x,y in pts),max(x for x,y in pts)
        require(hi-lo<8,"Digit width")
        out.append({(x-lo+(7-hi+lo)//2,y) for x,y in pts})
    return out


def number(font,n,cells):
    require(0<=n<10**(2*cells-2),"Numeric width")
    out=bytearray(cells*64)
    for i,char in enumerate(reversed(str(n))):
        for x,y in font[int(char)]:
            x+=16*cells-13-10*i
            require(0<=x<16*cells,"Digit overflow")
            out[2*quadrant(x,y)] |= 128>>(x%8)
    return out


def prices(stock,font):
    data=bytearray(0x800)
    offsets={}
    for side in range(2):
        for i,value in enumerate(unpack_from("<256H",stock,0x3e9958)):
            cost=value>>side
            if cost>9999:
                continue  # Native fallback
            if cost not in offsets:
                offsets[cost]=0x6800+len(data)
                data+=number(font,cost,3)
            pack_into("<H",data,512*side+2*i,offsets[cost])
    slot=0
    for tile,count in ((0x42,5),(0x7e,5),(0x26e,4),(0x368,4)):
        for i in range(count):
            dma=(0x2000+tile+12*i,0x372c+i*192,0x2000+tile*8,(i+1)*192)
            for j,value in enumerate(dma):
                pack_into("<H",data,0x400+64*j+2*slot,value)
            slot+=1
    return data


def party(stock,n):
    require(0<=n<=999,"HP/LP range")
    data=bytearray(64)
    for j,c in enumerate(str(n)):
        start=0x2db8e0+32*int(c)
        for y in range(8):
            for i in range(16):
                if stock[start+y*2+(i//8)*16] & (128>>(i%8)):
                    x=i-4+j*10
                    require(0<=x<32,"Party digit")
                    data[(x//8)*16+2*y]|=128>>(x%8)
    return data


def numbers(stock):
    font=digits(stock)
    data=bytearray(6*0x600)
    for i in range(6):
        for n,points in enumerate(font):
            base=0x600*i+32*(2+4*n)
            for x,y in points:
                x+=(10*i+1)%8
                data[base+32*(x//8)+2*y] |= 128>>(x%8)
    yield "ShopPhases",0x5c4000,data
    yield "ShopPrices",0x5c6800,prices(stock,font)
    yield "Stacks",0x5e1000,b"".join(number(font,i,2) for i in range(100))
    atlas=b"".join(party(stock,i) for i in range(1000))
    yield "PartyShort",0x5e8000,atlas[:8192]
    yield "PartyFull",0x5f0000,atlas


def starting_ranges(image):
    """Follow C5:E8B3, C5:95F6 and C5:9619..96DD for all 360 starts."""
    def signed(b):
        return -(b&127) if b&128 else b
    hp=set()
    tech=set()
    stars=image[0x3e9649:0x3e9671]
    weapons=image[0x3e9679:0x3e96c1]
    for hero in range(8):
        p=0x3e0600+hero*48
        gender=image[p+2]&192
        require(gender in (64,128),'Unexpected protagonist flag')
        gear=set(image[p+31:p+39])|set(image[0x3e9707:0x3e9719:2])
        for q in range(0x3e9fa2,0x3e9fb2,2):
            item,mask=image[q:q+2]
            require(item==255 or item not in gear or mask&gender,'Colored equipment modifier')
        life=image[p+5]
        require(life==10,'Unknown initial LP')
        for star in range(5):
            for weapon in range(9):
                hp.add((unpack_from('<H',image,p+3)[0]&0x7fff)+
                       signed(stars[star*8+7])+signed(weapons[weapon*8+7]))
                selected=image[0x3e9706+weapon*2]&15
                levels=[(v&31)+int(j==selected) for j,v in enumerate(image[p+13:p+18])]
                tech.add(max(levels)*2+sum(levels))
    # MP starts at zero. At most one school can receive the starting point.
    masks=set()
    for p in range(0x3e96ee,0x3e9706,4):
        choice,group,gender,school=image[p:p+4]
        require(choice==8 and school<6 and gender in (64,128,192),'Unknown starting magic')
        for bit in (64,128):
            if bit&gender:
                require((group,bit) not in masks,'More than one starting magic school')
                masks.add((group,bit))
    require(min(hp)==40 and max(hp)==195 and all(v%5==0 for v in hp) and max(tech)==31,
          'Changed starting ranges')
    return hp,tech


def _lookup(values,start,render,count):
    table=bytearray(count*2)
    tiles=bytearray()
    for n in sorted(values):
        pack_into('<H',table,2*n,start+len(tiles))
        tiles+=render(n)
    return bytes(table),bytes(tiles)


def pair_table():
    data=bytearray()
    for n in range(100):
        a,b=divmod(n,10)
        left=0x2298+a*4 if a else 0x2000
        right=0x22c0+b*4
        data+=pack('<4H',left,left+2 if a else left,right,right+2)
    # Blank magic row for zero MP, level 1 for five MP.
    data+=pack('<4H',*([0x2000]*4))
    return bytes(data)


def profiles(stock):
    font=digits(stock)
    def hp(n,shift=0):
        data=bytearray(128)
        for i,c in enumerate(f"{n:3d}"):
            if c!=" ":
                for x,y in font[int(c)]:
                    x+=10*i+shift
                    require(0<=x<32,"Profile digit width")
                    data[2*quadrant(x,y)]|=128>>(x%8)
        return data
    values,pool=starting_ranges(stock)
    require(values.issubset(range(40,200,5)),"Starting health")
    health,tiles=_lookup(range(40,200,5),0xd000,hp,256)
    tech,secondary=_lookup(pool,0xe000,lambda n:hp(n)+hp(n,-8 if n>=10 else -18),32)
    require(len(tiles)==4096 and len(secondary)==4608,"Profile data")
    yield "ProfileMeter",0x5cd000,tiles+secondary+health+tech+pack("<6H",0x3940,0,0,0,0,0x39c0)
    yield "ProfilePairs",0x5c3b00,pair_table()
