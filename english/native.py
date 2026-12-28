"""Link source modules and extract their named placements.

WLA -b starts at the first emitted address. A source with several .ORG
regions can have unrelated physical destinations. Its link output gaps
and superseded instructions are never implicitly installed.
"""
from tools.cartridge import require, sha
from .assembler import compile_unit
from .build import ROOT, OUT, read

MODULES=ROOT/"english/asm/modules"


def original(recipe,tools,cache=OUT/"objects"):
    seen=set()
    for unit in recipe:
        name=unit["file"]
        flags=[f for define in unit["define"] for f in ("-D",define)]
        data,meta=compile_unit(MODULES/name,flags,tools,cache)
        require(len(data)==unit["size"] and meta["origin"]==unit["origin"],
                f"Reconcile moved labels in {name}")
        for pc,offset,size in unit["placements"]:
            require(pc not in seen and 0<=offset<offset+size<=len(data),"Module placement")
            seen.add(pc)
            yield f"{name[:-4]}_{pc:06X}",pc,data[offset:offset+size],"assembly",name


def coalesce(originals,replacements):
    """Give a consolidated routine all of its old inline fragments.

    A replacement names the complete extent. Never clip a partial overlap,
    silently discard independent hooks or allow one replacement to hide another.
    """
    from bisect import bisect_right
    revised=sorted(replacements,key=lambda r:r[1])
    starts=[r[1] for r in revised]
    for name,p,data,kind,src in originals:
        index=bisect_right(starts,p)-1
        if index>=0:
            _,start,buf,*_=revised[index]
            if start+len(buf)>p:
                require(p+len(data)<=start+len(buf),f"Partial replacement of {name}")
                continue
        yield name,p,data,kind,src
    yield from revised
