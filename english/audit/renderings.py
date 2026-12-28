"""Extra instrumentation for private build archaeology, isolated imports only."""
from functools import wraps
from hashlib import sha256
from collections import defaultdict
import json
from pathlib import Path
import sys

samples=defaultdict(set)
fragments={}
labels=defaultdict(set)
categories=set("""labels text masks rows glyph tiles art strip atlas packet blocks render planar cell_data
words columns graphic graphics default_masks tile shape line layer layered encode plot bits material script names bitmap
compose card draw code reader delay hook queue header pack lettering title dispatch table title_data
strips text_strips grid grid_data run runs pattern mask letters prompt caption text_data compressor
pixels layout pair data directory digits scene letter dialog block patch entries descriptor entry
palette row start name gate routine font replace compose_text message image commands chars wait""".split())


def simple(v):
    if isinstance(v,(int,str,bool,type(None))):
        return v if type(v)!=str or len(v)<500 else None
    if isinstance(v,(list,tuple)) and len(v)<12 and all(type(x) in (int,str) for x in v):
        return tuple(v)
    return None


def signature(fn):
    @wraps(fn)
    def capture(*args,**kwargs):
        result=fn(*args,**kwargs)
        name=fn.__module__[6:]+"."+fn.__name__
        if name=="latin.compose" and args and isinstance(args[0],str):
            frame=sys._getframe(1)
            while frame and not (frame.f_globals.get("__name__") or "").startswith("tools."):
                frame=frame.f_back
            if frame:
                owner=frame.f_globals["__name__"][6:]+"."+frame.f_code.co_name
                labels[owner].add(args[0])
        pieces=(result,) if isinstance(result,(bytes,bytearray)) else result if type(result)in (tuple,list) else ()
        if 1<=len(pieces)<=32:
            for i,data in enumerate(pieces):
                if isinstance(data,(bytes,bytearray)) and 5<=len(data)<=65536:
                    key=sha256(data).hexdigest()
                    fragments[key]=bytes(data)
                    samples[key].add((name,i,tuple(map(simple,args)),tuple((k,simple(v))for k,v in sorted(kwargs.items()))))
        return result
    return capture


def save(dest):
    directory={}
    with dest.with_suffix(".dat").open("wb") as out:
        for k,data in sorted(fragments.items()):
            directory[k]=(out.tell(),len(data))
            out.write(data)
    dest.with_suffix(".json").write_text(json.dumps(dict(blobs=directory,
        calls={k:sorted(v,key=str) for k,v in samples.items()},
        labels={k:sorted(v) for k,v in labels.items()}),sort_keys=True))
    print(len(samples),"render products",len(labels),"text callers")
