"""Map layout programs and two-pass collision/terrain streams."""
from collections import defaultdict
from functools import partial

from ..cartridge import BASE, require
from . import maps
from .archive import Unit
from .packing import Reader, word

OPS = ("grid","compact_grid","mixed_grid","stagger","compact_stagger","mixed_stagger",
       "line","compact_line","reverse_line","rectangle","compact_rectangle","compact_copy","copy")


def tile_ref(v, bias=0):
    n = v&1023
    obj = dict(palette=v>>10&7,priority=bool(v&8192),h=bool(v&16384),v=bool(v&32768))
    if n<bias:
        obj["stamp"] = n
    else:
        obj["tile"] = n-bias
    return obj


def tile_word(obj, bias=0):
    stamp = "stamp" in obj
    n = obj["stamp"] if stamp else obj["tile"]
    require(type(n) is int and 0<=n<(bias if stamp else 1024-bias) and
            type(obj["palette"]) is int and 0<=obj["palette"]<8 and
            all(type(obj[k]) is bool for k in ("priority","h","v")), "Invalid tile reference")
    return n+(0 if stamp else bias) | obj["palette"]<<10 | obj["priority"]<<13 | obj["h"]<<14 | obj["v"]<<15


def sizes(s, compact):
    if compact:
        b = s.byte()
        return [1+(b>>4),1+(b&15)]
    return [v+1 for v in s.take(2)]


def pair(values, compact):
    require(len(values)==2 and all(type(x) is int and 1<=x<=(16 if compact else 256) for x in values),
            "Bad coordinate pair")
    x,y = values
    return bytes([(x-1)<<4|(y-1)]) if compact else bytes((x-1,y-1))


def command(s):
    x,y,c = s.take(3)
    i = c>>2 if c&3==3 else -1
    require(i<len(OPS), "Undefined layout opcode")
    obj = dict(x=x,y=y,op=OPS[i] if i>=0 else "single")
    if 6<=i<=8:
        obj["length"] = s.byte()+1
    elif i>=0:
        obj["size"] = sizes(s,i in (1,4,10,11))
    if 0<=i<9:
        obj["step"] = sizes(s,i not in (0,3,6))
    if i>=11:
        obj["target"] = list(s.take(2))
        return obj
    v = (c if i==-1 else s.byte())<<8|s.byte()
    obj["graphic"] = tile_ref(v,256)
    if v&1023<256 and v&8192:
        colors = s.byte()
        obj["recolor"] = [colors>>4,colors&15]
    return obj


def emit(obj):
    i = -1 if obj["op"]=="single" else OPS.index(obj["op"])
    out = bytearray((obj["x"],obj["y"]))
    if i>=0:
        out.append(i*4+3)
        if 6<=i<=8:
            out.append(obj["length"]-1)
        else:
            out.extend(pair(obj["size"],i in (1,4,10,11)))
        if i<9:
            out.extend(pair(obj["step"],i not in (0,3,6)))
    if i>=11:
        require(len(obj["target"])==2, "Copy target")
        out.extend(obj["target"])
    else:
        v = tile_word(obj["graphic"],256)
        require(i!=-1 or v&1023<768,"Single tile collides with opcode")
        out.extend(word(v)[::-1])
        if v&1023<256 and v&8192:
            a,b = obj["recolor"]
            require(0<=a<16 and 0<=b<16,"Invalid stamp palette remap")
            out.append(a<<4|b)
    return out


def layout(s):
    p = s.p
    dimensions = s.byte()
    w,h = dimensions>>4, dimensions&15
    fill = tile_ref(s.number())
    end = p+s.number()
    require(1<=w<=7 and 1<=h<=7 and s.p<=end<=s.end,"Invalid plane header")
    items = []
    while s.p<end:
        items.append(command(s))
    require(s.p==end,"Bad plane command extent")
    return dict(width=32*w,height=32*h,fill=fill,commands=items)


def pack_layout(fields):
    w,h = fields["width"],fields["height"]
    require(0<w<256 and 0<h<256 and not (w%32 or h%32),"Invalid plane dimensions")
    body = b"".join(emit(c) for c in fields["commands"])
    return bytes([(w//32)<<4|h//32])+word(tile_word(fields["fill"]))+word(len(body)+5)+body


def read_cells(s,area):
    n = s.number()
    end = s.p+n
    flags = []
    while s.p<end:
        mask,x,y = s.take(3)
        flags.append(dict(mask=mask&254,x=x,y=y,compact=bool(mask&1),size=sizes(s,mask&1)))
    require(s.p==end,"Field mask length")
    fill,first = s.take(2)
    alternate = s.byte() if first==fill else first
    obj = dict(flags=flags,fill=fill,start_skip=first==fill,alternate=alternate,runs=[])
    if not s.data[s.p:s.p+1] or s.data[s.p]==0:
        require(s.byte()==0,"Terrain terminator")
        return obj
    while area>0:
        count = s.byte()
        if count==0:
            obj["runs"].append(dict(change=s.byte()))
            if s.data[s.p:s.p+1]==bytes(1):
                s.byte()
                break
            continue
        wide = count==255
        if wide:
            count = s.number()
        require(count>0,"Empty terrain run")
        obj["runs"].append(dict(count=count,wide=wide))
        area -= count
    return obj


def pack_cells(fields,area):
    out = bytearray()
    for f in fields["flags"]:
        require(not f["mask"]&1 and type(f["compact"]) is bool,"Invalid rectangle flags")
        out.extend((f["mask"]|f["compact"],f["x"],f["y"]))
        out.extend(pair(f["size"],f["compact"]))
    out = bytearray(word(len(out)))+out
    out.append(fields["fill"])
    if fields["start_skip"]:
        out.append(fields["fill"])
    out.append(fields["alternate"])
    for r in fields["runs"]:
        require(area>0,"Excess terrain data")
        if "change" in r:
            out.extend((0,r["change"]))
        else:
            n = r["count"]
            require(n>0 and (n<255 or r["wide"]),"Invalid run size")
            out.extend(b"\xff"+word(n) if r["wide"] else bytes([n]))
            area -= n
    if area>0:
        require(not fields["runs"] or "change" in fields["runs"][-1],"Missing terrain stop")
        out.append(0)
    return bytes(out)


def extract(image, descriptors):
    refs = defaultdict(set)
    for unit in descriptors:
        data = unit.fields["map"]
        for layer,p,patch in maps.sources(data):
            primary = data["primary"]
            if patch and layer=="cells" and len(data.get("primary_patches",[]))==1:
                primary = data["primary_patches"][0]["source"]
            dim = image[primary-BASE]
            refs[p].add((dim>>4)*(dim&15)*1024 if layer=="cells" else 0)
    locations = sorted(refs)
    require(len(locations)==1774,"Unexpected map source population")
    for p,q in zip(locations,locations[1:]+[0x350000]):
        require(len(refs[p])==1,"Conflicting map views")
        area, = refs[p]
        s = Reader(image,p,q)
        if area:
            fields = read_cells(s,area)
            encoder = partial(pack_cells,area=area)
            family,readers = "MapCells",("DecodeFieldFlags","DecodeFieldTerrain")
        else:
            fields = layout(s)
            encoder = pack_layout
            family,readers = "MapLayers",("RunLayoutCommands","DecodeFieldLayout")
        require(s.p==q or (s.p,q) in ((0x17D53C,0x300000),(0x30FFFF,0x310000)), f"Map gap at {s.p:06X}")
        yield Unit(family,p,p,s.p,fields,encoder,readers,"5F")
