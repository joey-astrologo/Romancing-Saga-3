"""Keyboard, player-name, age and former C6 transfer-block allocations."""
import string
from struct import pack_into

from tools.cartridge import require
from .build import ROOT
from .layout import address, pointer, physical

# Keep every low page byte unchanged. This is the old Birch pool, freed when
# script fetches moved to 43:6000. Keep FastROM and local JSR/JMP addresses.
POOL=0x2F60DE
LEGACY=0x690DE
END=0x6A4E5
SECTIONS={
    "WalletColumn":0x690DE,"NarrowAlphabet":0x69100,"MixedName":0x69900,
    "AgeCopy":0x699AC,"KeyboardAlphabet":0x69A00,"PlayerProportional":0x6A200,
    "PlayerGate":0x6A390,"TechniqueColumns":0x6A3B3,
}
CODES=dict(zip(string.ascii_uppercase+string.ascii_lowercase+" :",
               [*range(230,256),*range(81,107),80,107]))
SKILLS=((0x2bf500,109),(0x2bf9d0,110),(0x2bfd40,75),(0x226ecc,84),(0x3dd930,78))
ENTRIES={0x69900:"MixedName",0x699ac:"AgeCopy",0x6a200:"PlayerProportional",
         0x6a287:"Plot",0x6a31c:"Last",0x6a33b:"Transfer",0x6a390:"PlayerGate"}


def move(pos,pool):
    require(LEGACY<=pos<END,"Outside name pool")
    return pool+pos-LEGACY


def keyboard(font,pool):
    """C5:2B00 is a 256-entry local pointer table in the atlas bank."""
    keyboard=bytearray(512)
    indices=bytearray([255])*256
    atlases=[]
    for scale in (1,2):
        atlas=bytearray(2048)
        for i,(c,code) in enumerate(CODES.items()):
            pos=(i//8)*256+(i%8)*16
            if scale==2:
                pack_into("<H",keyboard,code*2,(move(0x69a00,pool)&65535)+pos)
                if c.isalpha():
                    indices[code]=font.code[c]-128
            width=scale*(font.width[c]-1)
            for x,y in font.ink[c]:
                for j in range(scale):
                    col=(16-width)//2+scale*(x-1)+j
                    require(0<=col<16,"Keyboard tile overflow")
                    if scale==2 and c in "MW" and col in (0,15):
                        continue  # Cedar keeps a clear column at each side.
                    atlas[pos+(y//8)*128+(col//8)*8+y%8]|=128>>(col%8)
        atlases.append(bytes(atlas))
    return bytes(keyboard),bytes(indices),*atlases


def reward(font,text,width):
    """2bpp victory strips with the stock checkerboard shadow."""
    ink=set()
    pen=0
    for c in text:
        ink.update((x+pen,y) for x,y in font.ink[c])
        pen+=font.width[c]
    require(max(x for x,y in ink)+2<=width and width%8==0,"Reward text clipped")
    shadow={(x+i,y+j) for x,y in ink for i,j in ((0,1),(0,-1),(1,0),(-1,0))}
    tiles=bytearray(4*width)
    for y in range(16):
        for x in range(width):
            color=1 if (x,y) in ink else 3 if (x,y) in shadow else 2*((x+y)&1)
            pos=(y//8)*2*width+(x//8)*16+2*(y%8)
            for plane in (0,1):
                tiles[pos+plane]|=((color>>plane)&1)<<(7-x%8)
    return bytes(tiles)


def skill_rows(image):
    for base,count in SKILLS:
        for p in range(base,base+count*8,8):
            pos=physical(int.from_bytes(image[p+3:p+6],"little"))
            width=image[p+6]
            require(0<width<=2*image[p+2] and 11<=image[p+7]<=14,"Invalid strip dimensions")
            yield p+3,pos,width


def columns(image):
    """Read all second-level pointers in the eight affected lists."""
    table={}
    for site,pos,width in skill_rows(image):
        if 0x6a3b3<=pos<END:
            table[site]=(pos-0x6a3b3,[physical(int.from_bytes(image[q:q+3],"little"))
                                    for q in range(pos,pos+width*3,3)])
    require(len(table)==8,"Expected eight moved strips")
    return table


def render(font,text,table,pool,assemble):
    """Yield named placements. The legacy location is only for comparison tests."""
    def target(pos):
        return move(pos,pool)
    def bus(pos):
        return address(target(pos))
    base=bus(LEGACY)&0xFF0000
    keys,indices,small,wide=keyboard(font,pool)
    yield "KeyboardPointers",0x52b00,keys
    yield "BoldIndices",0x52d00,indices
    yield "Keyboard",0x52860,assemble("keyboard",NameBank=base>>16)
    yield "NarrowAlphabet",target(0x69100),small
    yield "KeyboardAlphabet",target(0x69a00),wide
    yield "MixedName",target(0x69900),assemble("mixed",MixedOrigin=bus(0x69900)%65536,AtlasBankBase=base)
    yield "PlayerProportional",target(0x6a200),assemble("proportional",VwfOrigin=bus(0x6a200)%65536,
                                                       MixedName=bus(0x69900))
    yield "PlayerGate",target(0x6a390),assemble("player",PlayerOrigin=bus(0x6a390)%65536,
                                               PlayerProportional=bus(0x6a200))
    age=assemble("age",AgeCopy=bus(0x699ac))
    yield "AgeSetup",0x3ff0aa,age[:86]
    yield "AgeCopy",target(0x699ac),age[86:]
    data=reward(font,text,168)
    yield "WalletColumn",target(LEGACY),data[574:608]
    stream=bytearray()
    for site,(delta,targets) in sorted(table.items(),key=lambda row:row[1][0]):
        require(len(stream)==delta and all(q<0x400000 for q in targets),"Skill column order")
        yield f"TechniqueList_{int(site):06X}",int(site),pointer(target(0x6a3b3+delta))
        stream.extend(b"".join(map(pointer,targets)))
    require(len(stream)==306,"Missing technique columns")
    yield "TechniqueColumns",target(0x6a3b3),bytes(stream)


# Audited external long transfers. Include legacy upper aliases where a
# second copy was left at expansion time. Never scan pixels for opcodes.
CALLS={
    0x6a287:(0x2d5ca8,0x2d5caf,0x2f87f0,0x2f8d6a,0x2f8d71,0x4510b0,0x455057,0x455067,
             0x534718,0x54233f,0x556145,0x556d4b,0x5d10d1,0x5d1a5f,0x5d30e9,0x5d60dd,
             0x5d7af1,0x5dcb16,0x5dcb1d,0x5ec11b,0x6744dd,0x6a260a,0x6aa9dd,0x6b0525),
    0x6a31c:(0x2f87f4,0x54234e,0x542397),
    0x6a33b:(0x557bcc,0x557dcc),
    0x6a390:(0x3a5b16,),
}


def references(pool):
    for target,sites in CALLS.items():
        for site in sites:
            yield ENTRIES[target]+f"_from_{site:06X}",site,b"\x5c"+pointer(move(target,pool))
    # MVN on the final wallet row. Length register is count minus one.
    ptr=pointer(pool)
    yield "WalletBlockMove",0x2d5f4a,b"\xa2"+ptr[:2]+b"\xa9\x21\x00\x54\x7e"+ptr[2:]


def fragments(font,text,table,pool,assemble):
    for name,pos,data in (*render(font,text,table,pool,assemble),*references(pool)):
        yield name,pos,data
        if pos<0x400000 and not (pool<=pos<pool+END-LEGACY):
            yield name+"Alias",pos+0x400000,data
