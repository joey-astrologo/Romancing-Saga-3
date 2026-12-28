"""Small split graphics, movement phases and alignment between code segments."""
from struct import pack

from tools.cartridge import require
from .interface import digits,quadrant
from .lettering import paint
from .names import reward

# EF mirror slot moved away from C6 by names.render. Rowan also moved
# FE:9598 to ED:5BD0 and EE:37E2 to E5:FCDD.
WALLET=((0x2b07d0,39),(0x2a53d4,39),(0x3fee95,39),(0x28c9d7,40),(0x3ffbd8,40),(0x17f5db,37),
        (0x3ff3d8,36),(0x19e17e,34),(0x2a2250,32),(0x18ced4,41),(0x2d5bd0,41),(0x37ffd6,41),
        (0x25fcdd,40),(0x26e3ba,38),(0x2260db,37),(None,34),(0x2dc7bf,33),(0x26abe1,31))


def render(stock,font,text,names,source,moved=None):
    wallet=reward(font,text,168)
    off=0
    for pos,n in WALLET:
        if pos:
            yield f"Wallet_{off}",(moved or {}).get(pos,pos),wallet[off:off+n]
        else:
            require(off==574,"Name pool wallet link")
        off+=n
    require(off==len(wallet),"Truncated wallet")
    for i,pos in enumerate((0x16b8df,0x18d15f,0x24ffdb,0x3d7cdb)):
        row=paint(font,"action",48,2,source["money"][i//2])
        start=64+96*(i%2)
        yield f"WalletSuffix_{i}",pos,row[start:start+32]
    for previous,where,word in ((False,0x69a600,"KitchenLeader"),(True,0x62e500,"OgreTarget")):
        data=bytearray()
        for name in names:
            data+=bytes(k-128 for k in font.encode(name)).ljust(8,b"\0" if previous else b"\xff")
        yield word,where,data
    phases=bytearray()
    for i,name in enumerate(names):
        p=0x3d1480+i*8
        n=len(stock[p:p+8].rstrip(b"P"))
        phases+=bytes((j*len(name)+n-1)//n for j in range(1,n+1)).ljust(8,b"\0")
    yield "OgreNameCadence",0x62e4c0,phases
    yield "OgreReplySteps",0x62e480,pack("<11H",0xae00,0xb040,0xb280,0,0xc400,0xc640,0xc880,0xcac0,0xd200,0xd440,0xd680)
    yield "SquallCommand",0x5b5100,paint(font,"action",64,0,source["move"])
    mask=bytearray(64)
    for x,y in digits(stock)[0]:
        mask[2*quadrant(x+8,y)]|=128>>(x%8)
    yield "MinuteTensZero",0x5df160,mask
    yield "GainColumns",0x2ffff5,bytes(128+x for x in (-2,-2,4,4,2,1,0,0,3,-2,4))
    for pos,first,line in source["tails"]:
        width=((font.size(line)+15)//16)*16
        glyph=paint(font,"name",width,0,line)
        require(first>=0 and first%32==0 and first+32<=len(glyph),"Name half cell")
        yield f"HalfCell_{pos:06X}",pos,glyph[first:first+32]


def padding(source):
    for p,n,name in source["align"]:
        require(0<n<=256,"Invalid module spacing")
        yield f"Alignment_{p:06X}",p,bytes(n),"padding",name
