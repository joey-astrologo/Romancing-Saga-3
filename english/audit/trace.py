"""Observe the reference compilers in a private checkout. No production imports.

Collect guarded field and graphic writes, assembly inputs and call sites.
A producer may emit multiple controls. Check physical placement against
the integrated image independently before taking credit for any candidate.
"""
from functools import wraps
from hashlib import sha256
from importlib.machinery import PathFinder, SourceFileLoader
import json
from pathlib import Path
import runpy
import subprocess
import sys

DRAW=sys.argv[2]=="draw"
if DRAW:
    sys.path.insert(1,str(Path(__file__).parent))
    import renderings
    del sys.argv[2]

ROOT = Path.cwd()
DEST = Path(sys.argv[1])
UNITS = DEST/"units"
UNITS.mkdir(parents=True,exist_ok=True)
COMPILED = set()
SEEN = set()
DATA = {}
LINKS = {}
SITES = set()


def callsite():
    caller = sys._getframe(2)
    trace = []
    while caller:
        name = caller.f_globals.get("__name__", "")
        if name.startswith("tools."):
            trace.append(f"{name[6:]}.{caller.f_code.co_name}@{caller.f_lineno}")
        caller=caller.f_back
    return trace


def register(name, rows):
    if isinstance(rows,dict):
        for key in ("edits","changes","patches","parts"):
            if key in rows:
                register(name,rows[key])
        return
    if not isinstance(rows,(tuple,list)) or not rows:
        return
    found=[]
    for row in rows:
        if not (isinstance(row,(list,tuple)) and len(row) in (2,3)
                and type(row[0]) is int and 0<=row[0]<8388608
                and isinstance(row[-1],(bytes,bytearray)) and 0<len(row[-1])<=65536):
            continue
        pos,payload=row[0],bytes(row[-1])
        if pos+len(payload)>8388608:
            continue
        digest=sha256(payload).hexdigest()
        DATA[digest]=payload
        found.append((pos,digest))
    if found:
        trace=callsite()
        key=(name,tuple(trace[:2]),tuple(found))
        if key not in SEEN:
            SEEN.add(key)
            SITES.add((name,tuple(trace),tuple(found)))


def watched(fn):
    name = fn.__module__[6:]+"."+fn.__name__

    @wraps(fn)
    def observe(*args,**kwargs):
        result=fn(*args,**kwargs)
        if fn.__name__ in ("join","combine","compose","audit_spans","apply","overlay","merge","install"):
            for arg in args:
                if isinstance(arg,(list,tuple)):
                    register(name+".input",arg)
        register(name,result)
        return result
    return observe


class ImageBuffer(bytearray):
    """Observe direct file writes as well as edits returned by compilers."""

    def __setitem__(self, subscript, value):
        n=len(self)
        super().__setitem__(subscript,value)
        if n not in (4194304,8388608) or len(self)!=n:
            return
        if isinstance(subscript,slice):
            a,b,stride=subscript.indices(n)
            if stride!=1 or b<=a:
                return
        else:
            a=subscript%n
            b=a+1
        register("image.write",[(start,bytes(self[start:min(b,start+65536)]))
                                 for start in range(a,b,65536)])


class TracedLoader(SourceFileLoader):
    def exec_module(self, module):
        if not DRAW:
            module.bytearray=ImageBuffer
        super().exec_module(module)
        for key,fn in list(vars(module).items()):
            if DRAW and key in renderings.categories and hasattr(fn,"__code__") and getattr(fn,"__module__",None)==module.__name__:
                setattr(module,key,renderings.signature(fn))
            if not DRAW and key in ("edits","changes","apply","combine","merge","audit_spans","compose",
                       "overlay","join","install","layers","combined","event","compile_event",
                       "assemble","pack","replacements","patches","records","moves","layout",
                       "parts","writes","tiles","blocks","patch","inserts","rebuild"):
                if callable(fn) and getattr(fn,"__module__",None)==module.__name__ and hasattr(fn,"__code__"):
                    setattr(module,key,watched(fn))


class Tracer:
    @staticmethod
    def find_spec(name,path,target=None):
        if not name.startswith("tools."):
            return None
        spec=PathFinder.find_spec(name,path)
        if spec and isinstance(spec.loader,SourceFileLoader):
            spec.loader=TracedLoader(name,spec.origin)
        return spec


RUN=subprocess.run


def assemble(*values,**opts):
    result=RUN(*values,**opts)
    args=values[0] if values else opts.get("args")
    if not isinstance(args,(tuple,list)) or not args:
        return result
    name=Path(args[0]).name
    cwd=Path(opts.get("cwd") or ROOT)
    if name=="wla-65816":
        file=Path(args[-1])
        if not file.is_absolute():
            file=cwd/file
        if file.is_relative_to(ROOT/"asm"):
            entry=dict(source=file.name,arguments=list(map(str,args[1:-1])),trace=callsite())
            LINKS[cwd]=entry
        else:
            print("Temporary assembler source",file.name)
    if name=="wlalink" and cwd in LINKS:
        entry=LINKS.pop(cwd)
        payload=(cwd/args[-1]).read_bytes()
        key=sha256(payload).hexdigest()
        DATA[key]=payload
        entry.update(digest=key,size=len(payload))
        COMPILED.add(json.dumps(entry,sort_keys=True))
    return result


def save(dest):
    with (dest.with_suffix(".dat")).open("wb") as stream:
        bank={}
        for k,raw in sorted(DATA.items()):
            bank[k]=(stream.tell(),len(raw))
            stream.write(raw)
    dest.with_suffix(".json").write_text(json.dumps(dict(links=[json.loads(x) for x in sorted(COMPILED)],
                                                          sites=sorted(SITES),blobs=bank),sort_keys=True))
    print("Recorded",len(COMPILED),"assembly calls",len(SITES),"write groups",len(DATA),"distinct products")


if __name__=="__main__":
    mode=sys.argv[2]
    sys.meta_path.insert(0,Tracer())
    subprocess.run=assemble
    try:
        script=Path(__file__).with_name(mode+".py")
        sys.argv=[str(script),str(DEST),*sys.argv[3:]]
        runpy.run_path(str(script),run_name="__main__",init_globals={"record_product":register})
    finally:
        dest=mode+"-"+"-".join(sys.argv[2:4])
        if DRAW:
            renderings.save(UNITS/("draw-"+dest))
        else:
            save(UNITS/dest)
