"""Reconcile 5N residuals with reclassified products and the remaining reader evidence."""
from collections import Counter, defaultdict
import json
from .census import ROOT, listing, offset, read, split
from .native import addr, word
from ..cartridge import fixture, require, sha
from ..resources.accounting import candidates

# Ordered bus address and size lines from the 5N dispositions. No Git or prior build required.
ORIGINAL = "135a77923b3f969d9ce9693fd7e2c811c7edae8da59c7f5520fd20cb25da36c3"
CHANGES = {0xD0C21:(1088,"replica"),0x19C400:(0x16A0,"resource"),
           0x2BF0D5:(1,"resource"),0x3E38D0:(91,"resource")}


def baseline(gaps):
    previous = dict(gaps)
    for p,n in [(0xD0C21,1088),(0x19C400,7168),(0x2BF0D5,1),(0x3E38CF,92)]:
        if p==0x19C400:
            require(previous.pop(0x19DAA0,None)==1376,"Missing atlas tail")
        elif p==0x3E38CF:
            require(previous.pop(p,None)==1,"Lost skipped art byte")
        require(p not in previous,"Residual double credit")
        previous[p]=n
    receipt = "".join(f"{addr(p)} {n}\n" for p,n in sorted(previous.items()))
    require(len(previous)==509 and sum(previous.values())==633784 and sha(receipt.encode())==ORIGINAL,
            "Unreconciled change from 5N residuals")
    return previous


def dma_candidates(image,pc):
    """Locate split 16-bit source and 8-bit bank immediates within a setup block.

    Only a lead. The nearest literal may be from another transfer or a path
    that never reaches the channel enable. Indirect source construction is separate.
    """
    for p,n in pc.items():
        if n!=3 or image[p]!=169 or image[p+3]!=143 or word(image,p+4)&0xFF8F!=0x4302:
            continue
        for q in range(max(0,p-30),p+36):
            if pc.get(q)==2 and image[q]==169 and image[q+1]>=192 and image[q+2]==143 and \
                    word(image,q+3)==word(image,p+4)+2:
                yield (image[q+1]-192)*65536+word(image,p+1),addr(p),addr(q)


def witnesses(p,n):
    # Intersections with known *logical* views, independent of physical producer.
    for a,b,label in ((0x3DEE00,0x3DF080,"new-game copy"),
                      (0x3AB225,0x3AB226,"army digit fallback"),
                      (0x2DC240,0x2DC6C0,"forced strip selections"),
                      (0x3E38D0,0x3E39A5,"menu category comparisons and count")):
        i,j = max(a,p),min(b,p+n)
        if i<j:
            step = 2 if label=="forced strip selections" else 1
            yield dict(first=addr(i),count=len(range(i,j,step)),stride=step,reason=label)


def check(root,output,image):
    parts = list(split(read(root/"analysis/ownership.json")))
    spans = {a:(b-a,r) for a,b,r in parts}
    for p,(n,kind) in CHANGES.items():
        size,row = spans[p]
        require(size==n and row["kind"]==kind,f"Incorrect promotion at {addr(p)}")
    original = baseline({p:n for p,(n,r) in spans.items() if r["kind"]=="opaque"})
    pc = {p:n for src in sorted({r["source"] for a,b,r in parts if r["kind"]=="cpu"})
          for p,n,_,_ in listing((output/src).with_suffix(".lst"),image)}
    lhs = read(output/"resources/inventory.json")
    refs = read(output/"resources/references.json")
    gaps = read(output/"integration/gaps.json")
    dispositions = read(root/"analysis/dispositions.json")
    products = read(output/"resource-report.json")
    rules = dispositions["rules"]
    require(len(gaps)==len(dispositions["intervals"])==len(lhs["gaps"]),"Residual census drift")
    candidates(image)
    dma = list(dma_candidates(image,pc))
    hits = defaultdict(list)
    for p,a,b in dma:
        hits[p].append([a,b])
    require(["C50453","C50463"] in hits[0x19C400] and ["EBF0AC","EBF0C8"] in hits[0x2BF0D5],
            "Lost immediate DMA sources")
    pages = sorted((offset(r["at"]),r["size"]) for k,r in products["records"].items()
                   if k.startswith("FieldPages/") and 0xD1061<=offset(r["at"])<0xD14A1)
    require(pages==[(0xD1061+68*i,68) for i in range(16)],"Replica source lost its plane boundaries")
    details = {}
    totals = defaultdict(Counter)
    for old,inv,g in zip(dispositions["intervals"],lhs["gaps"],gaps):
        at,n,rule,*dependency = old
        p = offset(at)
        row = spans[p]
        raw = image[p:p+n]
        require(row[1]["kind"]=="opaque" and inv["start"]==addr(p)==g["start"] and
                inv["size"]==row[0]==n==g["size"] and sha(raw)==inv["digest"],f"Stale evidence {at}")
        require(not g["observed"] and not g["destinations"] and
                (rule=="audio" or not g["long_shapes"]) and
                not any(x["long_entry"] for x in g["long_shapes"]),f"Investigate possible code at {at}")
        status = rules[rule]["status"]
        totals[status].update(intervals=1,stored=n)
        observed_dma = []
        for transfer in lhs["julian_dma"]:
            if not transfer["rom"]:
                continue
            start = offset(transfer["rom"])
            length = 1 if transfer["fixed"] else transfer["size"]
            if start<p+n and p<start+length:
                observed_dma.append(transfer["pc_after"])
        bases = {q:sites for q,sites in refs["bases"].items() if p<=offset(q)<p+n}
        literal = [pair for q,pair in hits.items() if p<=q<p+n]
        require(not literal and not observed_dma,f"Review additional DMA at {at}")
        details[at] = dict(size=n,status=status,rule=rule,dependency=dependency,
                           bytes_distinct=len(set(raw)),repeat=inv["repeated"],bases=bases,
                           long_shapes=len(g["long_shapes"]),directories=inv["candidates"],
                           partial=list(witnesses(p,n)),next=rules[rule]["next"])
    issues = read(root/"analysis/resource-issues.json")
    decisions = read(root/"analysis/resource-review.json")
    require(len(issues)==len(decisions)==14 and set(decisions)=={x["at"] for x in issues},
            "Missing cross-resource review")
    for q in decisions.values():
        require(q["state"] in ("bounded","resolved","open") and len(q["evidence"])>40 and
                (q["state"]=="resolved" or q["next"]), "Missing issue evidence")
    changed = {addr(p):dict(size=n,kind=k,name=spans[p][1]["name"],dma=hits.get(p,[]))
               for p,(n,k) in CHANGES.items()}
    result = dict(remaining=details,counts=totals,original=len(original),changes=changed,
                  issues=decisions,states=Counter(q["state"] for q in decisions.values()))
    (output/"phase6/residual.json").write_text(json.dumps(result,sort_keys=True,indent=2)+"\n")
    print("PASS independent review of 509 original intervals",dict(result["states"]))


if __name__=="__main__":
    check(ROOT,ROOT/"build",fixture())
