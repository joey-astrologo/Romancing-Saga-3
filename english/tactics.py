"""Army preparation help, order and formation lists, ranks and commander labels."""
from struct import pack

from tools.cartridge import require
from .combat import take, exclude
from .interface import quadrant


def compile_labels(font,inputs):
    army=inputs["army"]
    ink=font.ink.copy()
    top=min(y for x,y in ink['±'])
    ink['+']={(x,y) for x,y in ink['±'] if y<top+5}
    advance={**font.width,'+':max(x for x,y in ink['+'])+1}
    def width(text):
        return sum(advance[c] for c in text)
    def wrap(text):
        if '\n' in text:
            a,b=text.split('\n')
        elif width(text)<=222:
            a,b=text,''
        else:
            options=[(text[:k],text[k+1:])for k,ch in enumerate(text) if ch==' ']
            a,b=min(options,key=lambda pair:max(map(width,pair)))
        require(max(width(a),width(b))<=222,'Long help '+text)
        return a,b
    def cells(text,n,center=False,shift=0):
        data=bytearray(n*32)
        pen=shift+((16*n-width(text)+1)//2 if center else 0)
        for char in text:
            for dx,y in ink[char]:
                x=pen+dx-1
                require(0<=x<16*n and 0<=y<16,"Army cell overflow")
                data[quadrant(x,y)]|=128>>(x%8)
            pen+=advance[char]
        return data

    gaps=inputs["windows"]["tactics"].copy()
    table=bytearray(0x400)
    exclude(gaps,0x4f60,0x5360)
    exclude(gaps,0x7420,0x7420+army["size"])
    used={}
    def store(data):
        if data not in used:
            used[data]=take(gaps,len(data))
        return pack("<H",used[data])
    def entry(addr,i,data):
        k=addr+2*i-0x4f60
        require(0<=k<=len(table)-2 and not any(table[k:k+2]),"Tactics collision")
        table[k:k+2]=store(data)
    def row(addr,i,data):
        entry(addr,i,b''.join(store(data[k:k+32]) for k in range(0,len(data),32)))
    require(len(dict(army["text"]))==64 and len(dict(army["names"]))==96,"Tactics sources")
    for i,s in army["text"]:
        row(0x4f60,i,b''.join(cells(line,14) for line in wrap(s)))
    for i,s in army["orders"]:
        row(0x4fe0,i,bytes(cells(s,6,True)))
    forms=dict(army["forms"])
    for i in range(32):
        row(0x5042,i,bytes(cells(forms.get(i,army["placeholder"]),6,True)))
    row(0x5082,0,b''.join(cells(s,4) for s in army["labels"])+cells(army["page"],3,False,20))
    codes=dict(army["codes"])
    def encode(text):
        return bytes(codes[c] for c in text)+b'\0'
    for i,s in enumerate(army["ranks"]):
        entry(0x5084,i,encode(s+' '))
    for i,s in army["names"]:
        entry(0x5094,i,encode(s))
    entry(0x5154,0,encode('’s '+army["suffix"]))
    for c,num in codes.items():
        glyph=[sum(128>>(x-1)for x,v in ink[c] if v==y) for y in range(16)]
        entry(0x5160,num,bytes([advance[c],*glyph]))
    yield "TacticsIndex",0x4e4f60,table
    for data,pos in used.items():
        yield f"Tactics_{pos:04X}",0x4e0000+pos,data
