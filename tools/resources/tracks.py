"""Battle choreographies. Split track lists from bytecode using C1's two separate record strides."""
from collections import deque
from functools import partial
from pathlib import Path
import re
from struct import Struct,unpack_from

from ..cartridge import require
from ..effect_tables import method_slot
from .archive import Unit
from .fixed import table
from .packing import word
from .records import decode,encode
from .packing import Reader

E9,EA = 0x290000,0x2A0000
REGIONS = ((E9,0x29FD84),(0x2AC000,0x2AF3EA))
# Additional bytes fetched through another view, after the physical list.
SHARED = {0x295DF7:1,0x2967BE:1,0x29C89B:20,0x2AC226:4}
JUMPS = {26,150,151,155,156,185,187,188,189}
SPAWNS = {9:E9,10:E9,11:EA,12:EA}
# A zero dispatch length keeps the cursor stationary. Handler logic determines physical length.
LENGTHS = {0x19:1,0x24:1,0x96:3,0x97:3,0x98:1,0xBC:4}
FORMATS = {
    0x09:"*group",0x0A:"*group",0x0B:"*group",0x0C:"*group",
    0x17:"ticks",0x18:"iterations",0x1A:"*target",0x28:"main sub",0x29:"main sub",
    0x61:"x y",0x62:"track_offset modulus bias",0x8A:"pose",
    0x96:"*target",0x97:"*target",0x99:"command first second",0x9A:"ticks",
    0x9B:"weapon *target",0x9C:"condition *target",0xAA:"method",0xAB:"method parameter",
    0xB9:"mask *target",0xBA:"mask",0xBB:"side *target",0xBC:"side *target",0xBD:"*target",
}
for i in range(1,8):
    FORMATS[i] = "*tile"
for i in (16,17,18,19,27,28,29,108,109,110,111,116,117,118,119,124,125,126,127,132,133,134,135,139,193,194,195):
    FORMATS[i] = "dx dy"


def descriptors(image):
    source = Path(__file__).resolve().parents[2]/"src/data/effect_tables.asm"
    text = source.read_text().split("PresentationCommands:")[1].split("PresentationCommandsEnd:")[0]
    names = re.findall(r"\.DW (\w+)\s*;",text)
    require(len(names)==256,"Presentation dispatch count")
    result = []
    for i,name in enumerate(names):
        flags,length = image[0x1B2CD+4*i:0x1B2CF+4*i]
        size = LENGTHS.get(i,length)
        require(1<=size<=5 and (i in LENGTHS)==(length==0),"Changed dispatch advance")
        keys = FORMATS.get(i,("","","value","first second","first second third","*first *second")[size]).split()
        spec = Struct("<"+"".join("H" if k.startswith("*") else "B" for k in keys))
        require(spec.size==size-1,f"Track command width {i:02X}")
        result.append((f"{i:02X}_{name}",spec,tuple(k.lstrip("*") for k in keys)))
    return result


def get(image,p):
    return unpack_from("<H",image,p)[0]


def inside(p):
    return any(a<=p<b for a,b in REGIONS)


INDEX = (
    ("ActionTracks",0x26C635,256,E9,5,"QueueActionTracks"),
    ("MagicTracks",0x26C835,256,E9,5,"QueueActionTracks"),
    ("PacketFive",0x26CA35,20,E9,5,"QueueActionTracks"),
    ("CombinedTracks",0x26CA5D,32,EA,5,"QueueCombinationTracks"),
    ("SceneTracks",0x26CA9D,97,EA,4,"QueuePartyEntry"),
)


def discover(image,ops):
    require(len(image)>=REGIONS[-1][1] and len(ops)==256,"Incomplete presentation image")
    groups,commands = {},{}
    queue = deque()
    for _,start,n,bank,stride,_ in INDEX:
        queue.extend((bank+get(image,i),stride) for i in range(start,start+2*n,2))
    while queue:
        p,stride = queue.popleft()
        require(inside(p),f"Track pointer outside programs {p:06X}")
        if stride:
            if p in groups:
                require(groups[p][1]==stride,"Conflicting track group types")
                continue
            n = image[p]
            require(0<n<=60,"Invalid track count")
            end = p+1+n*stride-SHARED.get(p,0)
            groups[p] = end,stride
            for q in range(p+1,end,stride):
                queue.append(((EA if image[q+2]&16 else E9)+get(image,q),0))
        elif p not in commands:
            op = image[p]
            q = p+1+ops[op][1].size
            commands[p] = q
            if op in SPAWNS:
                queue.append((SPAWNS[op]+get(image,p+1),4))
            if op in JUMPS:
                queue.append(((p&0xFF0000)+get(image,q-2),0))
            if op not in (0x24,0x96,0x98):
                queue.append((q,0))
            if op==0x9A:
                require(image[q]==0x19,"Result timer must precede wait")
                queue.append((q+1,0))
    return groups,commands


