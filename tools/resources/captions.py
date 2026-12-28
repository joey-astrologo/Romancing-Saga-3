"""C3 caption bytecode, actor groups and patch maps. All addresses within FA unless noted."""
from functools import partial
from pathlib import Path
import re

from ..cartridge import require
from .archive import Unit
from .fixed import table,columns
from .packing import Reader,word
from .records import encode,decode

FA = 0x3A0000
GROUPS = 0x19B300
BRANCH = (6,13,18,39,48,49,84,85,89,132,169,202,214)
FIELDS = {
    1:"*actor",2:"*actor",3:"*prototype",4:"*ticks",12:"*repeats",16:"*offset",17:"*offset",
    0x14:"*slot *angle radius *dx *dy flags",0x15:"*slot *angle *radius *dx *dy",
    0x16:"a b c",0x1C:"*color *offset",0x1D:"channel port",0x24:"main sub",
    0x28:"*angle *radius *x *y projection",0x2B:"*delta",0x2C:"*delta",0x2D:"*delta",
    0x3F:"destination palette",0x41:"*offset count",0x46:"mode channel port *table *first *last",
    0x47:"*first *second *count",0x4A:"main sub",0x4B:"*offset *source",0x4C:"*scale",
    0x5A:"*parameters",0x61:"*destination *source bank stride side frames",
    0x63:"*pose",0x64:"*backdrop",0x67:"*pattern",0x75:"*x *y",0x7A:"*actor",
    0x82:"*offset slot *dx *dy *tile flags",0x84:"*flag_byte mask *target",0x85:"first second",
    0x8F:"phase radius",0x94:"layer *x *y",0xA1:"*value *offset",0xA2:"*delta *offset",
    0xA6:"*actor",0xA7:"*graphic",0xAF:"layer *offset count",0xB9:"*first *last",
    0xBA:"register value",0xBB:"register delta",0xBE:"mode channel *value first last",
    0xBF:"*source *selector",0xC0:"*source *selector",0xC8:"*x *y",
}
for op in BRANCH:
    FIELDS.setdefault(op,"mask *target" if op in (84,85,89) else "*target")
for first,last,spec in ((0x17,0x1B,"low high"),(0x34,0x38,"layer *value"),(0x5F,0x61,"*start count"),
                        (0xB6,0xB8,"*start count")):
    for op in range(first,last):
        FIELDS[op] = spec


def commands(image):
    source = Path(__file__).resolve().parents[2]/"src/data/caption_data.asm"
    pairs = re.findall(r"\.DW (\w+), (\w+)\s*; [A-F0-9]{2}",source.read_text())
    require(len(pairs)==217,"Caption command table")
    return [(a,b,image[0x3BC45+i*8],image[0x3BC46+i*8]) for i,(a,b) in enumerate(pairs)]


def instruction(row,op,dispatch):
    a,b,n,flags = dispatch[op]
    row.marker(op)
    contract = dict(handler=a,alternate=b,yields=bool(flags&1),advance=bool(flags&2))
    for key,value in contract.items():
        require(row.claim(key,value)==value,"Changed caption dispatch")
    for token in FIELDS.get(op,{1:"",2:"value",3:"*value"}.get(n,"")).split():
        row.value(token.lstrip("*"),2 if token.startswith("*") else 1)


def code(image):
    dispatch = commands(image)
    nodes = {}
    for begin,stop in ((0x8000,0x8FF3),(0x9047,0xA4D7)):
        reader = Reader(image,FA+begin,FA+stop)
        while reader.p<reader.end:
            p = reader.p-FA
            op = image[reader.p]
            require(op<len(dispatch),"Caption opcode")
            nodes[p] = decode(partial(instruction,op=op,dispatch=dispatch),reader)
            require(reader.p==FA+p+dispatch[op][2],f"Caption operand width {op:02X}")
    require(all(v.get("target",p) in nodes for p,v in nodes.items()),"Invalid caption branch")
    return nodes,dispatch


def block(row,commands,dispatch):
    for item,(pc,op) in zip(row.rows("instructions",len(commands)),commands):
        require(item.claim("pc",pc)==pc,"Moved caption PC")
        instruction(item,op,dispatch)
        item.finish()


def group(row,dynamic=False):
    if dynamic:
        row.bits(mode=5,last_group=1,first_group=1,all_groups=1)
    else:
        row.value("count",maximum=90,minimum=1)
    row.value("script",2)
    if dynamic:
        dispatch = row.value("spawn_mode",maximum=20)
        require(dispatch%2==0,"Bad caption spawn mode")
        row.value("argument")
    else:
        row.value("parameters",2)
    row.value("graphic")
    row.columns("pose x y",2)


