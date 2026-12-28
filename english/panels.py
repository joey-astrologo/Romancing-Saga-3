"""Status, equipment, creation and inventory number packets."""
from struct import pack
from tools.cartridge import require
from .interface import quadrant,digits


def labels(rows):
    original=bytearray()
    direct=bytearray()
    for x,y,tiles in rows:
        n=len(tiles)
        require(0<=x<=32-2*n and 0<=y<32 and n>0,"Menu coordinate")
        original+=bytes([x,y,n])
        direct+=pack("<HB",0x4800+x+32*y,n)
        for tile in tiles:
            require(0<=tile<1024,"Menu tile")
            original+=pack("<H",tile)
            dest=tile+0x4c if 0x254<=tile<0x2c0 else tile
            direct+=pack("<HH",0x2000+dest,0x2000+dest+2*bool(tile))
    require(len(direct)==214,"Missing prompt row")
    direct+=pack("<HBHHBB",0x485e,1,0x2000,0x2000,255,0)
    return original+b"\xff",direct


def figures(stock,rows):
    font=digits(stock)
    def run(width,*slots):
        result=bytearray(4*width)
        for shift,n in slots:
            for x,y in font[n]:
                x+=shift
                require(0<=x<width,"Attribute width")
                result[2*quadrant(x,y)]|=128>>(x%8)
        return result
    layout,packet=labels(rows)
    yield "AttributeLayout",0x3d7750,layout
    atlas=b"".join(run(16,(shift,n)) for shift,first in ((8,1),(2,0)) for n in range(first,10))
    yield "RecipientStats",0x5db6c0,atlas+packet
    # Restore the original VRAM page when returning to the party list.
    restore=bytearray(1216)
    at=0x3df917
    for i in range(19):
        size=1+int(stock[at]<0x50)
        code=int.from_bytes(stock[at:at+size],"big")
        at+=size
        require(0x50<=code<=255 or 0x2000<=code<0x2400,"Header glyph")
        index=code-(0x50 if code<=255 else 0x2000)
        p=0x2c0000+(index//8)*256+(index%8)*16
        restore[i*64:i*64+64:2]=stock[p:p+16]+stock[p+128:p+144]
    for i,addr in enumerate((0x65d200,0x65d800,0x65e600,0x65ec00)):
        yield f"EquipmentStats_{i}",addr,(restore,atlas,atlas[:256]+atlas[576:],restore[:896])[i]
    ages=(20,20,16,22,33,27,19,24)
    yield "HeroAges",0x5c2d00,b"".join(run(32,(11,n//10),(21,n%10)) for n in ages)
    profile=run(32,(10,1),(20,0))+run(32,(2,1),(12,0))
    for n in (0,5):
        profile+=run(32,(20,n))[64:]+run(32,(2,n))[:64]
    yield "StartingStats",0x5c3840,profile


def titles(font,stock,inputs):
    """Names keyed by the original 8-byte record and command labels with tick compensation."""
    from .names import CODES
    from .interface import compose
    from .layout import pointer
    from struct import pack_into
    table=bytearray()
    require(len(inputs["pub"])==42,"Actor count")
    for i,(p,n) in enumerate(inputs["pub"]):
        key=stock[0x3d1480+i*8:0x3d1488+i*8]
        require(0<n<=8,"Pub title width")
        table+=key+pointer(p,local=0x69)+pack("<HHH",0xd56d+len(key.rstrip(b"P")),n,0)
    yield "PubNames",0x691200,table
    atlas=bytearray()
    ids=bytearray(256)
    widths=bytearray(256)
    codes={**CODES,",":108,"?":109,".":110}
    for j,(ch,code) in enumerate(codes.items()):
        ids[code]=j
        widths[code]=font.width[ch]
        mask=bytearray(16)
        for x,y in font.ink[ch]:
            require(1<=x<=8,"Trade character")
            mask[y]|=256>>x
        atlas+=mask
    yield "PresidentGlyphId",0x6caf00,ids
    yield "PresidentFont",0x6cb100,atlas
    yield "PresidentAdvance",0x6cb500,widths
    before,after=inputs["prompt"].split("{name}")
    def encode(s):
        require(all(c in codes for c in s),"Trade prompt")
        return bytes(codes[c]for c in s)
    yield "PresidentBefore",0x6cb620,encode(before)
    yield "PresidentAfter",0x6cb640,encode(after)
    suffixes=inputs["companies"]
    require(len(suffixes)==14 and all(len(s)<16 and font.size("W"*8+s)<=160 for s in suffixes),
            "Trade title overflow")
    yield "CompanySuffix",0x6cbc00,b"".join(encode(s[::-1]).ljust(16,b"\0") for s in suffixes)
    lines=inputs["streak"]
    pool=bytearray()
    refs=bytearray(256)
    known={}
    require(len(lines)==107,"Streak coverage")
    for i,line in enumerate(lines):
        require(font.size(line)<=116,"Streak overflow")
        if line not in known:
            known[line]=0xaa00+len(pool)
            pool+=bytes(font.alphabet.index(c)for c in line)+b"\xff"
        pack_into("<H",refs,2*i,known[line])
    yield "BattleStreak",0x60a8f0,bytes(16)+refs+pool
    def ticks(addr,n):
        p=0
        count=0
        while p<n and stock[addr+p]!=80:
            count+=1
            p+=1+(stock[addr+p]<0x24)
        return max(1,count)
    yield "CommanderCost",0x708600,b"".join(pack("<H",1700*ticks(0x3d0280+8*i,8))for i in range(256))
    directory=bytearray(448)
    for x,p,text in inputs["commander"]:
        width=(font.size(text)+7)//8*8
        if x<320:
            wait=1985*ticks(0x3d0000+x,10)
        elif x<400:
            wait=6550 if x==360 else 4650
        else:
            wait={400:2200,408:15600,416:15800,424:1400,440:17100}[x]
        require(p>>16==0x70 and not any(directory[x:x+8]),"Commander strips")
        pack_into("<HHHH",directory,x,p%65536,p%65536+2*width,2*width-1,wait)
    yield "CommanderIndex",0x708400,directory
