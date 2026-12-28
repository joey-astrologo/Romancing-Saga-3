"""F7 geometry stamp pool. Preserve run/fixed decisions and parallel terrain."""
from struct import pack

from ..cartridge import require
from .archive import Unit
from .background import directory
from .layouts import tile_ref, tile_word
from .packing import Reader, word

STOP = b"\x00\xff\xff"


def stamp(s):
    n = s.byte()+1
    width = None
    if s.data[s.p:s.p+1]==b"\xff":
        s.byte()
        width = s.byte()
        require(width!=0,"Zero stamp width")
    high,remaining = None,n
    tokens = []
    while remaining:
        value = s.byte()
        escaped = value==255 if high is not None else value!=255 and value&3==3
        if not escaped:
            v = value<<8|s.byte() if high is None else high<<8|value
            tokens.append(dict(literal=tile_ref(v)))
            remaining -= 1
            continue
        code = s.byte() if high is not None else value
        op,count = code>>2&3, (code>>4)+1
        token = dict(prefix=code&3)
        if op==0:
            token.update(skip=count)
        elif op==1:
            v = (high if high is not None else s.byte())<<8|s.byte()
            token.update(repeat=count,graphic=tile_ref(v))
            remaining = max(0,remaining-count)
        elif op==2:
            high = s.byte()
            token.update(fixed=high,variant=count-1)
        else:
            token.update(escape=count-1)
            if count==1:
                high = None
            else:
                require(high is not None,"Escape outside fixed run")
                remaining -= 1
        tokens.append(token)
    terrain = []
    remaining = n
    while remaining:
        v = s.byte()
        if v==255:
            k = s.byte()+1
            terrain.append(dict(skip=k))
            remaining = max(0,remaining-k)
        else:
            terrain.append(v)
            remaining -= 1
    return dict(count=n,width=width,tokens=tokens,terrain=terrain)


def read(s):
    remaps = []
    for _ in range(2):
        cut = s.byte()
        remaps.append(dict(cut=cut,base=s.byte() if cut else None))
    records = []
    while s.data[s.p:s.p+3]!=STOP:
        require(len(records)<256,"Block set exceeds directory")
        records.append(stamp(s))
    s.take(3)
    return dict(remaps=remaps,stamps=records)


def pack_stamp(r):
    out = bytearray([r["count"]-1])
    if r["width"] is not None:
        out.extend((255,r["width"]))
    high = None
    for token in r["tokens"]:
        if "literal" in token:
            value = tile_word(token["literal"])
            if high is None:
                out.extend(word(value)[::-1])
            else:
                require(value>>8==high and value&255!=255, "Changed fixed high")
                out.append(value&255)
            continue
        if high is not None:
            out.append(255)
        prefix = token["prefix"]
        require(0<=prefix<4 and (high is not None or prefix==3),"Invalid stamp opcode")
        if "skip" in token:
            out.append((token["skip"]-1)<<4|prefix)
        elif "repeat" in token:
            out.append((token["repeat"]-1)<<4|4|prefix)
            value = tile_word(token["graphic"])
            require(high is None or value>>8==high,"Invalid fixed repeat")
            out.extend(word(value)[::-1] if high is None else bytes([value&255]))
        elif "fixed" in token:
            high = token["fixed"]
            out.extend((token["variant"]<<4|8|prefix,high))
        else:
            out.append(token["escape"]<<4|12|prefix)
            if not token["escape"]:
                high = None
    for cell in r["terrain"]:
        if type(cell) is int:
            require(0<=cell<255,"Terrain escape")
            out.append(cell)
        else:
            out.extend((255,cell["skip"]-1))
    return out


def encode(fields):
    head = bytearray()
    for remap in fields["remaps"]:
        head.append(remap["cut"])
        if remap["cut"]:
            head.append(remap["base"])
    data = bytes(head)+b"".join(pack_stamp(r) for r in fields["stamps"])+STOP
    check = Reader(data)
    require(read(check)==fields and check.p==len(data),"Ambiguous stamp encoding")
    return data


def pool(fields):
    """Expand to 7E:2400 format. X and Y share one byte."""
    result = bytearray()
    for r in fields["stamps"]:
        width = r["width"] or 16
        count = r["count"]
        result.append(count-1)
        x,y,n,high = 0,0,0,None
        for token in r["tokens"]:
            if "skip" in token:
                dy,x = divmod(x+token["skip"],width)
                y += dy
                continue
            if "fixed" in token:
                high = token["fixed"]
                continue
            if "escape" in token:
                if not token["escape"]:
                    high = None
                    continue
                v = high<<8|255
            else:
                v = tile_word(token.get("literal",token.get("graphic")))
            for _ in range(min(token.get("repeat",1),count-n)):
                result.extend(pack("<HB",v,((x<<4)|y)&255))
                n += 1
                x += 1
                if x==width:
                    y += 1
                    x = 0
        require(n==count,"Invalid stamp count")
        terrain = bytearray()
        for v in r["terrain"]:
            if type(v) is int:
                terrain.append(v)
            else:
                terrain.extend(b"\xff"*v["skip"])
        result.extend(terrain[:count])
    return bytes(result)


def extract(image):
    table,starts = directory("BlockDirectory",image,0x370000,64,0,3,"ExpandMapBlockSet")
    yield Unit(table.family,0,table.start,table.end,table.fields,table.encode,table.readers,"5F")
    limits = sorted(set(starts+[0x21B000,0x360000,0x370000,0x380000]))
    for i,p in enumerate(starts):
        q = limits[limits.index(p)+1]
        s = Reader(image,p,q)
        fields = read(s)
        require(s.p==q or q%65536==0 or q==0x21B000,f"Unexpected stamp gap {s.p:06X}")
        yield Unit("BlockSets",i,p,s.p,fields,encode,("BeginBlockRecord","ExpandBlockTerrain"),"5F")