def header(row):
    row.columns("groups sound")


def shot(row):
    row.value("overlay",maximum=1)
    row.value("palette")
    row.value("primary",maximum=67)
    row.value("map",maximum=3)
    row.columns("column row")
    row.value("tail",2,maximum=0)


def patch(row):
    count = row.value("count",minimum=1)
    for run in row.rows("runs",count):
        n = run.value("count",minimum=1)
        run.bits(2,tile=10,palette=3,priority=1,flip_x=1,flip_y=1)
        for target in run.rows("cells",n):
            require(target.value("offset",2)%2==0,"Unaligned caption cell")


def stamp(row):
    row.columns("normal mirrored",2)
    row.columns("columns rows")
    w,h = row.columns("pattern_width pattern_height")
    require(w and h and row.fields["columns"] and row.fields["rows"],"Invalid caption pattern")
    for tile in row.rows("pattern",w*h):
        tile.bits(2,tile=10,palette=3,priority=1,flip_x=1,flip_y=1)


def extract(image):
    def emit(name,p,n,width,schema,*readers,first=0):
        return table(image,"5L",name,p,n,width,schema,*readers,first=first)
    yield from emit("EndingCaptions",FA+0xB27F,14,8,shot,"PlayEndingCaption","LoadCaptionScene")
    nodes,dispatch = code(image)
    prototypes = {v["prototype"] for v in nodes.values() if "prototype" in v}
    pointers = {v["parameters"] for v in nodes.values() if "parameters" in v}
    starts = {v["target"] for v in nodes.values() if "target" in v}
    offsets = set()
    for name,p,count,reader in (("PrimaryCaptions",0x2FDF00,68,"LoadPrimaryCaption"),
                                ("SecondaryCaptions",0x2FDF88,16,"LoadSecondaryCaption")):
        for u in emit(name,p,count,2,columns("offset",2),reader):
            offsets.add(u.fields["offset"])
            yield u
    for off,end in zip(sorted(offsets),sorted(offsets)[1:]+[0xCA6]):
        p = GROUPS+off
        yield from emit("CaptionGroups",p,1,2,header,"LoadPrimaryCaption","LoadSecondaryCaption",first=off)
        n = image[p]
        require(off+2+n*12<=end and (end-off-2)%12==0,"Caption group bounds")
        for slot in range(off+2,end,12):
            dynamic = slot>=off+2+12*n
            if dynamic:
                require(slot in prototypes,"Unreferenced prototype")
                prototypes.remove(slot)
            reader = "SpawnPartyCaptions" if dynamic else "InitializeCaptionActor"
            u, = emit("CaptionPrototypes" if dynamic else "CaptionActors",GROUPS+slot,1,12,
                      partial(group,dynamic=dynamic),reader,"InitializeCaptionActor" if dynamic else "LoadPrimaryCaption",first=slot)
            fields = u.fields
            starts.add(fields["script"])
            if fields.get("parameters"):
                pointers.add(fields["parameters"])
            yield u
    require(not prototypes and starts<=nodes.keys(),"Missing actor or caption entry")
    # The point vector in the middle is data even though a linear sweep can consume it.
    yield from emit("CaptionScatter",FA+0x8FF3,21,4,columns("x y",2),"ScatterPartyCaptions")
    for p,z in zip(sorted(starts),sorted(starts)[1:]+[0xA4D7]):
        if p<0x8FF3<z:
            z = 0x8FF3
        items = [(i,image[FA+i]) for i in range(p,z) if i in nodes]
        rows = dict(instructions=[dict(pc=i,**nodes[i]) for i,_ in items])
        schema = partial(block,commands=items,dispatch=dispatch)
        yield Unit("CaptionScripts",p,FA+p,FA+z,rows,partial(encode,schema),
                   ("TickCaptionAnimation","TickSecondaryCaption"),"5L")
    for p in sorted(pointers):
        schema = stamp if p<0xA5F7 or p==0xA622 or 0xA6C1<=p<0xA6F9 else patch
        reader = Reader(image,FA+p,FA+0xAE09)
        values = decode(schema,reader)
        readers = ("StampCaptionMap","MirrorCaptionMap") if schema==stamp else ("PatchCaptionCells",)
        yield Unit("CaptionStamps" if schema==stamp else "CaptionPatches",p,FA+p,reader.p,values,
                   partial(encode,schema),readers,"5L")
