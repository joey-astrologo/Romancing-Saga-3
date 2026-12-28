"""Reconcile surviving compiler products against higher-level generators."""
from collections import Counter
from tools.cartridge import require, sha, SIZE
from english import sections, army
from english.build import OUT as BUILD, shared
from english.catalog import Catalog
from .history import OUT, emit, read
from .index import products
from .plan import reserve, gaps


def remaining(plan,cart,stock,transfers=False):
    mask=bytearray(len(cart))
    replicas=plan["replicas"].copy()
    generators=[]
    for name,pos,data,kind,source in sections.labels(Catalog(stock),stock,read(OUT/"collected/labels.json")):
        end=pos+len(data)
        require(cart[pos:end]==data,f"{name} mismatch {pos:06X}")
        reserve(mask,pos,end)
        generators.append([name,pos,len(data)])
    if transfers:
        for name,pos,data,kind,source in army.render(read(OUT/"collected/army.json")):
            end=pos+len(data)
            require(cart[pos:end]==data,f"{name} mismatch {pos:06X}")
            reserve(mask,pos,end)
            generators.append([name,pos,len(data)])
    for a,b,*_ in plan["code"]+replicas:
        require(not any(mask[a:b]),"Overlapping source")
    raw,writes,links=products()
    result=[]
    for a,b,producer,k,off,base in plan["other"]:
        if a==0x7f1ff7 and b==0x7f1ffc:
            continue
        for p,q in gaps(mask,a,b):
            if cart[p:q]==stock[p%SIZE:p%SIZE+q-p]:
                continue
            if p>=SIZE and cart[p:q]==cart[p-SIZE:q-SIZE]:
                replicas.append([p,q,p-SIZE])
                continue
            tail=raw[k][off+p-a:off+q-a]
            require(len(tail)==q-p and tail==cart[p:q],"Source mismatch")
            result.append([p,q,producer,k,off+p-a,base])
    return result,sorted(replicas),generators


def main():
    plan=read(OUT/"plan.json")
    cart=(BUILD/"relocation/rs3.sfc").read_bytes()
    stock=shared()
    import sys
    transfers=sys.argv[1:]==["army"]
    assets,mirrors,labels=remaining(plan,cart,stock,transfers)
    emit(OUT/("residual.json" if transfers else "resources.json"),dict(other=assets,replicas=mirrors,labels=labels))
    print("Labels",len(labels),sum(n for _,_,n in labels))
    for k,s in (("other",assets),("mirrors",mirrors)):
        print(k,len(s),sum(b-a for a,b,*_ in s))


if __name__=="__main__":
    main()
