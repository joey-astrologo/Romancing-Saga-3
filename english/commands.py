"""Battle command strips with actor filters, queue lengths and wait counts."""
from struct import pack
from tools.cartridge import require
from .layout import pointer

ROWS={0x686f00:5,0x687500:10,0x688300:5,0x688800:13,0x689900:15,0x689a20:13}


def index(rows,start):
    result={}
    for i,(src,*_) in enumerate(rows):
        result.setdefault(src%256,start+18*i)
    return result


def lookup(words):
    return pack("<256H",*(words.get(i,0)for i in range(256)))


def slots(row,cols,size,art,wait):
    require(0<=row<=4 and 4<=cols<=9 and size%16==0 and 0<size<=16+32*cols and
            0<wait<2048 and art+2*size<=65536,"Battle panel parameters")
    return 0x404+row*512,size-1,0x8a30+row*1024


def render(source):
    tables={int(p):rows for p,rows in source["tables"].items()}
    for p,count in ROWS.items():
        rows=tables[p]
        require(len(rows)==count,"Battle command rows")
        data=bytearray(int(p!=0x689a20))
        for src,actor,row,cols,size,art,record_size,wait in rows:
            origin,n,dest=slots(row,cols,size,art,wait)
            require(record_size in (8,10) and src+record_size<=65536,"Source record")
            data+=pack("<9H",src,actor,origin,cols,n,dest,art,record_size,wait)
        yield f"Command_{p:06X}",p,data+bytes(4)
    cancel=index(tables[0x686f00],1)
    yield "CancelIndex",0x687000,bytes(cancel.get(i,0) for i in range(256))
    old=index(tables[0x689900],1)
    yield "FormerCommandIndex",0x688700,bytes(old.get(i,0)for i in range(256))
    palace=index(tables[0x687500],1)
    merged=lookup({**old,**{k:0x8000+v for k,v in palace.items()}})
    yield "PalaceIndex",0x688000,merged
    yield "PalaceIndexTail",0x6871b8,merged[0x1b8:0x1f8]
    # Narcissus points 2520 past 7500. A nonmatching row at +1 preserves
    # the native miss. Buckthorn adds 0D and A6 for its stack paths.
    active={**palace,**index(tables[0x689a20],0x2520)}
    for key in (*cancel,0x0d,0xa6):
        active.setdefault(key,1)
    # Daphne and Campanula keep the high bit for three late dispatches.
    for key in (0x2a,0x6a,0x74):
        require(key not in active,"Sentinel collides with command")
        active[key]=0x8000
    yield "BattleCommandIndex",0x686b00,lookup(active)
    early=bytearray()
    for record in source["early"]:
        if record is None:
            early+=bytes(16)
            continue
        row,cols,size,art,wait=record
        origin,n,dest=slots(row,cols,size,art,wait)
        early+=pack("<8H",10 if row else 8,cols,origin,row,n,dest,art,wait)
    yield "BattleCommandDMA",0x6a97c0,early


def old_skills(font,menu,records):
    from .techniques import columns,fields
    # Before two FD column moves there was no three-byte overlay at FFE2.
    mapping={0x3dffe2:0x3dffe5,0x3dfff0:0x3dfdb5}
    words=fields(menu)
    tables={}
    blocks={}
    for _,native,addr,_,refs in records:
        count,text=words[native]
        dest=[mapping.get(p,p)for p in refs]
        if addr>>16 in (0x38,0x39):
            tables[addr]=b"".join(pointer(p)for p in dest)
        for p,buf in zip(dest,columns(font,text,count)):
            if 0x3dfdb5<=p<0x3dfff3:
                require(blocks.setdefault(p,buf)==buf,"Prior skill conflict")
    for a,b in ((0x38ff44,0x38ffef),(0x39e040,0x39e0ee)):
        data=b"".join(tables[p]for p in sorted(tables)if a<=p<b)
        require(len(data)==b-a,"Prior pointer extent")
        yield f"PriorSkills_{a:06X}",a+0x400000,data
    yield "PriorSkillColumns",0x7dfdb5,b"".join(blocks[p]for p in range(0x3dfdb5,0x3dfff3,14))+bytes([255])*7
