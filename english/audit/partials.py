"""Recover default name slices and explicit storage boundaries."""
from collections import defaultdict,Counter

from tools.cartridge import require
from english.bold import Font
from english.lettering import paint
from english.build import OUT as BUILD
from .history import OUT,read,emit
from .index import products,CAPTURES


def draws(font):
    labels=set()
    for name in CAPTURES:
        groups=read(OUT/"units"/f"draw-{name}.json")["labels"]
        labels.update(groups.get("name_window.default_masks",[]))
    sources=defaultdict(list)
    for text in sorted(labels):
        if not text.strip() or not all(c in font.ink for c in text):
            continue
        width=((font.size(text)+15)//16)*16
        try:
            data=paint(font,"name",width,0,text)
        except ValueError:
            continue
        for i in range(0,len(data),64):
            if any(data[i:i+64]):
                sources[data[i:i+64]].append((text,i//64,data))
    return sources


def names(drawings,blob):
    p=0
    while p+64<=len(blob):
        candidates=[]
        for text,first,data in drawings.get(blob[p:p+64],()):
            length=1
            for j in range(64*(first+1),len(data),64):
                at=p+length*64
                if blob[at:at+64]!=data[j:j+64]:
                    break
                length+=1
            candidates.append((-length,len(data),first,text))
        if candidates:
            size,_,first,text=min(candidates)
            yield p,text,first,-size,sorted(c for c in candidates if c[0]==size)
            p-=64*size
        else:
            p+=64


def collect():
    font=Font(read(OUT/"collected/bold.json"))
    sources=draws(font)
    ledger=read(BUILD/"candidate/manifest.json")["ledger"]
    ends={b:(n,k) for a,b,n,k,*_ in ledger}
    raw,_,_=products()
    fragments=[]
    guards=[]
    options={}
    for a,b,fn,k,offset,base in read(OUT/"after_type.json")["other"]:
        data=raw[k][offset:offset+b-a]
        name=fn.split(".")[0]
        before,kind=ends.get(a,("",""))
        if kind=="event" and data==bytes(1):
            guards.append(["End_"+before,a,1,0,fn])
        elif len(set(data))==1 and data[0] in (0,255) and (
                len(data)>=32 or (kind in ("assembly","field","font","techniques","names") and len(data)>1)):
            guards.append([f"Reserve_{name}_{a:06X}",a,len(data),data[0],fn])
        else:
            for i,text,first,count,matches in names(sources,data):
                fragments.append([a+i,name,text,first,count])
                options[a+i]=matches
    emit(OUT/"cell-alternatives.json",options)
    emit(OUT/"collected/partials.json",dict(fragments=fragments,guards=guards))
    print(len(fragments),"name slices",sum(64*r[-1]for r in fragments),sum(len(v)>1 for v in options.values()),
          "shared",len(guards),"boundaries",sum(n for _,_,n,_,_ in guards))


if __name__=="__main__":
    collect()
