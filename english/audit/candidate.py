"""Intermediate private integration test. Unported producers are diagnostic controls."""
from collections import Counter

from tools.build import toolchain
from tools.cartridge import require, sha, SIZE
from english import sections
from english.build import OUT as BUILD, audit, shared, protected
from english.layout import Layout, TOTAL, HEADERS
from .history import OUT, emit, read
from .index import products
from .plan import reserve, gaps


STAGES=("views","type","parts","banners","windows","preview","panels","art","render","bindings","commands","controls","detail","dispatch","legacy","routes","directories","inline","operand","edges")
EXTRA=("lettering_art","partials","banners","windows","preview","panels","art","render","bindings","commands","controls","detail","dispatch","legacy","routes","directories","inline","operand","edges")


def sources(stage):
    return {k:True if k=="edges" else read(sections.ROOT/f"translation/{k}.json" if k in ("render","dispatch","legacy","inline","operand") else OUT/f"collected/{k}.json") for k in ("labels","army","techniques","archives",*EXTRA[:STAGES.index(stage)])}


def link(stage):
    stock=shared()
    inventory=read(OUT/"residual.json")
    plan=read(OUT/"plan.json")
    rows=list(sections.integrated(stock,plan["metadata"],sources(stage),[],toolchain()))
    mask=bytearray(TOTAL)
    for name,p,data,kind,src in rows:
        reserve(mask,p,p+len(data))
    raw,writes,links=products()
    # Some bytes in the old EF scripts happen to agree with the new primary.
    # Keep them owned by the complete script, independent of subsequent edits.
    mirrors=[entry for entry in inventory["replicas"] if not 0x6f6000<=entry[0]<0x6f7fe0
             and not ("preview" in EXTRA[:STAGES.index(stage)] and 0x7ce400<=entry[0]<0x7ce93d)]
    pending=[]
    for a,b,fn,k,off,base in inventory["other"]:
        for p,q in gaps(mask,a,b):
            start=off+p-a
            data=raw[k][start:start+q-p]
            require(len(data)==q-p and (base,k) in writes,"Unverified compiler output")
            if "art" in EXTRA[:STAGES.index(stage)] and data==stock[p%SIZE:p%SIZE+len(data)]:
                continue
            pending.append([p,q,fn,k,start,base])
            rows.append((f"Review_{p:06X}",p,data,"control",fn))
    image,ledger=sections.compose(Layout(stock,protected()),rows,mirrors)
    totals=audit(stock,image,ledger)
    diagnostic=(BUILD/"relocation/rs3.sfc").read_bytes()
    changes=[i for i,(x,y) in enumerate(zip(image,diagnostic)) if x!=y]
    allowed=set(range(0x7f1ff7,0x7f1ffc))|{p+i for p in HEADERS for i in range(44,48)}
    require(set(changes)<=allowed and image[0x7f1ff7:0x7f1ffc]==stock[0x3f1ff7:0x3f1ffc],
            f"Unexpected differences {len(changes)} {[hex(p) for p in changes if p not in allowed][:12]}")
    folder=BUILD/"candidate"
    folder.mkdir(exist_ok=True)
    (folder/"rs3.sfc").write_bytes(image)
    emit(folder/"manifest.json",dict(sizes=totals,sha256=sha(image),ledger=ledger,deltas=changes))
    emit(OUT/"pending.json",dict(other=pending,replicas=mirrors,labels=[]))
    emit(OUT/f"after_{stage}.json",dict(other=pending,replicas=mirrors,labels=[]))
    print("Diagnostic",sha(image),len(ledger),len(changes),"differences")
    print(totals)


if __name__=="__main__":
    import sys
    link(sys.argv[1] if len(sys.argv)>1 else STAGES[-1])
