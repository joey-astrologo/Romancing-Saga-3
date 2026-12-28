"""Shared strip and glyph storage for items, places, objectives and formations."""
from struct import pack, pack_into

from tools.cartridge import require
from .combat import strips, take
from .interface import compose, quadrant


SPARE_ITEMS=0x430000


def inventory(font,items):
    require(len(dict(items))==len(items)==255,"Item slots")
    items=dict(items)
    lines=sorted(set(items.values()))
    ids={text:i for i,text in enumerate(lines,1)}
    yield "ItemIds",0x5fb00,bytes(ids[items[i]] if i in items else 0 for i in range(256))
    blocks=[]
    for name in lines:
        row=bytearray(256)
        for x,y in compose(font,name)[0]:
            x-=1
            require(0<=x<128 and 0<=y<16,"Item width")
            row[x//8*16+y] |= 128>>(x%8)
        blocks.extend(bytes(row[i:i+16]) for i in range(0,256,16))
    unique=sorted(set(blocks))
    atlas=b"".join(unique)
    # C5:FF70 is live Save code. C4:CF60 and C5:FC00 together are
    # exactly full on the baseline. Move the whole dictionary on growth.
    expanded=len(atlas)>0x30a0+0x370
    base=SPARE_ITEMS if expanded else 0x40000
    start=SPARE_ITEMS if expanded else 0x4cf60
    capacity=0x6000 if expanded else 0x50000-start
    require(len(atlas)<=capacity+(0 if expanded else 0x370),"Item atlas overflow")
    offsets={}
    for i,block in enumerate(unique):
        pos=start+16*i if 16*i<capacity else 0x5fc00+16*i-capacity
        offsets[block]=(pos-base)//2
    index=b''.join(pack("<H",offsets[t])for t in blocks)
    require(len(index)<=8192,"Item index")
    yield "ItemColumns",0x2ee000,index
    yield "ItemGlyphs",start,atlas[:capacity]
    if len(atlas)>capacity:
        yield "ItemExtension",0x5fc00,atlas[capacity:]


def cells(font,text,count,center=False):
    advance=font.size(text)
    shift=(16*count-advance)//2 if center else 0
    data=bytearray(count*32)
    for x,y in compose(font,text)[0]:
        x+=shift
        require(0<=x<count*16 and 0<=y<16,"Menu cell clipped")
        data[quadrant(x,y)]|=128>>(x%8)
    return data


def places(font,names):
    require(len(names)==94,"Place count")
    table=bytearray(188)
    tiles=bytearray(8)
    seen={}
    for i,name in enumerate(names):
        if i==57:  # Palace uses the field tiles
            continue
        pack_into("<H",table,2*i,0x6100+len(table))
        row=bytes(cells(font,name,10)).rstrip(b'\0')
        for j in range(0,len(row),8):
            block=row[j:j+8].ljust(8,b'\0')
            if block not in seen:
                seen[block]=len(tiles)
                tiles.extend(block)
            table+=pack("<H",seen[block])
        table+=bytes(2)
    require(len(tiles)<=0x1600 and len(table)<=0x1100,"Place atlas overflow")
    yield "PlaceIndex",0x226100,table
    yield "PlaceGlyphs",0xcea00,tiles


def journal(font,menu,gaps):
    def masks(text,n,center=False):
        out=bytearray(64*n)
        out[::2]=cells(font,text,n,center)
        return out
    yield "ObjectiveTitle",0x760cb0,masks(menu["title"],10,True)+masks(menu["more"],2,True)
    table=bytearray(936)
    tiles={}
    require(len(menu["journal"])==36,"Journal slots")
    for i,(jp,text) in enumerate(menu["journal"]):
        n=max(len(jp),(font.size(text)+15)//16)
        require(n<=26 and font.size(text)<=368,"Objective width")
        tiles[i]=masks(text,n)
    for i,data in sorted(tiles.items(),key=lambda item:-len(item[1])):
        pos=take(gaps,len(data))
        pack_into("<HH",table,i*26,pos,len(data)-1)
        yield f"Objective_{i}",0x760000+pos,data
    yield "ObjectiveIndex",0x760900,table


def forms(font,records,gaps):
    table=bytearray(384)
    offsets={}
    require(len({r[0] for r in records})==len(records)==21,"Formation help")
    for n,name,lines,count,width,delay in sorted(records,key=lambda r:-r[4]):
        require(0<=n<32 and 1<=len(lines)<=2,"Formation index")
        pack_into("<H",table,32+n*2,delay)
        table[n]=count
        for j,line in enumerate(lines):
            key=(line,width)
            if key not in offsets:
                pos=take(gaps,width*4)
                data=b''.join(strips(compose(font,line)[0],width))
                yield f"FormationHelp_{n}_{j}",0x700000+pos,data
                offsets[key]=pos
            pack_into("<H",table,128+j*128+4*n,offsets[key])
        pack_into("<H",table,130+4*n,2*width-1)
    yield "FormationHelpIndex",0x704300,table


def compile_labels(font,inputs):
    menu=inputs["menu"]
    windows=inputs["windows"]
    yield from inventory(font,menu["items"])
    yield from equipment(font,menu)
    yield "NameAliases",0x5d9200,b''.join(raster(font,s,4)+bytes(256) for s in menu["aliases"])
    yield from formation(font,menu)
    yield from bracket(font,menu,inputs["windows"]["bracket"].copy())
    yield from camp(font,menu["camp"])
    yield from places(font,menu["places"])
    yield from journal(font,menu,windows["journal"][str(0x76)].copy())
    yield from forms(font,menu["forms"],windows["forms"][str(0x70)].copy())


def raster(font,text,count,shift=0):
    result=bytearray(count*64)
    for x,y in compose(font,text)[0]:
        x+=shift-1
        require(0<=x<count*16 and 0<=y<16,"Panel clipped")
        result[2*quadrant(x,y)]|=128>>(x%8)
    return result


def equipment(font,menu):
    panel=bytearray(0x500)
    entries={}
    for i,row in menu["help"]:
        for (ptr,_),line in zip(row["native"],row["lines"]):
            if ptr in entries:
                require(entries[ptr]==line,"Item description alias")
                continue
            idx=ptr-0x7000 if ptr>=0x7000 else ptr-0x6236+0x280
            require(0<=idx<0x300 and panel[0x100+idx]==0,"Description slot")
            entries[ptr]=line
            key=4*len(entries)
            panel[0x100+idx]=key
            count=(compose(font,line)[1]+13)//16
            require(1<=count<=13,"Item description width")
            pack_into("<HH",panel,0x400+key,count,len(panel))
            panel+=raster(font,line,count)
    require(len(entries)==20 and len(panel)<=0x29c0,"Item help size")
    panel.extend(bytes(0x4000-len(panel)))
    atlas={}
    for _,skills in menu["weapons"]:
        for row in skills:
            k=row["skill"]
            ptr=0x27c0+10*k
            idx=ptr&255
            mask=bytes(raster(font,row["text"],10,int(k==30)))
            if mask not in atlas:
                start=0x29c0+len(atlas)*640
                atlas[mask]=start
                panel[start:start+640]=mask
            pack_into("<H",panel,0x3dc0+idx,ptr)
            pack_into("<H",panel,0x3ec0+idx,atlas[mask])
    require(len(atlas)==8,"Early skill masks")
    yield "ItemDescriptions",0x5a00d3,panel[0xd3:0x3fc0]
    long=bytearray(0x400)
    for slot,ptr,addr,lines in menu["panels"]:
        offset=addr-0x4000
        script=b'P'.join([b'Q']*len(lines))
        long[offset:offset+len(script)]=script
        total=0
        for i,line in enumerate(lines):
            count=(compose(font,line)[1]+13)//16
            total+=count
            require(count<=13 and total<=28,"Long description")
            pack_into("<HH",long,0x300+2*(addr%256+2*i),count,len(long)+0x4000)
            long+=raster(font,line,count)
    yield "ExtendedItemDescriptions",0x5a4192,long[0x192:]
    extra=bytearray(0x300)
    for k,row in menu["skills"]:
        ptr=row["ptr"]
        require(ptr==0x27c0+k*10,"Wrong skill")
        if row["existing"]:
            continue
        idx=ptr&255
        require(not any(extra[0x100+idx:0x102+idx]),"Ambiguous skill")
        pack_into("<H",extra,0x100+idx,ptr)
        pack_into("<H",extra,0x200+idx,len(extra))
        extra+=raster(font,row["en"],10)
    require(len(extra)==0x4b80,"Weapon skills")
    yield "WeaponSkills",0x5b0034,extra[0x34:]
    require([i for i,_ in menu["cast"]]==list(range(8,33)),"Character names")
    yield "CastNames",0x4b8200,b''.join(raster(font,name,6)+bytes(128) for _,name in menu["cast"])


def camp(font,source):
    data=bytearray(0x5000)
    for group in source["marks"]:
        for i,at in enumerate(group,1):
            data[0x400+at+1]=i
    for start,text in zip((0x1000,0x3000),source["lines"]):
        for i in range(16):
            base=start+i*512
            for x,y in compose(font,text)[0]:
                for dx,dy in ((0,0),(-1,0),(1,0),(0,-1),(0,1)):
                    u,v=x+4+i+dx,y+dy
                    require(0<=u<128 and 0<=v<16,"Suffix width")
                    at=base+(u//8)*32+2*v
                    data[at]|=128>>(u%8)
                    if dx==dy==0:
                        data[at+1]|=128>>(u%8)
    yield "CampSuffix",0x5502c9,data[0x2c9:]


WIDTHS={7:(104,176),8:(120,192),9:(136,200)}
EXTEND={3:(80,144),4:(48,120),5:(88,160),6:(32,104),8:(48,120)}


def formation(font,menu):
    def packet(label,width):
        return b''.join(strips(compose(font,label)[0],width))
    index=bytearray(320)
    clocks=bytearray(320)
    art=bytearray()
    for slot,(count,label,heading,cells,skip) in menu["formation"]:
        left,wide=WIDTHS[cells]
        pointer=0x7800+len(art)
        art.extend(packet(label,left))
        next_ptr=0x7800+len(art)
        art.extend(packet(heading,wide))
        pack_into('<HHHHBB',index,slot*10,pointer,next_ptr,2*left-1,2*wide-1,count,skip)
        # Account for the omitted glyph and each additional 16-pixel strip.
        extra=int(skip==2)*3
        delay=1466-93*(cells-7)+extra+int(cells==9)
        heading=1055-93*(cells-7)+extra+49*(cells==9)
        short,wide=EXTEND.get(slot,(0,0))
        # Each extra tile needs another 8 stores. The setup and cap
        # together use the time of approximately 58 loop iterations.
        def adjustment(width,goal):
            return 58+round((goal-width)*1.9) if width else 0
        pack_into('<HHHHH',clocks,slot*10,delay,heading-adjustment(wide,176),
                         short*2,wide*2,delay+2-adjustment(short,104))
    require(len(art)<=0x6800,'Too many formation tiles')
    # Tournament uses the short path without the party size heading.
    require(len(art)<=0xcd40-0x7800,"Formation art boundary")
    delay=1466+93
    pack_into("<HHHHBB",index,15*10,0xcd40,0,175,0,255,1)
    pack_into("<HHHHH",clocks,15*10,delay,0,0,0,delay+2)
    yield "TournamentArt",0x5acd40,packet(menu["tournament"],88)
    yield "FormationIndex",0x5a7400,index
    yield "FormationTiming",0x5a7600,clocks
    yield "FormationArt",0x5a7800,art


def bracket(font,menu,free):
    directory=bytearray()
    require(len(menu["bracket"])==16,"Tournament teams")
    for i,(_,text) in enumerate(menu["bracket"]):
        if i==15:  # Leave the middle clear for the player's live name
            prefix,suffix=text.split()
            runs=[(38-compose(font,prefix)[1],prefix),(92,suffix)]
        else:
            runs=[((130-compose(font,text)[1])//2,text)]
        data=bytearray(256)
        for left,label in runs:
            for x,y in compose(font,label)[0]:
                u=x+left-1
                require(0<=u<128,"Bracket width")
                data[quadrant(u,y)]|=128>>(u%8)
        addr=take(free,len(data))
        directory+=pack("<H",addr)
        yield f"Team_{i}",0x590000+addr,data
    yield "TeamIndex",0x5998c0,directory
