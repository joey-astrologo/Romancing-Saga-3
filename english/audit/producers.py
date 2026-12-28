"""Run inside an isolated archive of the translation project as a historical audit.

Rebuild each candidate with the prior release or its own guarded inputs.
Verify the entire result. A staged comparison can never supply the result.
"""
import hashlib
import importlib
import json
from pathlib import Path
import re
import sys
import time
import traceback


def digest(data):
    return hashlib.sha256(data).hexdigest()


def module(name):
    return importlib.import_module("tools."+name)


def compiled(n, name, base):
    mod=module(name)
    if n==25:
        return mod.build(mod.parent()),"azalea.build"
    if name=="iris":
        return module("freesia_beats").adjust(module("iris_pilot").build()),"iris_pilot.build + freesia_beats.adjust"
    if name=="anemone":
        return mod.combined(),"anemone.combined"
    if n<=62:
        return mod.build(),name+".build"
    function = {"cornflower":"targets.changes","buttercup":"moves.changes",
                "blackberry":"changes","celandine":"changes"}.get(name)
    if name=="camellia":
        functions=(module("commander").changes,)
    elif name=="cyclamen":
        functions=(mod.leonid.changes,mod.digits.changes)
    else:
        if not function:
            body=Path(mod.__file__).read_text()
            function=re.search(r"checkpoint.publish\([^,]+,[^,]+,[^,]+,\s*([\w.]+),",body)[1]
        fn=mod
        for part in function.split("."):
            fn=getattr(fn,part)
        functions=(fn,)
    edits=[row for fn in functions for row in fn(base)]
    names=[fn.__module__[6:]+"."+fn.__name__ for fn in functions]
    return module("checkpoint").compose(base, digest(base), edits), " + ".join(names)


def candidates(obj):
    if isinstance(obj,(bytes,bytearray)) and len(obj)==8388608:
        yield bytes(obj)
    elif isinstance(obj,(tuple,list)):
        for x in obj:
            yield from candidates(x)


def run(out, numbers):
    root=Path.cwd()
    inputs=set()
    calls=set()
    def record(event,args):
        if event=="open" and isinstance(args[0],str) and args[1] in ("r","rb"):
            f=Path(args[0])
            if f.is_relative_to(root/"work") or f.is_relative_to(root/"build"):
                inputs.add(str(f.relative_to(root)))
        if event=="subprocess.Popen" and str(args[0]).endswith("wla-65816"):
            calls.add(tuple(str(x) for x in args[1] if str(x).endswith(".asm")))
    sys.addaudithook(record)
    index=json.loads((out/"history.json").read_text())["releases"]
    dest=out/"producers"
    dest.mkdir(exist_ok=True)
    failures=[]
    for n in numbers:
        row=index[n]
        name=row["name"].split("-")[0].lower()
        parent=index[n-1]
        base=(root/"build/latest-build"/("RS3-English-"+parent["name"]+".sfc")).read_bytes()
        assert digest(base)==parent["sha256"]
        inputs.clear()
        calls.clear()
        begin=time.monotonic()
        try:
            result,fn=compiled(n,name,base)
            versions={digest(blob) for blob in candidates(result)}
            if row["sha256"] not in versions:
                raise ValueError("Wrong producer result "+repr(versions))
            data=dict(name=name,sha256=row["sha256"],producer=fn,inputs=sorted(inputs),
                      asm=sorted({Path(s).name for c in calls for s in c}))
            (dest/(name+".json")).write_text(json.dumps(data,indent=2)+"\n")
            print("PASS",n,name,fn,round(time.monotonic()-begin,1))
        except Exception:
            print("FAIL",n,name)
            failures.append(name)
            traceback.print_exc()
    if failures:
        raise ValueError("Producer mismatches "+str(failures))


if __name__=="__main__":
    run(Path(sys.argv[1]),list(map(int,sys.argv[2:])) or range(25,138))
