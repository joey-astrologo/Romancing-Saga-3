"""Build combat labels and typed DMA descriptors from the English source.

Preserve the checked scatter windows of the moves, calls, targets and loot
generators. Top/bottom pairs share a bank. Target rows and reward columns
have finer-grained sharing, so they use separate dictionaries.
"""
from struct import pack, pack_into, unpack_from
from tools.cartridge import require
from .interface import compose

INTERIOR={2:32,3:48,4:64,5:80,6:88,7:104,8:120}


def take(gaps,n):
    run=min(((b-a,a,b) for a,b in gaps if b-a>=n),default=None)
    require(run and n>0,"Out of combat label space")
    _,a,b=run
    gaps.remove([a,b])
    gaps.append([a+n,b])
    return a


def exclude(gaps,lo,hi,whole=False):
    run=next(([a,b] for a,b in gaps if a<=lo<hi<=b),None)
    require(run,"Invalid directory reservation")
    gaps.remove(run)
    if not whole:
        gaps.extend([[run[0],lo],[hi,run[1]]])


def strips(ink,width,speech=False):
    require(width%8==0 and ink,"Strip alignment")
    outline={(x+dx,y+dy) for x,y in ink for dx,dy in ((1,0),(-1,0),(0,1),(0,-1))}
    require(all(0<=x<width and 0<=y<16 for x,y in (ink if speech else outline)),
            "Combat strip clipping")
    rows=[bytearray(2*width) for i in range(2)]
    for y in range(16):
        for x in range(width):
            color=1 if (x,y) in ink else 2 if speech else 3 if (x,y) in outline else 2*((x+y)&1)
            p=x//8*16+y%8*2
            for plane in range(2):
                if color&(1<<plane):
                    rows[y//8][p+plane]|=128>>(x%8)
    return tuple(map(bytes,rows))


def action(font,name):
    ink,width=compose(font,name)
    cells=next((n for n,w in INTERIOR.items() if width<=w),None)
    require(cells,"Move too wide "+name)
    span=INTERIOR[cells]
    left,right=2+min(x for x,y in ink),span-1-max(x for x,y in ink)
    shift=(right-left)//2 if abs(left-right)>=10 else 0
    return cells,strips({(x+shift,y) for x,y in ink},span)


def shout(font,name,pad):
    points,_=compose(font,name)
    left=min(x for x,y in points)
    ink={(x-left,y) for x,y in points}
    mark=max(x for x,y in ink)+4
    ink.update((mark,y) for y in (3,4,5,6,7,8,9,11,12))
    span=(mark+1+pad+7)//8*8
    return mark+1,strips({(x+pad,y) for x,y in ink},span,True)


def bubble(stock,src,width,pad):
    raw=stock[0x3d0000+src:0x3d0000+src+10]
    count=pos=0
    while pos<10 and raw[pos]!=0x50:
        count+=1
        pos+=1+(raw[pos]<0x24)
    for cells in range(max(count+2,4),13):
        span=14*(unpack_from("<H",stock,0x17e5e3+2*cells)[0]//32)+18
        if span>=width+20:
            bias=(span-width)//2-2-pad
            for k in range(1,5):
                start=(14*k+bias)//8*8-(14*k-6)
                require(0<=start and start+(width+pad+7)//8*8<=span,"Speech border")
            return cells,bias
    raise ValueError("Speech balloon too narrow")


def pairs(gaps,banks,shapes,output,speech=False):
    index={}
    def order(item):
        name,(cells,(row,_))=item
        return -len(row) if speech else -cells,name
    for name,(size,(a,b)) in sorted(shapes.items(),key=order):
        require(len(a)==len(b) and len(a)%16==0 and len(a)<=256,"Row transfer")
        for bank in banks:
            free=gaps[bank].copy()
            if not any(y-x>=len(a) for x,y in free):
                continue
            top=take(free,len(a))
            if not any(y-x>=len(b) for x,y in free):
                continue
            bottom=take(free,len(b))
            gaps[bank]=free
            output[bank<<16|top]=a
            output[bank<<16|bottom]=b
            index[name]=size,top,bottom,bank,len(a)-1
            break
        require(name in index,"Out of space for "+name)
    return index


def moves(font,stock,src,gaps):
    exclude(gaps[0x4e],0xc800,0xd480)
    out={}
    names={name for i,(_,name,_,_) in src['moves']}
    index=pairs(gaps,(0x77,0x78,0x4e),{n:action(font,n) for n in names},out)
    for i,(dest,name,reason,jp) in src["moves"]:
        cells,a,b,bank,last=index[name]
        out[0x4e0000+dest]=pack('<BBHHB3s',cells,last,a,b,bank,b'RS3')
    return out


def calls(font,stock,src,gaps):
    exclude(gaps[0x52],0xd500,0xdc00,True)
    names={i:name for i,(_,name,_,_) in src["moves"]
           if 0x2842<=i<0x31c0 and i!=0x2d6a or 0x3bc0<=i<0x3e40}
    out={0x524600:bytearray(2560),0x52d500:bytearray(640)}
    pad=src["pad"]
    shapes={n:shout(font,n,pad.get(n,0)) for n in set(names.values())}
    index=pairs(gaps,(0x52,0x50),shapes,out,True)
    for i,name in names.items():
        width,*ref=index[name]
        cells,bias=bubble(stock,i,width,pad.get(name,0))
        pos,first=(0x524600,0x27c0) if i<0x31c0 else (0x52d500,0x3bc0)
        pack_into('<BBHHBBH',out[pos],i-first,cells,bias,*ref,0x5352)
    return out


def target(font,name):
    ink,width=compose(font,name)
    span=(width+7)//8*8
    cells=(span//8+2)//2
    require(2<=cells<=8 and 16*cells-8>=width,"Overflow "+name)
    for n in range(3,10):
        bias=7*n-1-width//2
        for k in range(1,5):
            left=14*k-6
            start=(14*k+bias)//8*8
            if start<left or start+span>left+14*n+2:
                break
        else:
            return cells,n,bias,strips(ink,span)
    raise ValueError("No target alignment for "+name)


def targets(font,stock,src,gaps):
    shapes={name:target(font,name) for _,name in src["targets"]}
    pieces={row for _,_,_,rows in shapes.values() for row in rows}
    address={row:take(gaps[0x7b],len(row)) for row in sorted(pieces,key=lambda r:(-len(r),r))}
    directory=bytearray(2560)
    for i,name in src["targets"]:
        cells,n,bias,(a,b)=shapes[name]
        pack_into('<BBHHBB',directory,8*i,0 if i in src["prior"] else cells,n,
                  address[a],address[b],len(a)-1,bias)
    return {0x761400:directory,**{0x7b0000+p:r for r,p in address.items()}}


def column_store(font,gaps,bank):
    out={}
    tiles={}
    lines={}
    def put(data):
        offset=take(gaps[bank],len(data))
        out[(bank<<16)+offset]=data
        return offset
    def line(text):
        if text not in lines:
            ink,width=compose(font,text)
            span=(font.size(text)+10)//8*8
            require(width+2<=span<=144,"Wide reward")
            a,b=strips({(x+2,y) for x,y in ink},span)
            row=bytearray()
            for i in range(0,len(a),16):
                tile=a[i:i+16]+b[i:i+16]
                if tile not in tiles:
                    tiles[tile]=put(tile)
                row+=pack("<H",tiles[tile])
            lines[text]=put(row+bytes(2)),span
        return lines[text]
    return out,line


def loot(font,stock,src,gaps):
    out,line=column_store(font,gaps,0x63)
    header=line(src["receipt"])[0]
    out[0x638aff]=pack("<H",line(src["broken"])[0])
    directory=bytearray(2048)
    for i,name in src["loot"]:
        label,width=line(name+'!')
        cells=next((n for n in range(5,9) if width<=INTERIOR[n]),None)
        require(cells,"Wide reward "+name)
        pack_into('<BBHHH',directory,8*i,cells-1,0,label,line(name)[0],header)
    out[0x638200]=directory
    return out


def compile_labels(font,stock,inputs):
    src=inputs["battle"]
    for k,n in (("moves",576),("targets",320),("loot",256)):
        require(len(src[k])==len({i for i,_ in src[k]})==n,"Incomplete "+k)
    previous={}
    for fn in (moves,calls,targets,loot,mastery,lists,growth,lines):
        regions={int(k):v.copy() for k,v in inputs["windows"][fn.__name__].items()}
        result=fn(font,stock,src,regions,previous) if fn==lists else fn(font,stock,src,regions)
        if fn==moves:
            previous=result
        for p,data in sorted(result.items()):
            yield f"{fn.__name__}_{p:06X}",p,data


def mastery(font,stock,src,gaps):
    out,line=column_store(font,gaps,0x57)
    out[0x572900]=pack("<H",line(src["acquire"])[0])
    table=bytearray()
    entries=dict(src["moves"])
    for i in range(256):
        name=entries[0x27c0+10*i][1]+(src["ward"] if i>=220 else "!")
        pos,width=line(name)
        require(width<=(144 if i>=220 else 120),"Wide mastery")
        table+=pack("<BxH",9 if i>=220 else 7 if width>104 else 6,pos)
    out[0x572400]=table
    return out


def commands(src):
    items=dict(src["loot"])
    entries={0x280+8*i:(0x2800+8*i,items[i]) for i in range(80)}
    entries[0xa78]=0x2a80,items[22]
    entries.update(src["basic"])
    for i,(_,name,_,_) in src["moves"]:
        if i<0x31c0:
            entries[i]=0xc500+i-0x27c0,name
        if i>=0x3bc0:
            entries[i]=0x2500+i-0x3bc0,name
    return entries


def lists(font,stock,src,gaps,previous):
    exclude(gaps[0x64],0xc500,0xcf00)
    entries=commands(src)
    shapes={}
    directory={}
    for name in {name for _,name in entries.values()}:
        ink,width=compose(font,name)
        cells=next((n for n,w in INTERIOR.items() if width<=w),None)
        require(cells,"Command width")
        shapes[name]=cells,strips(ink,INTERIOR[cells])
    for _,(dest,name,_,_) in src["moves"]:
        if name not in shapes:
            continue
        record=previous[0x4e0000+dest]
        _,_,a,b,bank=unpack_from("<BBHHB",record)
        if shapes[name][1]==(previous[bank<<16|a],previous[bank<<16|b]):
            directory[name]=record[:7]
    out={}
    for name in directory:
        del shapes[name]
    for name,(cells,a,b,bank,last) in pairs(gaps,(0x64,),shapes,out).items():
        directory[name]=pack("<BBHHB",cells,last,a,b,bank)
    for dest,name in entries.values():
        out[0x640000+dest]=directory[name]+b'R'
    return out


def paper(stock,n):
    return 14*(unpack_from("<H",stock,0x17e5e3+2*n)[0]//32)+18


def speech(font,name,pad=0):
    ink,_=compose(font,name)
    return strips({(x+pad,y) for x,y in ink},(font.size(name)+7)//8*8,True)


def growth(font,stock,src,gaps):
    out={}
    directory=bytearray()
    delays=bytearray()
    for name,n,wait in src["growth"]:
        width=font.size(name)
        while n<=13 and paper(stock,n)<width+16:
            n+=1
        require(n<=13,"Level notification")
        bias=(paper(stock,n)-width)//2-2
        a,b=speech(font,name)
        top,bottom=take(gaps[0x60],len(a)),take(gaps[0x60],len(b))
        out[0x600000+top]=a
        out[0x600000+bottom]=b
        directory+=pack("<BBHHH",n,bias,top,bottom,len(a)-1)
        delays+=pack("<H6x",wait)
    out[0x606800]=directory
    out[0x606a80]=delays
    return out


def program(font,cart,i,text):
    import re,struct
    a,z=struct.unpack_from('<HH',cart,0x3d9800+2*i)
    src=cart[0x3d9a00+a:0x3d9a00+z]
    # Preserve the native per-glyph and explicit waits. Split at each inserted name.
    segments=[[]]
    while src:
        op=src[0]
        if op==0x25:
            segments[-1].append(src[1])
        elif op in (0x26,0x28,0x29):
            segments.extend([op,[]])
        elif op!=0x24:
            segments[-1].append(1)
        src=src[1+(op<0x24 or op==0x25):]
    pieces=re.split(r'(\{\w+\})',text)
    require(len(segments)==len(pieces),'Variable count')
    result=bytearray()
    for part,ops in zip(pieces,segments):
        if isinstance(ops,int):
            require(part=={0x26:'{skill}',0x28:'{hero}',0x29:'{enemy}'}[ops],'Wrong battle name')
            result.append({0x26:251,0x28:249,0x29:250}[ops])
            continue
        count=ops.count(1)
        step=0
        pos=0
        def emit(fragment):
            result.extend(252 if c=='\n' else font.alphabet.index(c) for c in fragment)
        for n in ops:
            if n==1:
                step+=1
                end=(step*len(part)+count-1)//count
                emit(part[pos:end])
                result.append(254)
                pos=end
            else:
                result.extend((253,n))
        emit(part[pos:])
    return bytes(result)+b'\xff'


def lines(font,stock,src,gaps):
    out={}
    def emit(data):
        pos=take(gaps[0x60],len(data))
        out[0x600000+pos]=data
        return pack("<H",pos)
    names={0x280+8*i:n for i,n in src["loot"]}
    names.update({0xa80+8*i:n for i,n in src["targets"]})
    names.update({i:n for i,(_,n,_,_) in src["moves"]})
    names.update({i:n for i,(_,n) in src["basic"]})
    texts={s:emit(bytes(font.alphabet.index(c) for c in s)+b'\xff')for s in sorted(set(names.values()))}
    buckets=[bytearray() for i in range(256)]
    for ref,name in sorted(names.items()):
        buckets[ref%256]+=bytes([ref>>8])+texts[name]
    out[0x60b100]=b''.join(emit(row+b'\0') for row in buckets)
    table=bytearray(140)
    for i,(_,line) in src["lines"]:
        table[2*i:2*i+2]=emit(program(font,stock,i,line))
    out[0x60b300]=table
    records=bytearray()
    for i,n in ((54,5),(55,9)):
        name=dict(src["lines"])[i][1]
        bias=0 if i==54 else (paper(stock,n)-font.size(name))//2-2
        a,b=speech(font,name,2 if i==54 else 0)
        for x in range(0,8,2):
            require(0<=(x+bias)//8*8-x+6<=paper(stock,n)-len(a)//2,"Battle bubble")
        records+=bytes([n,bias])+emit(a)+emit(b)+pack("<H",len(a)-1)
    out[0x60b400]=records
    return out


def tournament_positions(font):
    """FE:FA00, eight shared 16x16 cells, two eight-pixel strips per cell.

    The FE:A835 blitter indexes characters, not whole labels. 1/2 share
    the same trailer, as do 4/5. Preserve all five original pairs and the
    intervening row stride. System records 905 through 909 supply the text.
    """
    cells=("1","P","2","3","P","4","P","5")
    top,bottom=bytearray(),bytearray()
    for text in cells:
        ink,_=compose(font,text)
        shift=0 if text=="P" else 8
        a,b=strips({(x+shift,y+1)for x,y in ink},16)
        top+=a
        bottom+=b
    return bytes(top+bottom)
