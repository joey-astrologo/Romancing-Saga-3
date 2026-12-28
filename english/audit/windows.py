"""Lift shared 16px cell dictionaries back to verified Bold sources."""
from collections import Counter,defaultdict
from struct import iter_unpack,unpack_from
from tools.cartridge import require,sha
from english.bold import Font
from english.windows import LOOKUP,PLANAR,MONO,face,render
from .history import OUT,read,emit,fixture
from .index import products,CAPTURES


def alphabet(font):
    cells=defaultdict(set)
    for name in CAPTURES:
        calls=read(OUT/"units"/f"draw-{name}.json")["calls"]
        for key,group in calls.items():
            for method,_,args,kw in group:
                if method!="shop_prompts.cell_data":
                    continue
                text,n,x=args
                data=face(font,None,["text",text,n,x-1,0,n])
                require(sha(data)==key,"Mask shape")
                for p in range(n):
                    cells[data[p*32:p*32+32]].add((text,n,x-1,p,data))
    return cells


def split(pos,cells,data,misses):
    p=0
    while p<len(data):
        first=data[p:p+32]
        if not any(first):
            length=1
            while data[p+32*length:p+32*length+32]==bytes(32):
                length+=1
            yield ["space",length]
            p+=32*length
            continue
        choices=[]
        for text,n,dx,i,raw in cells.get(first,()):
            count=1
            while count+i<n and data[p+32*count:p+32*count+32]==raw[32*(i+count):32*(i+count+1)]:
                count+=1
            choices.append((-count,n,text,dx,i))
        if choices:
            size,n,text,dx,i=min(choices)
            yield ["text",text,n,dx,i,-size]
            p-=size*32
        elif pos==0x658300 and p==18*32:
            yield ["aurum"]
            p+=32
        else:
            misses.append([pos,p//32])
            grid=["".join(format(first[16*(y//8)+8*i+y%8],"08b") for i in range(2))
                  .replace("0",".").replace("1","#") for y in range(16)]
            yield ["art",grid]
            p+=32


def collect():
    stock=fixture()
    font=Font(read(OUT/"collected/bold.json"))
    cells=alphabet(font)
    raw,_,_=products()
    sites={a:(fn.split(".")[0],raw[k][off:off+b-a])for a,b,fn,k,off,_ in read(OUT/"after_banners.json")["other"]}
    labels=[]
    pointers=[]
    misses=[]
    for pos in sorted(PLANAR|MONO|set(LOOKUP)):
        name,buf=sites[pos]
        start=2*LOOKUP.get(pos,0)
        if start:
            pointers.append([pos,[pos&0xff0000|x if x else None for x, in iter_unpack("<H",buf[:start])]])
        data=buf[start:len(buf)-(pos==0x658300):2 if pos in PLANAR else 1]
        require(len(data)%32==0,"Partial cell")
        labels.append([pos,name,len(buf),list(split(pos,cells,data,misses))])
    titles=[]
    for i in range(31):
        addr,size=unpack_from("<HH",sites[0x3d9e00][1],10*i if i<28 else 280+(i-28)*4)
        titles.append([0x3d0000+addr,size//32])
    source=dict(titles=titles,pointers=pointers,labels=labels)
    total=0
    for name,pos,buf in render(font,stock,source):
        require(sites[pos][1]==buf,f"Window mismatch {name}")
        total+=len(buf)
    print(total,"window bytes",len(labels),"dictionaries",len(misses),"custom cells",misses[:6])
    emit(OUT/"collected/windows.json",source)


if __name__=="__main__":
    collect()
