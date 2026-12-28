"""C0:3C95..4807 descriptors, alias-preserving exits and map dependencies."""
from collections import defaultdict
from functools import partial

from ..cartridge import BASE, require
from .. import field_maps
from .archive import Unit
from .colors import field_rows
from .packing import Reader
from .records import decode, encode

LAYERS = ("third","secondary","primary","cells")
BOUNDS = "west north east south"


def gate(row):
    row.value("flag")
    row.bits(maximum=4,minimum=4)


def action(row, key):
    with row.child(key) as a:
        opcode = a.value("command")
        a.value("argument")
    return opcode


def source(row, name):
    v = row.value(name,3)
    require(v>>16 in (0xD7,0xF0,0xF1,0xF2,0xF3,0xF4), "Bad map source")


def actor(row):
    mask = row.value("mask",maximum=127)
    if mask&32:
        gate(row)
    if mask&16:
        row.columns("x y")
        row.bits(layer=2,attributes=2,pace=2,facing=2)
    if mask&8:
        row.value("kind")
    if mask&4:
        # The loader swaps this word before queueing the action.
        row.value("interaction",-2)
    if mask&2:
        row.bits(-2,sequence=8,state=8)


def descriptor(row):
    layout = row.value("layout",minimum=128)
    source(row,"primary")
    if layout&64:
        source(row,"secondary")
    if layout&32:
        source(row,"third")
    source(row,"cells")
    row.columns("pages palettes")
    if layout&32:
        row.value("bg3_page",minimum=224,maximum=231)
        row.value("bg3_palette",maximum=31)
    row.value("blocks",maximum=63)
    row.columns(BOUNDS+" place options")
    f,s = row.columns("features sections")
    extra = row.value("extra",2) if f&1 else 0
    if f&2:
        for r in row.rows("animations",row.value("animation_count")):
            r.columns("stamp type cue on_frame")
    if s&128:
        for r in row.rows("actors",stop=255):
            actor(r)
    if s&64:
        count,_,_ = row.columns("chest_count chest_stage chest_sound")
        for r in row.rows("chests",count):
            special = r.value("tag")&12==8
            if not special:
                r.value("content")
            r.columns("index x y")
            if special:
                r.value("interaction",-2)
    if s&32:
        row.bits(gate_height=4,gate_width=4)
        row.columns("gate_x gate_y gate_parameter gate_index")
    if s&16:
        if row.value("main_layers")&32:
            with row.child("color_gate") as r:
                gate(r)
        row.columns("sub_layers color_window color_math fixed_color")
    if s&8:
        for r in row.rows("alternate_bounds",row.value("bounds_count")):
            gate(r)
            r.columns(BOUNDS)
    if s&4:
        n = row.bits(job_count=7,setup_only=1)&127
        for r in row.rows("jobs",n):
            if r.bits(2,base=10,job=6)>>10==63:
                r.value("extended_job",maximum=103)
    if s&2:
        action(row,"cancel")
    if f&128:
        row.columns("scroll_two scroll_three")
    if f&64:
        for edge in ("north","south","west","east"):
            action(row,"edge_"+edge)
    if f&32:
        row.value("sound")
        if not s&1:
            row.columns("sound_alternate sound_flags")
    if f&16:
        flags = row.value("overlay_flags")
        for bit,layer in enumerate(LAYERS,4):
            if flags&(1<<bit):
                count = row.value(layer+"_count")
                for r in row.rows(layer+"_patches",count&127):
                    if not count&128:
                        gate(r)
                    source(r,"source")
    if f&8:
        row.columns("tile_action tile_parameter_a tile_parameter_b")
    if extra&0x4000:
        row.value("redirect")
    if extra&0x8000:
        row.columns("band_window band_math")
        for r in row.rows("bands",stop=0):
            r.value("height",minimum=1)
            r.value("color")
    if f&4:
        action(row,"default_action")
    if extra&0x2000:
        for r in row.rows("overrides",row.value("override_count")):
            gate(r)
            if r.bits(index=6,edge=1,replace=1)&128:
                action(r,"replacement")
    if extra&0x1000:
        row.bits(trigger_base=4,trigger_span=3,trigger_random=1)
        row.value("trigger_word",-2)
    if extra&0x0800:
        row.value("group_mode")
        for r in row.rows("groups",stop=254):
            if r.value("x")!=255:
                r.value("y")
                r.value("word",2)
    for r in row.rows("actions",stop=255):
        r.value("command",maximum=254)
        r.value("argument")


def exit_record(row):
    row.bits(facing=2,load_selector=1,option=1,arrival=2,reposition=1,high=1)
    word = row.bits(2,destination=10,selector=6)
    require(word&1023<896, "Map number out of range")
    row.columns("x y")


def sources(fields):
    for layer in LAYERS:
        if layer in fields:
            yield layer,fields[layer]-BASE,False
        for patch in fields.get(layer+"_patches",[]):
            yield layer,patch["source"]-BASE,True


def pack(fields, original):
    require(fields["ids"]==original["ids"],"Map aliases changed")
    data = fields["map"]
    before = original["map"]
    require(list(sources(data))==list(sources(before)), "Unsafe map relocation")
    for k in ("layout","features","sections","extra","palettes","blocks","job_count","overlay_flags"):
        require(data.get(k)==before.get(k),f"Unsafe map change to {k}")
    require(fields.keys()==original.keys() and len(fields["exits"])==len(original["exits"]), "Map extent")
    for i,cmd in enumerate(data["actions"]):
        if cmd["command"]==16 and cmd["argument"]>=len(fields["exits"]):
            require(i<len(before["actions"]) and before["actions"][i]==cmd,"New out-of-range exit")
    prefix = encode(descriptor,data)
    require(len(prefix)==fields["prefix_bytes"]==original["prefix_bytes"], "Map continuation moved")
    return prefix+b"".join(encode(exit_record,x) for x in fields["exits"])


def extract(image):
    info = field_maps.survey(image)
    ids = defaultdict(list)
    for i,start in enumerate(info["words"]):
        ids[start].append(i)
    offsets = sorted(ids)+[0xE105]
    for a,b in zip(offsets,offsets[1:]):
        p,end = 0x380000+a,0x380000+b
        if a in (0xB622,0xB687):
            require(image[end-1]==255, "Missing interrecord FF")
            end -= 1
        stream = Reader(image,p,end)
        fields = decode(descriptor,stream)
        n = stream.p-p
        old = info["records"][a]
        require(n==old["continuation"] and [x["command"]+256*x["argument"] for x in fields["actions"]]
                ==old["actions"], "Independent map cursor disagreement")
        color = 0x3CF400+7*fields["palettes"]
        field_rows(fields["layout"]&3,dict(indices=list(image[color:color+7])))
        records = []
        while stream.p<end:
            records.append(decode(exit_record,stream))
        data = dict(ids=ids[a],map=fields,prefix_bytes=n,exits=records)
        yield Unit("Maps",a,p,end,data,partial(pack,original=data),
                   ("LoadFieldMap","ReadMapSources","ReadMapActorList","QueueMapExit"),"5F")
