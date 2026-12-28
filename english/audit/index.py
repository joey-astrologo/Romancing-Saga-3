"""Join historical builds, source dependencies, placements and Japanese owners."""
import ast
from collections import Counter, defaultdict
import re

from .history import ROOT, REFERENCE, OUT, BB, emit, read, sha, require, fixture

CAPTURES=("early-","bridge-opening","middle-","bridge-","producers-","branches-")


def files():
    sources={}
    for ext in ("tools/*.py","asm/*.asm","tests/**/*.py","tests/**/*.lua","docs/*.md"):
        for f in sorted(REFERENCE.glob(ext)):
            text=f.read_text()
            row=dict(hash=sha(f.read_bytes()))
            if f.suffix==".py":
                tree=ast.parse(text)
                row.update(summary=(ast.get_docstring(tree) or "").split("\n")[0],
                           imports=sorted({alias.name if node.module in (None,"tools") else node.module
                                           for node in ast.walk(tree) if isinstance(node,ast.ImportFrom)
                                           and (node.level or (node.module or "").startswith("tools"))
                                           for alias in node.names}),
                           functions={a.name:a.lineno for a in tree.body
                                      if isinstance(a,(ast.FunctionDef,ast.ClassDef))})
            elif f.suffix==".md":
                row.update(summary=text.splitlines()[0],links=re.findall(r'\]\(([^) ]+)\)',text))
            else:
                row.update(summary=text.split("\n",1)[0])
            sources[str(f.relative_to(REFERENCE))]=row
    return sources


def products():
    records=defaultdict(set)
    calls=defaultdict(list)
    products={}
    for name in CAPTURES:
        path=OUT/"units"/name
        data=read(path.with_suffix(".json"))
        raw=path.with_suffix(".dat").read_bytes()
        for key,(pos,n) in data["blobs"].items():
            chunk=raw[pos:pos+n]
            require(sha(chunk)==key and len(chunk)==n,"Bad trace product")
            products[key]=chunk
        for group,stack,edits in data["sites"]:
            for pos,key in edits:
                records[pos,key].add((group,tuple(stack[:3])))
        for link in data["links"]:
            calls[link["digest"]].append(link)
    return products,records,calls


def releases():
    stages=read(OUT/"history.json")["releases"]
    old=read(OUT/"early.json")
    for i,row in enumerate(stages):
        key=row["sha256"]
        if i<25:
            hits=old[key]
            row["stack"]=[item["stack"] for item in hits]
            row["producer"]=next(".".join(site[:2]) for hit in hits for site in hit["stack"]
                                 if site[0] not in ("roster","relocation") or site[1]=="build")
        else:
            job=read(OUT/"producers"/(row["name"].split("-")[0].lower()+".json"))
            require(job["sha256"]==key,"Wrong staged producer")
            row.update({k:job[k] for k in ("producer","inputs","asm")})
    return stages


def compare(cart,jp,parts):
    """Find corresponding captures, without treating coincidental matches as proof."""
    raw,writes,links=parts
    coverage=bytearray(len(cart))
    exact=bytearray(len(cart))
    mappings=[]
    for (pos,digest),origin in sorted(writes.items()):
        data=raw[digest]
        for p in (pos,pos+len(jp)) if pos+len(data)<=len(jp) else (pos,):
            full=cart[p:p+len(data)]==data
            if full:
                exact[p:p+len(data)]=b'\1'*len(data)
            for i,v in enumerate(data,p):
                if v==cart[i]:
                    coverage[i]=1
            mappings.append(dict(start=p,end=p+len(data),product=digest,mirror=p!=pos,
                                 exact=full,sites=sorted(origin),assembly=digest in links))
    missing=[]
    report={}
    for name,start in (("original",0),("expansion",len(jp))):
        counts=Counter()
        for p,v in enumerate(jp,start):
            if cart[p]==v:
                continue
            if exact[p]:
                counts["whole"]+=1
            elif coverage[p]:
                counts["partial"]+=1
            else:
                counts["missing"]+=1
                if missing and missing[-1][1]==p:
                    missing[-1][1]+=1
                else:
                    missing.append([p,p+1])
        report[name]=dict(counts)
    return dict(placements=mappings,units=links,unmatched=missing,counts=report)


def cohort(index):
    """These are audit queues. One release may contribute to several systems."""
    for stop,label in ((25,"early mixed"),(26,"expansion and renderer"),(63,"field and interface"),
                       (65,"menus"),(72,"battle"),(86,"army"),(92,"business"),
                       (98,"graphics and special"),(134,"field and ending"),(138,"cross-system review")):
        if index<stop:
            return label
    raise ValueError("Unclassified stage")


def inventory(stages,tree):
    ranges=read(OUT/"history.json")["ranges"]
    for index,row in enumerate(stages):
        name=row["name"].split("-")[0].lower()
        fn=row["producer"].split(".")[0]
        source=next(f"tools/{s}.py" for s in (name,fn) if f"tools/{s}.py" in tree)
        row.update(cohort=cohort(index),purpose=tree[source]["summary"] or row["producer"],
                   source=source,verification="stage and IPS",installed=False)
    review=[]
    for row in ranges:
        ids=sorted({t-1 for a,b,t in row["runs"]})
        risk=row["rule"] or row["kind"]
        if row["mirror"]:
            risk="expanded alias" if row["start"]&0x8000 else "expanded"
            if any(a>=0x7e0000 and not a&0x8000 for a,b,t in row["runs"]):
                risk="WRAM shadow"
        review.append(dict(owner=row["owner"],source=row["source"],start=row["start"],end=row["end"],
                           touched=row["changed"],transitions=ids,risk=risk,
                           queues=sorted({stages[i]["cohort"] for i in ids})))
    return review


def audit():
    stages=releases()
    tree=files()
    jp=fixture()
    bb=(REFERENCE/"build/latest-build/RS3-English-Blackberry-ExHiROM.sfc").read_bytes()
    require(sha(bb)==BB and len(stages)==138,"Wrong release")
    parts=products()
    # Direct table writers include struct.pack_into, invisible to the slice observer.
    from english.events import directory
    field=read(OUT/"collected/field.json")
    data=directory((int(i),a,b) for i,(a,b) in field["spans"].items()
                   if i not in field["redirected"] and i not in field["speakers"])
    require(bb[0x410000:0x410000+len(data)]==data,"Direct event selector")
    parts[0][sha(data)]=data
    parts[1][0x410000,sha(data)].add(("event_direct.table",("english.events.directory",)))
    report=compare(bb,jp,parts)
    require(not report["unmatched"],"Unattributed changed bytes")
    report.update(branches=read(OUT/"branches.json"),owners=inventory(stages,tree),review=read(ROOT/"translation/review.json"),
                  sources=tree,stages=stages,opening=read(OUT/"bridge-opening.json"),
                  middle=[read(p) for p in sorted((OUT/"middle").glob("*.json"))],
                  late=read(OUT/"bridge-late.json"))
    require(len(report["middle"])==26 and len(report["late"])==26 and len(report["opening"])==11,
            "Intermediate evidence missing")
    emit(OUT/"migration.json",report)
    print("Inventory",len(stages),"producers",len(tree),"sources",len(parts[2]),"linked outputs")
    print("Byte leads only",report["counts"])


if __name__=="__main__":
    audit()
