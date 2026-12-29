"""Fixed 16px cell dictionaries, masks and title records."""
from struct import pack_into
from tools.cartridge import require
from .layout import pointer
from .lettering import paint

LOOKUP={0x16a400:32,0x16a700:80,0x16ae00:28,0x16b200:79,0x16b900:64,
        0x16bdc0:38,0x16be8c:24,0x16bf20:17,0x17ee10:364,0x17f3a8:18}
PLANAR={0x17f600,0x5ad400,0x5ae800,0x5c2000,0x5c3400,0x5db000,0x65a200,0x65de00,0x65f600}
MONO={0x16ad20,0x17d540,0x23fd00,0x26e888,0x3d7290,0x3d9f30,0x3db830,
      0x3ddba0,0x3ff400,0x3ffc00,0x658300,0x7999e8}


def face(font,stock,row):
    kind,*params=row
    if kind=="space":
        n,=params
        require(0<n<=128,"Empty advance")
        return bytes(n*32)
    if kind=="aurum":
        return stock[0x2dc240:0x2dc280:2]
    if kind=="art":
        grid,=params
        require(len(grid)==16 and all(len(line)==16 and set(line)<=set("#.")for line in grid),"Cell shape")
        return bytes(int(line[8*x:8*x+8].replace(".","0").replace("#","1"),2)
                     for y in (0,8)for x in (0,1)for line in grid[y:y+8])
    text,n,inset,start,count=params
    require(kind=="text" and 0<=start<start+count<=n,"Cell slice")
    return paint(font,"mask",16*n,inset,text)[32*start:32*(start+count)]


def inventory_command(font,sections,text):
    # Item cells 2..4 used to fall through to the Japanese glyph reader.
    # All D6 tables use independent 16-bit cell pointers. Share redundant
    # blank cells in the ten-cell Tomahawk name, preserving its full width
    # and all other pointers. Never overwrite a letter after a text edit.
    items=sections[0x16a700][1]
    name=sections[0x16ae00][1]
    require(not any(items[4:10]),"Inventory command already mapped")
    first=2*LOOKUP[0x16ae00]+18*32
    blank=[i for i in range(10) if not any(name[first+i*32:first+(i+1)*32])]
    require(len(blank)>=4,"Not enough blank name cells for Discard")
    ink=paint(font,"mask",48,(48-font.size(text))//2,text)
    for n,i in enumerate(blank[-3:]):
        cell=first+i*32
        offset=2*(18+i)
        ref=pointer(0x16ae00+cell,local=0xd6)
        require(name[offset:offset+2]==ref,"Unexpected name cell")
        name[offset:offset+2]=pointer(0x16ae00+first+blank[0]*32,local=0xd6)
        name[cell:cell+32]=ink[32*n:32*(n+1)]
        items[4+2*n:6+2*n]=ref


def render(font,stock,source):
    sections={}
    positions=set()
    for p,name,size,runs in source["labels"]:
        require(p in MONO|PLANAR|set(LOOKUP) and p not in sections,"Invalid atlas")
        data=b"".join(face(font,stock,row) for row in runs)
        if p in PLANAR:
            packed=bytearray(2*len(data))
            packed[::2]=data
            data=packed
        table=2*LOOKUP.get(p,0)
        positions.update(range(p+table,p+table+len(data),64 if p in PLANAR else 32))
        buf=bytearray(table)+data
        if p==0x658300:
            buf.append(0)
        require(len(buf)==size,"Cell dictionary spill")
        sections[p]=(name,buf)
    require(set(sections)==MONO|PLANAR|set(LOOKUP),"Missing dictionary")
    for p,pointers in source["pointers"]:
        require(len(pointers)==LOOKUP[p],"Reader arity")
        for i,dest in enumerate(pointers):
            if dest is not None:
                require(dest in positions,"Missing label")
                sections[p][1][2*i:2*i+2]=pointer(dest,local=0xc0+(p>>16))
    if "discard" in source:
        inventory_command(font,sections,source["discard"])
    titles=bytearray(292)
    require(len(source["titles"])==31,"Incomplete panel titles")
    for i,(addr,n) in enumerate(source["titles"]):
        require(1<=n<=(8 if i<28 else 2) and all(addr+32*j in positions for j in range(n)),
                "Title length")
        ptr=pointer(addr,local=0xfd)
        pack_into("<2sH",titles,i*10 if i<28 else 280+(i-28)*4,ptr,32*n)
    yield "StatusTitles",0x3d9e00,titles
    for pos,(group,data) in sections.items():
        yield f"Window_{group}_{pos:06X}",pos,data
