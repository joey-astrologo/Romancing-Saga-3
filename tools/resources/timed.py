"""FF:A79F timed field tile, palette and scanline jobs."""
from collections import defaultdict
from functools import partial

from ..cartridge import require
from .archive import Unit
from .packing import Reader

MODES = ("tiles","palette","cycle","channels")


def parse(stream):
    tag = stream.byte()
    if tag>=0xF6:
        return dict(line=tag)
    mode = MODES[tag>>6]
    indices = list(stream.take(tag&63))
    frames = []
    while True:
        delay = stream.byte()
        if delay==255:
            break
        frame = dict(delay=delay)
        if mode!="cycle":
            arg = stream.byte()
            if mode=="channels" and arg in (128,254):
                frame["cue" if arg==254 else "reload"] = stream.byte()
                if arg==128:
                    frame["reserved"] = stream.byte()
            else:
                frame["argument"] = arg
        frames.append(frame)
    return dict(mode=mode,indices=indices,frames=frames)


def pack(fields):
    if "line" in fields:
        require(246<=fields["line"]<=255, "Line effect range")
        return bytes([fields["line"]])
    mode,indices = fields["mode"],fields["indices"]
    require(mode in MODES and fields["frames"] and len(indices)<(54 if mode=="channels" else 64) and
            (len(indices)==0)==(mode=="palette"), "Invalid timed program")
    require(all(0<=k<(256 if mode=="tiles" else 16) for k in indices), "Invalid job index")
    out = bytearray([MODES.index(mode)*64+len(indices),*indices])
    for frame in fields["frames"]:
        delay = frame["delay"]
        require(type(delay) is int and 0<delay<255, "Invalid delay")
        out.append(delay)
        if mode=="cycle":
            require(len(frame)==1, "Unexpected cycle operand")
        elif mode=="channels" and ("cue" in frame or "reload" in frame):
            require(len(frame)==(2 if "cue" in frame else 3), "Unexpected cue operand")
            out.extend((254,frame["cue"]) if "cue" in frame else (128,frame["reload"],frame["reserved"]))
        else:
            arg = frame["argument"]
            require(len(frame)==2 and (mode!="tiles" or arg<len(indices)) and
                    (mode!="channels" or arg not in (128,254)), "Invalid timed operand")
            out.append(arg)
    return bytes(out)+b"\xff"


def encode(fields, original):
    # Only timing changes are certified independently of the invoking map.
    data = pack(fields)
    if "line" not in original and not any("cue" in f for f in original["frames"]):
        fields = dict(fields,frames=[dict(f,delay=g["delay"])
                                    for f,g in zip(fields["frames"],original["frames"])])
    require(fields==original, "Unsafe job binding or operand")
    return data


def extract(image):
    refs = defaultdict(list)
    pointers,handlers = Reader(image,0x3FA6CF), Reader(image,0x3FA5FF)
    for i in range(104):
        refs[0x3F0000+pointers.number()].append(dict(id=i,handler=handlers.number()))
    addresses = sorted(refs)+[0x3FB1CF]
    require(len(refs)==103 and addresses[0]==0x3FA79F, "Invalid timed directory")
    for p,q in zip(addresses,addresses[1:]):
        s = Reader(image,p,q)
        fields = dict(parse(s),bindings=refs[p])
        require(s.p==q and all((r["handler"]==0)==("line" in fields) for r in refs[p]), "Timed job extent")
        yield Unit("TimedJobs",refs[p][0]["id"],p,q,fields,partial(encode,original=fields),
                   ("ClassifyTimedJob","LoadTimedJobs"),"5E")
