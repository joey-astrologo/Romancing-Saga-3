"""F8 actor script views, anchored to ActorStartHandlers and its cursor helpers."""
from pathlib import Path
import re

from ..cartridge import require
from .archive import Unit
from .background import directory
from .packing import Reader,word

TABLE = Path(__file__).resolve().parents[2]/"src/data/actor_tasks.asm"
NAMES = re.findall(r"\.DW (\w+)",TABLE.read_text().split("ActorStartHandlers:")[1])
NO_ARG = {0x1C,0x1F,0x20,0x22,*range(0x24,0x2C),0x2E,0x2F,0x30,0x32,0x33,0x3A,0x3B,0x3E,0x42,0x43,255}
WORDS = {9:"action",0x16:"sequence",0x41:"interaction"}
COORDS = {0x1A,0x21,0x23}
ARGS = {0:"delay",1:"count",3:"turn",4:"radius",5:"branch",8:"seek",10:"pace",11:"delay",
        0x15:"pose",0x19:"kind",0x2C:"count",0x2D:"dependency",0x34:"layer",0x36:"actor"}


def name(op):
    require(type(op) is int and (op==255 or 0<=op<len(NAMES) and op!=64),"Invalid task")
    return "RewindOrRelease" if op==255 else NAMES[op]


def read(s):
    p = s.p
    commands = []
    while s.p<s.end:
        offset = s.p-p
        op = s.byte()
        task = dict(offset=offset,code=op,handler=name(op))
        if op in WORDS:
            task[WORDS[op]] = s.number()
        elif op in COORDS:
            task.update(x=s.byte(),y=s.byte())
        elif op not in NO_ARG:
            task[ARGS.get(op,"parameter")] = s.byte()
        commands.append(task)
    return dict(commands=commands)


def pack(fields):
    commands = fields["commands"]
    offsets = {c["offset"] for c in commands}
    out = bytearray()
    for t in commands:
        op = t["code"]
        require(t["handler"]==name(op) and len(out)==t["offset"], "Invalid task boundary")
        out.append(op)
        if op in WORDS:
            n = t[WORDS[op]]
            require(op!=0x16 or n<640, "Bad task reference")
            out.extend(word(n))
        elif op in COORDS:
            out.extend((t["x"],t["y"]))
        elif op not in NO_ARG:
            value = t[ARGS.get(op,"parameter")]
            require(op not in (5,8) or value in offsets,"Invalid local branch")
            out.append(value)
    data = bytes(out)
    require(read(Reader(data))==fields,"Task schema")
    return data


def extract(image):
    table,starts = directory("ActorTaskIndex",image,0x380000,640,0xF80000,2,"SetActorAppearance")
    yield Unit(table.family,0,table.start,table.end,table.fields,table.encode,table.readers,"5F")
    locations = sorted(set(starts))
    require(len(NAMES)==68 and len(locations)==540 and locations[0]==0x38E105 and locations[-1]==0x38FF44,
            "Wrong task addresses")
    for p,q in zip(locations,locations[1:]+[0x38FF45]):
        fields = read(Reader(image,p,q))
        yield Unit("ActorTasks",p&65535,p,q,fields,pack,("FetchActorTask","StartActorTask"),"5F")