def header(row,p,stride):
    n = row.value("count",maximum=60,minimum=1)
    complete = n-SHARED.get(p,0)//stride
    for i,item in enumerate(row.rows("tracks",complete)):
        item.value("script",2)
        item.bits(mode=2,options=2,ea=1,flags=2,active=1)
        item.value("attributes")
        if stride==5 and not (i==n-1 and p in SHARED):
            item.value("packet_slot",maximum=4)


def pack_list(fields,schema,original):
    # Bank, actor, count and start changes require re-running the global walk.
    require(fields==original,"Unsafe track list edit")
    return encode(schema,fields)


def assemble(fields,rows,ops):
    data = bytearray()
    require(len(fields["instructions"])==len(rows),"Resized effect sequence")
    for line,(p,op,guard) in zip(fields["instructions"],rows):
        name,spec,names = ops[op]
        require(line.keys()=={"pc","operation",*names} and line["pc"]==p&65535 and
                line["operation"]==name and all(line[k]==v for k,v in guard.items()),"Changed effect control flow")
        args = [line[k] for k in names]
        require(all(type(x) is int and 0<=x<=65535 for x in args),"Bad effect operand")
        data.append(op)
        data.extend(spec.pack(*args))
    return bytes(data)


def sequence(image,start,end,ops,groups,live):
    commands,rows = [],[]
    p = start
    while p<end:
        op = image[p]
        name,spec,keys = ops[op]
        args = dict(zip(keys,spec.unpack_from(image,p+1)))
        line = dict(pc=p&65535,operation=name,**args)
        guard = {k:v for k,v in args.items() if k in ("target","method","group")}
        if "method" in args:
            v = args["method"]
            base = get(image,(0x165AF if op==170 else 0x1662B)+(v&252)//2)
            method_slot(op,v,base)
        if "target" in args and p in live:
            require((p&0xFF0000)+args["target"] in live,"Invalid track branch")
        if "group" in args:
            require(SPAWNS[op]+args["group"] in groups,"Unknown spawned tracks")
        if p in live:
            require(live[p]==p+1+spec.size,"Inconsistent track width")
        commands.append(line)
        rows.append((p,op,guard))
        p += spec.size+1
    require(p==end,"Effect command crosses table")
    return Unit("TrackPrograms",start,start,end,dict(instructions=commands),partial(assemble,rows=rows,ops=ops),
                ("StepBattleTracks","DispatchBattleCommand"),"5L")


def extract(image):
    ops = descriptors(image)
    groups,live = discover(image,ops)
    for family,start,n,bank,stride,reader in INDEX:
        offsets = [get(image,i) for i in range(start,start+2*n,2)]
        def pack(fields,original=offsets):
            require(fields["groups"]==original,"Changed track group index")
            return b"".join(word(i) for i in original)
        yield Unit(family,0,start,start+2*n,dict(groups=offsets.copy()),pack,(reader,),"5L")
    covered,targets = set(),set()
    for lo,hi in REGIONS:
        cursor = lo
        for p in sorted([k for k in groups if lo<=k<hi]+[hi]):
            require(cursor<=p,"Overlapping effect groups")
            if cursor<p:
                u = sequence(image,cursor,p,ops,groups,live)
                targets.update(lo&0xFF0000|v["target"] for v in u.fields["instructions"] if "target" in v)
                covered.update(lo&0xFF0000|v["pc"] for v in u.fields["instructions"])
                yield u
            if p!=hi:
                cursor,stride = groups[p]
                schema = partial(header,p=p,stride=stride)
                fields = decode(schema,Reader(image,p,cursor))
                original = decode(schema,Reader(image,p,cursor))
                reader = ("QueueActionTracks" if p<EA else "QueueCombinationTracks") if stride==5 else (
                    "AppendE9Tracks" if p<EA else "AppendEaTracks")
                yield Unit("TrackLists",p,p,cursor,fields,partial(pack_list,schema=schema,original=original),(reader,),"5L")
    require(live.keys()|targets<=covered,"Track entry inside operand or list")
    def shape(row,count):
        for point in row.rows("vertices",count):
            point.columns("x y")
    for p,family,count,n,reader in ((0xF3EA,"FourTriangles",128,4,"DrawFourTriangles"),
                                    (0xF7EA,"TwoTriangles",128,4,"DrawTwoTriangles"),
                                    (0xFBEA,"TrackTriangles",128,3,"LoadTrackTriangle")):
        yield from table(image,"5L",family,EA+p,count,n*2,partial(shape,count=n),reader)
