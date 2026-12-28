"""Join WLA listing offsets to observed source writes and find replaced instructions."""
from collections import defaultdict, Counter
import re

from tools.cartridge import SIZE, require
from .history import OUT, read, emit, fixture
from .index import products


def segments(meta,size):
    # Gaps between .ORG blocks are not part of the emitted source.
    ranges=[]
    for pc,line,n in sorted(meta["lines"]):
        a=pc-meta["origin"]
        if ranges and a<=ranges[-1][1]:
            ranges[-1][1]=max(ranges[-1][1],a+n)
        else:
            ranges.append([a,a+n])
    return [(a,min(b,size)) for a,b in ranges if a<size]


def anchors(raw,units):
    result=defaultdict(list)
    for k,m in units.items():
        data=raw[k]
        for a,b in segments(m,len(data)):
            for off in range(a,b-9,6):
                block=data[off:off+10]
                if len(set(block))>=5:
                    result[block].append((k,off))
    return result


def locate(image,stock,raw,writes,units):
    index=anchors(raw,units)
    align=defaultdict(Counter)
    # A module may have been split across unrelated file ranges, copied
    # to a different bank or combined with another module by the generator.
    for pos,k in sorted(writes):
        data=raw[k]
        if k in units:
            align[k][pos]+=len(data)
        for off in range(len(data)-9):
            found=index.get(data[off:off+10])
            if found:
                for key,offset in found:
                    align[key][pos+off-offset]+=1
    candidates=[]
    for key,starts in align.items():
        data=raw[key]
        for base,hits in starts.items():
            for a,b in segments(units[key],len(data)):
                if b-a<4 or base+a<0 or base+b>len(image):
                    continue
                part=data[a:b]
                p=base+a
                if image[p:p+len(part)]==stock[p:p+len(part)]:
                    continue
                changed=[j for j,v in enumerate(part,p) if image[j]!=v]
                good=len(part)-len(changed)
                if good<min(10,len(part)) or (good*2<len(part) and hits<4):
                    continue
                seq=bytes(u==v for u,v in zip(part,image[p:p+len(part)]))
                runs=[(p+m.start(),p+m.end()) for m in re.finditer(b"\x01+",seq)
                      if len(m[0])>=4 or (good*10>=9*len(part) and len(changed)<=6)]
                if not runs:
                    continue
                candidates.append(dict(key=key,source=units[key]["source"],base=base,start=p,end=p+b-a,
                                       hits=hits,length=good,runs=runs))
    return candidates


def assign(candidates,cart,stock):
    result=[]
    assigned=bytearray(len(cart))
    def priority(row):
        largest=max(e-s for s,e in row["runs"])
        return (largest,row["length"]/(row["end"]-row["start"]),row["hits"],row["length"])
    for row in sorted(candidates,key=priority,reverse=True):
        used=[]
        for a,b in row["runs"]:
            for run in re.finditer(b"\x00+",assigned[a:b]):
                p,q=a+run.start(),a+run.end()
                if cart[p:q]==stock[p:q] or (q-p<6 and (p!=a or q!=b)):
                    continue
                used.append([p,q])
                assigned[p:q]=bytes([1])*(q-p)
        if used:
            result.append(dict(row,used=used))
    return result


def audit():
    raw,writes,links=products()
    units=read(OUT/"modules.json")
    stock=fixture()*2
    image=(OUT/"observed.bin").read_bytes()
    candidates=locate(image,stock,raw,writes,units)
    records=assign(candidates,image,stock)
    emit(OUT/"locations.json",records)
    print(len(candidates),"candidates",len(records),"used",len({r['source'] for r in records}),
          "sources",sum(q-p for r in records for p,q in r["used"]),"bytes")


if __name__=="__main__":
    audit()
