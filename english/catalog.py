"""Sealed private source import, separate text overrides and deterministic compilation."""
import argparse
from collections import Counter
from pathlib import Path
import shutil
import tempfile

from tools.cartridge import require, sha
from tools.events.symbolic import resolve
from .build import ROOT, OUT, encoded, read, shared
from .bold import Font, ITEMS
from .events import Engine

BASE = ROOT/"private/english"
CATALOG = BASE/"catalog"
EDITS = BASE/"edits.json"
DIGEST = "7289563b503e23958121c1afb11732c4f0153205a1f1cf92c2cde7d3a2dbd533"


def fingerprint(folder):
    files = {str(f.relative_to(folder)):sha(f.read_bytes()) for f in folder.rglob("*.json")}
    digest = sha(encoded(files))
    require(len(files)==1285 and digest==DIGEST, f"Private catalog mismatch {digest}")
    return digest


def install():
    source = ROOT/"build/phase7/import"
    fingerprint(source)
    if CATALOG.exists():
        fingerprint(CATALOG)
        return
    BASE.mkdir(parents=True,exist_ok=True)
    with tempfile.TemporaryDirectory(dir=BASE) as tmp:
        target=Path(tmp)/"catalog"
        shutil.copytree(source,target)
        fingerprint(target)
        target.rename(CATALOG)


def variants(slot,items,event):
    if slot in ITEMS:
        for bare,article in items:
            yield {"item":bare,"item_lower":article,"item_capitalized":article[0].upper()+article[1:]}[slot]
    elif slot=="quantity":
        cap=255 if 0xb1f<=event<=0xb2b else 65535
        yield from map(str,sorted({0,cap,*[v for i in range(5) for v in (10**i-1,10**i) if v<=cap]}))
    else:
        yield from ("I","Luna","JulianA","Monika","WWWWWWWW")


def template_width(font,row,items,event):
    _,_,n,slot,text=row
    token="{"+slot+"}"
    require(text.count(token)==1,"Missing substitution")
    widths=[]
    for sample in variants(slot,items,event):
        value=text.replace(token,sample)
        font.encode(value)
        # The mask has a one-pixel halo. The stored live guard measures foreground.
        pen=1
        right=0
        for c in value:
            right=max(right,max((pen+x for x,y in font.ink[c]),default=0))
            pen+=font.width[c]
        widths.append(right)
    require(widths and max(widths)<=16*n, f"Substitution clips in {event:03X} at {row[0]}")
    return len(widths),max(widths)


def changes(entries):
    result={}
    for entry in entries:
        require(set(entry)=={"event","offset","before","after","reason","evidence"} and
                all(type(entry[k]) is str and entry[k].strip() for k in entry if k!="offset") and
                type(entry["offset"]) is int and entry["offset"]>=0 and entry["before"]!=entry["after"],
                "Invalid editorial record")
        resolve("Event_"+entry["event"])
        key=entry["event"],entry["offset"]
        require(key not in result,"Duplicate editorial ID")
        result[key]=entry
    return result


def overrides():
    return read(EDITS) if EDITS.is_file() else []


class Catalog:
    def __init__(self,stock,folder=CATALOG):
        self.digest=fingerprint(folder)
        self.folder=folder
        self.index=read(folder/"field.json")
        self.bindings=read(folder/"associations.json")
        self.terms=read(folder/"terms.json")
        self.items=read(folder/"items.json")
        self.font=Font(read(folder/"bold.json"))
        self.engine=Engine(stock,self.font)
        require(len(self.index)==1280 and len(self.items)==255 and
                len({(r["category"],r["slot"]) for r in self.terms})==len(self.terms)==1943,
                "Missing records")
        require(len(self.bindings)==3022 and all(str(r["line"])==k and r["bindings"] and
                all(0<=i<3072 for i in r["bindings"]) for k,r in self.bindings.items()),
                "Missing translation binding")

    def entry(self,label):
        require(label in self.index,"Unknown event "+label)
        return read(self.folder/"events"/(label+".json"))

    def compile(self,edits,labels=None):
        numbers=Counter()
        pending=changes(edits)
        result={}
        for label in self.index if labels is None else labels:
            entry=self.entry(label)
            info=self.index[label]
            require(entry["id"]=="Event_"+label and
                    all(entry[k]==info[k] for k in ("start","mode","length")),"Script identity")
            edited=False
            for row in entry["body"]:
                edit=pending.pop((label,row[0]),None)
                if edit:
                    require(row[1] in ("line","template") and edit["before"]==row[-1],
                            "Unknown or changed source wording")
                    row[-1]=edit["after"]
                    edited=True
                if row[1]=="template":
                    count,_=template_width(self.font,row,self.items,int(label,16))
                    numbers["samples"]+=count
            data,marks,counts=self.engine.compile(entry)
            require(marks==info["marks"], f"Changed marker positions in {label}")
            require(edited or sha(data)==info["sha256"], f"Recompile mismatch in {label}")
            numbers.update(counts)
            numbers.update(scripts=1,bytes=len(data),marks=len(marks))
            result[label]=(entry["start"],data,marks)
        require(not pending,"Missing edit target")
        return result,numbers

    def search(self,query):
        lower=query.casefold()
        for label,info in self.index.items():
            for row in self.entry(label)["body"]:
                if row[1] in ("line","template","cell") and lower in row[-1].casefold():
                    yield label,row[0],row[-1],info["lines"]
        for key,record in self.bindings.items():
            if any(lower in (record[k] or "").casefold() for k in ("ja","en")):
                yield "record",key,[f"{i:03X}" for i in record["bindings"]],record["en"]
        for r in self.terms:
            if any(lower in (r[k] or "").casefold() for k in ("archive_en","decoded","unity_en")):
                yield r["category"],r["slot"],r["decoded"],r["archive_en"],r["unity_en"]


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("action",choices=["install","check","show","search","compare"])
    parser.add_argument("arg",nargs="?")
    args=parser.parse_args()
    if args.action=="install":
        install()
    catalog=Catalog(shared())
    if args.action=="show":
        print((catalog.folder/"events"/(args.arg.upper()+".json")).read_text()
              if args.arg.upper() in catalog.index else catalog.bindings[str(int(args.arg))])
    elif args.action=="search":
        require(args.arg,"Specify text")
        for row in catalog.search(args.arg):
            print(*row)
    else:
        edits=overrides()
        result,counts=catalog.compile(edits)
        require(counts["marks"]==68513 and counts["scripts"]==1280,"Catalog totals")
        for edit in edits:
            if args.action=="compare":
                print(edit)
        OUT.mkdir(exist_ok=True,parents=True)
        (OUT/"catalog.json").write_bytes(encoded(dict(source=catalog.digest,counts=counts,
            edits=sha(encoded(edits)),products={k:sha(raw) for k,(_,raw,_) in result.items()})))
        print(catalog.digest,counts["scripts"],"scripts",counts["bytes"],"bytes",counts["samples"],
              "substitution cases",len(edits),"edits")


if __name__=="__main__":
    main()
