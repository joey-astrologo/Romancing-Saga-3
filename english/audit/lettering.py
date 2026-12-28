"""Identify exact Bold runs in earlier source renderers. No fuzzy OCR.

The glyph dictionary distinguishes drawn columns, spacing and palette. Only
accept a reconstruction if the entire packet round trips through the renderer.
"""
from collections import Counter,defaultdict
from functools import lru_cache
from tools.cartridge import require
from english.lettering import paint,FRAME
from english.interface import compose
from english.bold import Font
from .history import OUT,emit,read
from .index import products


def columns(ink):
    return tuple(sum(1<<y for x,y in ink if x==i) for i in range(
                 min(x for x,y in ink),1+max(x for x,y in ink)))


def dictionary(font):
    glyphs=defaultdict(list)
    for ch in font.alphabet[1:]+"[]":
        points=compose(font,ch)[0]
        key=columns(points)
        glyphs[key[0]].append((key,ch))
    return glyphs


@lru_cache(maxsize=65536)
def unit(bits):
    return tuple(sum(1<<i for i,v in enumerate(bits) if v&(128>>x)) for x in range(8))


def identify(glyphs,row):
    index=0
    while index<len(row) and not row[index]:
        index+=1
    if index==len(row):
        return
    start=index
    text=""
    while index<len(row):
        gap=0
        while index<len(row) and not row[index]:
            gap+=1
            index+=1
        if index==len(row):
            break
        if gap and gap%4:
            return
        text+=" "*(gap//4)
        options=[(key,c) for key,c in glyphs.get(row[index],()) if row[index:index+len(key)]==key
                 and (index+len(key)==len(row) or not row[index+len(key)])]
        if len(options)!=1:
            return
        key,ch=options[0]
        text+=ch
        index+=1+len(key)
    return start-1,text


def patterns(raw):
    if len(raw)%32:
        return
    if raw.startswith(FRAME) and raw[len(raw)//2:].startswith(FRAME):
        mid=len(raw)//2
        yield "command",raw[16:mid],raw[mid+16:]
        return
    if raw[0]==raw[1]==0xff:
        return
    if all(x^y==255 for x,y in zip(raw[::2],raw[1::2])):
        yield "shout",raw[:len(raw)//2],raw[len(raw)//2:]
    else:
        yield "action",raw[:len(raw)//2],raw[len(raw)//2:]
        if not any(x&~y for x,y in zip(raw[1::2],raw[::2])):
            yield "name",raw[1::2],None
    if not any(raw[1::2]) and len(raw)%64==0:
        yield "stamp",raw[::2],None
    for kind in ("mask","glyph","columns"):
        yield kind,raw,None


def pixels(kind,a,b):
    if b is not None:
        for p in range(0,len(a),16):
            top=a[p:p+16:2]
            bottom=b[p:p+16:2]
            yield bytes(v&~s for v,s in zip(top+bottom,a[p+1:p+16:2]+b[p+1:p+16:2]))
    elif kind=="glyph":
        mid=len(a)//2
        for p in range(0,mid,8):
            yield a[p:p+8]+a[p+mid:p+mid+8]
    elif kind in ("mask","stamp"):
        for p in range(0,len(a),32):
            for j in (p,p+8):
                yield a[j:j+8]+a[j+16:j+24]
    else:
        for p in range(0,len(a),16):
            yield a[p:p+16]


def decoder(font):
    glyphs=dictionary(font)
    @lru_cache(maxsize=4096)
    def decode(data):
        for kind,a,b in patterns(data):
            row=sum((unit(tile) for tile in pixels(kind,a,b)),())
            if not 0<len(row)<=256:
                continue
            got=identify(glyphs,row)
            if not got:
                continue
            args=(kind,len(row),*got)
            try:
                if paint(font,*args)==data:
                    return args
            except ValueError:
                continue
    return decode


def collect(sites,raw):
    font=Font(read(OUT/"collected/bold.json"))
    decode=decoder(font)
    entries=[]
    for a,b,producer,k,offset,_ in sites:
        if b-a<32:
            continue
        data=raw[k][offset:offset+b-a]
        p=0
        name=producer.split(".")[0]
        while p+32<=len(data):
            run=decode(data[p:]) if len(data)-p<=1056 else None
            if run and p and run[0] in ("stamp","mask","glyph","columns"):
                run=None
            if run is not None:
                entries.append([a+p,name,[run]])
                break
            if data[p:p+16]==FRAME:
                stop=data.find(FRAME,p+16)
                if stop>p+16 and p+2*(stop-p)<=len(data):
                    run=decode(data[p:p+2*(stop-p)])
            elif data[p:p+4]==b"\x00\xff"*2:
                end=p
                while end+1<len(data) and data[end]^data[end+1]==255:
                    end+=2
                if end-p<=1024:
                    run=decode(data[p:end])
            if not run and data[p:p+2] in (b"\x00\x00",b"\x00\x55",b"\x00\xaa"):
                # Name windows abut one another. An inset of 0 is the
                # canonical left edge of a complete default name.
                for length in range(min(512,(len(data)-p)//32*32),63,-32):
                    maybe=decode(data[p:p+length])
                    if maybe and (maybe[0]=="name" and maybe[2]==0 or maybe[0]=="action"):
                        run=maybe
                        break
            if run:
                entries.append([a+p,name,[run]])
                p+=len(paint(font,*run))
            else:
                p+=min(32,len(data)-p) if not p and len(data)%32==0 else (len(data)-p)%32 or 32
    count=Counter()
    for p,name,runs in entries:
        for run in runs:
            count[run[0]]+=len(paint(font,*run))
    print(len(entries),"labels",sum(count.values()),count)
    return entries


if __name__=="__main__":
    raw,_,_=products()
    emit(OUT/"collected/lettering_art.json",collect(read(OUT/"after_views.json")["other"],raw))
