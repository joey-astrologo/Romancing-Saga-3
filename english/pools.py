"""The two selector formats and the one-bit-per-address story markers."""
from struct import pack

from tools.cartridge import require
from .events import directory
from .layout import physical, extent, pointer

# The reader subtracts the start offset before indexing the bit plane.
# Cosmos and Larkspur split their planes at the indicated table boundaries.
PLANES=(
    (0x420000,0x426000,[0x414000]),(0x530000,0x538000,[0x540000]),
    (0x538400,0x539c00,[0x5dcc30]),(0x539c00,0x53b360,[0x6ac000]),
    (0x53b360,0x53b900,[0x5d3210]),(0x53b900,0x540000,[0x699800]),
    (0x555000,0x558000,[0x541a00]),(0x55b900,0x55fc40,[0x6ca000]),
    # 4B3 shares the old E1 trial bank. Only the masked bytes of its
    # own interval should be generated as a live selector.
    (0x427ec8,0x427f28,[0x414fd9]),
    (0x4d5800,0x4e0000,[0x51a120]),(0x4f1000,0x500000,[0x7441d0]),
    (0x750000,0x760000,[0x74ac50,0x71ad10]),
    (0x730000,0x740000,[0x720d80,0x723ce0,0x72cad0,0x72e7a0]),
    (0x610000,0x615800,[0x4c4d40]),(0x670000,0x674400,[0x4cb380]),
    (0x6d0000,0x6d3d40,[0x4cd3b0]),(0x71c000,0x720000,[0x72a810]),
    (0x7d0000,0x7d5900,[0x4c66a0]),(0x46b000,0x470000,[0x7ad350]),
    (0x489800,0x490000,[0x627c20]),(0x4aa800,0x4b0000,[0x6e8f10]),
    (0x56c000,0x570000,[0x748c48]),(0x620000,0x624e00,[0x7ae210]),
    (0x6cc000,0x6d0000,[0x747400]),(0x740000,0x743c00,[0x7294c0]),
    (0x7a0000,0x7a4800,[0x7aa620]),
)


def planes(programs):
    for start,end,sites in PLANES:
        bits=bytearray((end-start)//8)
        for label,(pc,data,marks) in programs.items():
            if start<=pc<end:
                require(pc+len(data)<=end,"Crossed marker table")
                for mark in marks:
                    i,b=divmod(pc+mark-start,8)
                    require(0<=mark<len(data) and 80<=data[mark]<96 and not bits[i]&(1<<b),
                            "Duplicate or invalid marker")
                    bits[i]|=1<<b
        width,rem=divmod(len(bits),len(sites))
        require(not rem,"Unaligned plane")
        for i,site in enumerate(sites):
            yield f"Marks_{start:06X}_{i}",site,bytes(bits[i*width:(i+1)*width])


def title_rows(font,page):
    """Centered two-plane 16x16 cells. Deduplicate only after outlining the full page."""
    lines=page.splitlines()
    require(0<len(lines)<=11,"Panel height")
    ink=set()
    for row,text in enumerate(lines,1):
        if not text:
            continue
        font.encode(text)
        pixels=set()
        pen=0
        for c in text:
            pixels.update((pen+x,y) for x,y in font.ink[c])
            pen+=font.width[c]
        width=2+max(x for x,y in pixels)
        require(width<=232,"Panel overflow")
        ink.update(((256-width)//2+x,16*row+y) for x,y in pixels)
    cells={}
    for x,y in {(x+i,y+j) for x,y in ink for i in (-1,0,1) for j in (-1,0,1)}:
        tile=cells.setdefault((x//16,y//16),bytearray(64))
        at=x%16//8*16+y%16//8*32+y%8*2
        tile[at]|=128>>(x%8)
        if (x,y) in ink:
            tile[at+1]|=128>>(x%8)
    for row in range(1,len(lines)+1):
        yield [bytes(cells.get((x,row),bytes(64))) for x in range(1+max(
              (x for x,y in cells if y==row),default=-1))]


def titles(font,pages):
    tiles={}
    scripts={}
    require(len(pages)==4,"Missing automatic title pages")
    for i,page in enumerate(pages,0x805):
        data=bytearray()
        for row in title_rows(font,page):
            data.append(0x24)
            for tile in row:
                data.extend(pack(">H",0x2000+tiles.setdefault(tile,len(tiles))))
        scripts[i]=bytes(data)
    require(len(tiles)<=512,"Panel dictionary overflow")
    return scripts,list(tiles)


def field(catalog,programs,panels):
    scripts,tiles=titles(catalog.font,panels["pages"])
    targets=[]
    for label,(pc,data,marks) in programs.items():
        if catalog.index[label]["mode"]=="selector":
            targets.append((int(label,16),pc,pc+len(data)))
        yield "Event_"+label,physical(pc),data
    for i,data in scripts.items():
        start=panels["starts"][str(i)]
        targets.append((i,start,start+len(data)))
        yield f"Title_{i:03X}",start,data
    require(len(targets)==1269,"Missing selector")
    yield "EnglishEvents",0x410000,directory(targets)
    require(len(tiles)==len(panels["tiles"]),"Unreserved title glyphs")
    table=bytearray()
    for i,(p,data) in enumerate(zip(panels["tiles"],tiles)):
        extent(p,len(data))
        table.extend(pointer(p,local=0x59))
        yield f"TitleGlyph_{i:03X}",p,data
    yield "TitleIndex",0x597588,bytes(table)
    yield from planes(programs)


def treasure(catalog):
    table=bytearray()
    for i,start,limit in ((0,0x49a500,0x49ac80),(128,0x49c500,0x49cf40)):
        data=bytearray()
        for bare,lower in (catalog.items+[["",""]])[i:i+128]:
            require(lower.endswith(bare),"Treasure name must be an article plus inventory name")
            p=start%65536+len(data)-8
            table+=pack("<HH",p+len(lower)-len(bare),p)
            data+=bytes(catalog.font.alphabet.index(c) for c in lower)+b'\xff'
        require(start+len(data)<=limit,"Treasure pool")
        yield f"TreasureNames_{i}",start,data
    yield "TreasureIndex",0x499000,table
    bounds=bytearray()
    for event in (0x801,0xb55,0xb56,*range(0xb4f,0xb55)):
        pc,data,_=catalog.compile([],[f"{event:03X}"])[0][f"{event:03X}"]
        require(pc>>16==(0x48 if 0xb4f<=event<=0xb54 else 0x56),"Reward bank")
        bounds+=pack("<HH",(pc&65535)+len(data),(pc&65535)+1)
    yield "TreasureBounds",0x499400,bounds
