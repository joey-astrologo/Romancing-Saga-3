"""Record the actual audited intermediate results of the 4 MiB translation compilers."""
from collections import defaultdict
import hashlib
import json
from pathlib import Path
import sys
from tools import juniper_preview, relocation, sycamore_events


def run(out):
    targets=json.loads((out/"history.json").read_text())["releases"][:25]
    names={row["sha256"]:row["name"] for row in targets}
    trace=defaultdict(list)
    saved=relocation.audit_spans

    def audited(rom, image, *args, **kwargs):
        result=saved(rom,image,*args,**kwargs)
        frame=sys._getframe(1)
        stack=[]
        while frame:
            if not frame.f_globals.get('__name__','').startswith('tools.'):
                frame=frame.f_back
                continue
            stack.append([Path(frame.f_code.co_filename).stem,frame.f_code.co_name,frame.f_lineno])
            frame=frame.f_back
        key=result["sha256"]
        trace[key].append(dict(source=hashlib.sha256(rom).hexdigest(),
                               stack=stack,spans=result["spans"]))
        if key in names:
            print(names[key],stack[:3])
        return result

    relocation.audit_spans=audited
    try:
        rowan,prior,trial=juniper_preview.builds()
        standard=trial[1]
        assert hashlib.sha256(standard).hexdigest()==targets[-2]["sha256"]
        successor=sycamore_events.apply(standard)
        key=hashlib.sha256(successor).hexdigest()
        assert key==targets[-1]["sha256"]
        trace[key].append(dict(source=targets[-2]["sha256"],stack=[["sycamore_events","apply",48]],
                               spans=[dict(offset=f"{p:06X}",size=len(data))
                                      for p,data in sycamore_events.edits(standard)]))
    finally:
        relocation.audit_spans=saved
    (out/"early.json").write_text(json.dumps(trace,sort_keys=True)+"\n")
    print("Missing staged results", [v for k,v in names.items() if k not in trace])


if __name__=="__main__":
    run(Path(sys.argv[1]))
