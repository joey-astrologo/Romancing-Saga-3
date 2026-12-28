"""Plan a disjoint source import. Never pass historical images to the production linker."""
from collections import Counter, defaultdict
import re

from tools.build import toolchain
from tools.cartridge import SIZE, require, sha
from english import names, sections, pools
from english.build import OUT as BUILD, shared
from english.catalog import Catalog
from english.layout import HEADERS, TOTAL
from english.pilot import reference
from .history import OUT, read, emit
from .index import products


def metadata(catalog,cart):
    field=read(OUT/"collected/field.json")
    texts=read(OUT/"collected/readings.json")
    pages=[texts[str(i)] for i in range(0x805,0x809)]
    scripts,tiles=pools.titles(catalog.font,pages)
    sites=[0x590000+int.from_bytes(cart[p:p+2],"little")
           for p in range(0x597588,0x597588+2*len(tiles),2)]
    starts={str(i):field["spans"][str(i)][0] for i in scripts}
    return dict(panels=dict(pages=pages,tiles=sites,starts=starts),skills=read(BUILD/"skill-refs.json"))


def task(sites):
    """Prefer a named generator to a generic merger in the observed call stack."""
    sites=sorted(sites)
    for fn,stack in sites:
        if not fn.endswith(".input") and fn!="image.write":
            return fn
    for _,stack in sites:
        for site in stack:
            name=site.split("@")[0]
            if name.split(".")[0] not in ("storage","relocation","latest","checkpoint","yew","roster","anise"):
                return name
    return next((s[0].split("@")[0] for f,s in sites if s),sites[0][0])


def gaps(mask,p,end):
    return [(m.start(),m.end()) for m in re.compile(b"\0+").finditer(mask,p,end)]


def reserve(mask,p,q):
    require(0<=p<q<=TOTAL and mask.count(0,p,q)==q-p,f"Occupied at {p:06X}")
    mask[p:q]=b"\1"*(q-p)


def primary(catalog,metadata,cart):
    mask=bytearray(TOTAL)
    operations=[]
    for p in HEADERS:
        reserve(mask,p,p+80)
    for p in (0,SIZE):
        reserve(mask,p+names.LEGACY,p+names.END)
    for name,pos,data,kind,src in sections.core(catalog,[],metadata,toolchain()):
        require(cart[pos:pos+len(data)]==data,f"Core import {name} at {pos:06X}")
        reserve(mask,pos,pos+len(data))
        operations.append((pos,len(data),name))
    return mask,operations


def native(mask,cart,stock,raw):
    rows=[]
    for r in read(OUT/"locations.json"):
        k=r["key"]
        for a,b in r["used"]:
            for p,q in gaps(mask,a,b):
                if cart[p:q]==stock[p:q] or cart[p:q]!=raw[k][p-r["base"]:q-r["base"]]:
                    continue
                rows.append([p,q,k,p-r["base"]])
                reserve(mask,p,q)
    return sorted(rows)


def mirror(mask,cart,stock):
    # A second copy is only a replica where both versions agree and the
    # primary copy is already supplied by a named owner.
    matches=bytearray(u==v and u!=s for u,v,s in zip(cart[:SIZE],cart[SIZE:],stock))
    result=[]
    for p,q in gaps(mask,SIZE,TOTAL):
        for span in re.compile(b"\1+").finditer(matches,p-SIZE,q-SIZE):
            a,b=span.span()
            if mask.count(0,a,b)==0:
                result.append([a+SIZE,b+SIZE,a])
                reserve(mask,a+SIZE,b+SIZE)
    return result


def assets(mask,stock,cart,raw,writes):
    candidates=[]
    for (pos,k),sites in writes.items():
        data=raw[k]
        if data==stock[pos:pos+len(data)]:
            continue
        name=task(sites)
        for p in (pos,pos+SIZE) if pos+len(data)<=SIZE else (pos,):
            if not mask.count(0,p,p+len(data)):
                continue
            exact=cart[p:p+len(data)]==data
            bits=None if exact else bytes(u==v for u,v in zip(cart[p:p+len(data)],data))
            ranges=[(0,len(data))] if exact else [m.span() for m in re.finditer(b"\1+",bits)]
            for a,b in ranges:
                candidates.append((exact,b-a,p==pos,name,p+a,p+b,k,a,pos))
    result=[]
    for exact,n,direct,name,a,b,k,off,source in sorted(candidates,reverse=True):
        for p,q in gaps(mask,a,b):
            if cart[p:q]==stock[p:q]:
                continue
            start=off+p-a
            require(raw[k][start:start+q-p]==cart[p:q],"Provenance")
            result.append([p,q,name,k,start,source])
            reserve(mask,p,q)
    return sorted(result)


def plan():
    cart=(BUILD/"relocation/rs3.sfc").read_bytes()
    stock=shared()
    catalog=Catalog(stock)
    source=metadata(catalog,reference())
    mask,core=primary(catalog,source,cart)
    raw,writes,_=products()
    stock*=2
    code=native(mask,cart,stock,raw)
    replicas=mirror(mask,cart,stock)
    other=assets(mask,stock,cart,raw,writes)
    unknown=[i for i,(v,s,m) in enumerate(zip(cart,stock,mask)) if v!=s and not m]
    require(not unknown,f"Unassigned {len(unknown)} at {unknown[:10]}")
    emit(OUT/"plan.json",dict(metadata=source,core=core,code=code,replicas=replicas,other=other))
    print("Core",len(core),sum(n for p,n,k in core))
    for key,group in (("WLA",code),("replica",replicas),("other",other)):
        print(key,len(group),sum(b-a for a,b,*_ in group))
    print(len({r[2] for r in other}),"producer labels")


if __name__=="__main__":
    plan()
