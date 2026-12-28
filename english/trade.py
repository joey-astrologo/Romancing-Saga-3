"""One business label directory combining the firms, panels, actions and results."""
from struct import pack, pack_into
import re

from tools.cartridge import require
from .combat import take

TOKENS=('HERO','H_COMP_NAME','E_COMP_NAME','ART_NAME','T_SKILL','OWNER')


def encoded(font,name):
    require(0<font.size(name)<=256,"Trade text too long")
    return bytes([font.size(name)-1])+bytes(font.alphabet.index(c) for c in name)+b'\xff'


def masks(font,start):
    data=bytearray(11*128)
    for i,c in enumerate("0123456789,"):
        require(font.width[c]==(3 if c==',' else 7),"Money glyph width")
        for shift in range(4):
            for x,y in font.ink[c]:
                col=x+start+shift
                data[i*128+shift*32+y//8*16+col//8*8+y%8]|=128>>(col%8)
    return data


def compile_labels(font,inputs):
    source=inputs["trade"]
    for k,n in (("companies",203),("extra",52),("messages",120),("towns",26),("panels",253),
                ("actions",68),("special",2),("results",48)):
        require(len(dict(source[k]))==len(source[k])==n,"Trade records "+k)
    parts={}
    def store(data):
        if data not in cache:
            pos=take(gaps,len(data))
            require(pos not in parts,"Trade collision")
            cache[data]=pos
            parts[pos]=data
        return cache[data]
    def text(label):
        return store(encoded(font,label))
    directory=bytearray(536*2)
    def assign(i,label,replace=False):
        require(0<=i<536 and any(directory[2*i:2*i+2])==replace,"Trade slot "+str(i))
        pack_into("<H",directory,2*i,text(label))
    glyphs=bytearray(16*len(font.alphabet))
    for i,c in enumerate(font.alphabet):
        require(font.width[c]<=9,"Business font width")
        for x,y in font.ink[c]:
            glyphs[i*16+y]|=128>>(x-1)
    parts[0x2d00]=glyphs
    parts[0x2380]=font.widths
    parts[0x2410]=pack("<13H",0,0,0,0,1150,0,260,8750,8740,7050,9120,8550,9530)
    parts[0x24a0]=encoded(font,source["suffix"])
    gaps=[[0x2660,0x2c00],[0x3470,0x39a0],[0x39e0,0x3e90],[0x4610,0x4a20]]
    table=bytearray()
    for i,(_,name,_) in source["companies"]:
        require(i==len(table)//2,"Company order")
        cache={}
        table+=pack("<H",text(name))
    parts[0x1800]=bytes(table)
    gaps.extend([[0x4a40,0x4d30],[0x4d60,0x5020],[0x5270,0x5430],[0x5460,0x57f0]])
    cache={}
    for i,(_,name,_) in source["messages"]:
        assign(i,name)
    towns=bytearray(73*2)
    gaps.append([0x5810,0x5c40])
    for i,(_,name,_) in source["towns"]:
        cache={}
        require(font.size(name)<96,"Trade town width")
        pack_into("<H",towns,2*i,text(name))
    parts[0x19a0]=towns
    parts[0x8c30]=bytes(source["chars"][c] for c in source["after"])
    parts[0x8c50]=encoded(font,source["town"])
    parts[0x8c68]=encoded(font,source["call"])
    gaps=[[0x6678,0x6850],[0x6870,0x6970],[0x69f0,0x6b50],[0x6b80,0x6bf0],
          [0x6d80,0x6e50],[0x6e70,0x6fb0],[0x7440,0x76e0],[0x7d00,0x7df0],
          [0x7e20,0x8080],[0x8900,0x8c00],[0x8ca0,0x8f50],[0x9380,0x9750],
          [0x9890,0x9dc0],[0x9df0,0x9f40],[0x5c80,0x5ee0],[0x5fd0,0x6200]]
    cache={}
    for i,(_,label,_) in source["panels"]:
        assign(i,label)
    gaps=[[0x2800,0x29e0],[0x3270,0x3440],[0x40d0,0x4250],[0x4340,0x45e0],
          [0x4b50,0x4d20],[0x50e0,0x5230],[0x5470,0x57e0],[0x5a20,0x5c20]]
    cache={}
    programs=[0]*85
    for k,(label,ids) in source["actions"]:
        words=[]
        for token in re.split(r'(\{\w+\})',label):
            if token.startswith('{'):
                words.append(1+TOKENS.index(token[1:-1]))
            elif token:
                while font.size(token)>256:
                    cut=max(i+1 for i,c in enumerate(token) if c==' ' and font.size(token[:i+1])<=256)
                    words.append(text(token[:cut]))
                    token=token[cut:]
                words.append(text(token))
        programs[k]=store(pack(f'<{len(words)+1}H',*words,0))
    parts[0x2700]=pack('<85H',*programs)
    for i,(_,name,_) in source["extra"]:
        table+=pack("<H",text(name))
    parts[0x5820]=table
    for i,label in source["special"]:
        assign(i,label)
    parts[0x9180]=encoded(font,source["sale"])
    gaps=[[0x4340,0x45e0],[0x5480,0x57d0],[0x91b0,0x9340],[0x9480,0x9740]]
    tails=[]
    for i,(label,reference) in source["results"]:
        cache={}
        if 347<=i<=351:
            cut=label.rindex('Pidona' if i!=351 else 'Dophore')
            tails.append(text(label[cut:]))
            label=label[:cut].rstrip()
        assign(i,label,i in (71,82))
    parts[0x9160]=pack("<5H",*tails)
    for offset,(i,label) in enumerate(source["amounts"]):
        pos=0x87a0+32*offset
        parts[pos]=encoded(font,label)
        require(len(parts[pos])<=32 and not any(directory[2*i:2*i+2]),"Funds label")
        pack_into("<H",directory,2*i,pos)
    parts[0x9880]=encoded(font,source["prefix"])
    gaps=[[0x9950,0x9db0]]
    for i,label in source["setup"]:
        cache={}
        assign(i,label)
    parts[0x6240]=directory
    for p,label in zip((0x88a0,0x88c0,0x88e0),source["money"]):
        parts[p]=encoded(font,label)
    parts[0x7720]=masks(font,0)
    parts[0x80c0]=masks(font,4)
    for p,data in sorted(parts.items()):
        yield f"Trade_{p:04X}",0x6c0000+p,data
