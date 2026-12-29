"""Close the release, product and byte ledgers against the independently linked cartridge."""
from bisect import bisect_right
from collections import Counter,defaultdict
from .history import OUT as ARCHIVE, BB
from .index import products
from ..build import OUT,ROOT,read,encoded,shared,audit
from ..pilot import reference
from ..names import LEGACY,POOL,END,ENTRIES,skill_rows
from ..relocations import MOVES,SKILL_LISTS,relocate
from ..layout import address
from tools.cartridge import SIZE,require,sha


def relocated(old,new):
    for (a,z),p in MOVES.items():
        require(old[a:z]==new[p:p+z-a],f"Changed relocated block {p:06X}")
    # Predict every fixup in the original C6 code from its bus address.
    expected=bytearray(old[LEGACY:END])
    for i in (0x6995d,0x6a25c,0x6a310,0x6a318,0x6a31b,0x6a324,0x6a3a8):
        require(old[i-2]in (0x20,0x4c,0x5c),"Expected control transfer")
        pc=int.from_bytes(old[i-1:i+1],"little")+0x60000
        require(LEGACY<=pc<END,"Local name reader")
        expected[i-LEGACY]=(pc-LEGACY+POOL)>>8&255
    for i in (0x6996c,0x69971,0x6a25d,0x6a3a9):
        require(old[i]==0xc6,"Name bank")
        expected[i-LEGACY]=address(POOL)>>16
    require(new[POOL:POOL+len(expected)]==expected,"Unexpected moved routine")
    moved=Counter()
    for (p,src,w),(q,dest,v) in zip(skill_rows(old),skill_rows(new)):
        want=src-LEGACY+POOL if LEGACY<=src<END else relocate(src,w*3,SKILL_LISTS)
        require(p==q and w==v and dest==want and old[src:src+w*3]==new[dest:dest+v*3],
                f"Changed technique list at {p:06X}")
        moved["same"if src==dest else "names"if LEGACY<=src<END else "guard"]+=1
    require(moved==dict(same=426,names=8,guard=22),"Skill pointer reconciliation")
    return moved


def reason(row,old,new):
    a,z,name,k,src,_=row
    if k=="cartridge":
        require(old[a:a+44]==new[a:a+44]and old[a+48:z]==new[a+48:z],"Header changed")
        return "checksum"
    if k=="shared":
        for (p,end),label in [
            ((LEGACY,END),"private audio transfer"),
            ((0x7f1ff7,0x7f1ffc),"unaddressable residue"),
            *((bounds,"stock resource guard")for bounds in MOVES)
        ]:
            if p<z and a<end and old[a:max(a,p)]==new[a:max(a,p)]and old[min(end,z):z]==new[min(end,z):z]:
                return label
    if name=="TournamentPositions":
        return "Zweig positions"
    if name=="Window_item_stats_16A700":
        require(old[a:a+4]==new[a:a+4] and old[a+10:z]==new[a+10:z]
                and old[a+4:a+10]==bytes(6),"Unexpected item label change")
        return "Discard command"
    if name=="Window_tomahawk_16AE00":
        # Check what the renderer actually fetches through every pointer.
        def cells(rom):
            for p in range(a,a+56,2):
                start=0x160000+int.from_bytes(rom[p:p+2],"little")
                yield rom[start:start+32]
        require(list(cells(old))==list(cells(new)),"Changed Tomahawk name or help")
        return "share blank cells for Discard"
    if k=="battle-strip" and 0x2f7500<=a<z<=0x2f7600:
        return "preserve wipe and actor art"
    if k=="names":
        if "_from_"in name:
            target=int.from_bytes(old[a+1:a+4],"little")-0xc00000
            require(target in ENTRIES and address(POOL+target-LEGACY)==int.from_bytes(new[a+1:a+4],"little")
                    and old[a]==new[a],"Name reader target "+name)
        return "C6 name and keyboard move"
    if k=="techniques":
        return "preserve movie and actor ends"
    if k=="detail"and name.startswith("Wallet_"):
        return "move wallet art"
    if k=="name-cells"and a==0x2f8230:
        return "preserve troop record"
    if k=="assembly":
        if src=="hemlock_categories.asm":
            require((a,z) in ((0x54051,0x54055),(0x5da21d,0x5da226)),
                    "Unexpected Skills entry change")
            return "restore Skills category atlas"
        if src=="dispatch_5b.asm" and a==0x5bf480:
            expected=bytearray(old[a:z])
            require(z==0x5bf4ed and expected[-4:]==bytes(4),"Magnolia alignment")
            for pc in (0x5bf4bb,0x5bf4c1):
                require(old[pc]==0xd0 and pc+2+old[pc+1]==0x5bf4e5,"Prior byte exit")
                expected[pc+1-a]+=4
            expected[-4:]=bytes.fromhex("c2 20 80 f8")
            require(expected==new[a:z],"Unexpected spell change")
            return "restore A16 on late Magnolia misses"
        return {"wallet_english.asm":"move wallet reader","inline_ea.asm":"move wallet return",
                "dispatch_5e.asm":"move lettering caller","camp_willow.asm":"move camp caller",
                "action_birch.asm":"move Lightning Pierce","action_linden.asm":"move Shadow Weave"}[src]
    raise ValueError(f"Unexplained change at {a:06X} {name}")


def compare(old,new,ledger):
    changes=[]
    mask=bytearray(len(new))
    for row in ledger:
        a,z,n,k,src,_=row
        if old[a:z]==new[a:z]:
            continue
        if k=="shared"and a<=LEGACY+SIZE<z:
            # The late player reader changed twelve bytes only in C6.
            # Its 46 shadow still has the Names-era routine.
            require(old[a:LEGACY+SIZE]==new[a:LEGACY+SIZE] and old[END+SIZE:z]==new[END+SIZE:z]and
                    [i for i in range(LEGACY,END) if old[i]!=old[i+SIZE]]==list(range(0x6a26a,0x6a276)),
                    "C6 shadow scope")
            label="restore audio shadow including earlier Names variant"
        elif k=="replica" or (k=="shared" and a>=SIZE and not a<=0x7f1ff7<z):
            # Shared spans can start or end outside identical lower spans.
            require(all(old[p]==old[p-SIZE]and new[p]==new[p-SIZE] and mask[p-SIZE]
                        for p in range(a,z)if old[p]!=new[p]),"Unexpected mirror "+n)
            label="mirror"
        else:
            label=reason(row,old,new)
        delta=bytes(x!=y for x,y in zip(old[a:z],new[a:z]))
        mask[a:z]=delta
        changes.append(dict(start=a,end=z,name=n,reason=label,bytes=sum(delta),
                            before=sha(old[a:z]),after=sha(new[a:z])))
    require(len(changes)==158 and sum(mask)==18281,"Review the release delta")
    return changes,mask


def account(old,new,stock,ledger,mask):
    history=read(ARCHIVE/"history.json")
    inv=read(ARCHIVE/"migration.json")
    tags=bytearray(len(old))
    for row in history["ranges"]:
        for a,z,tag in row["runs"]:
            require(1<=tag<=len(inv["stages"]) and not any(tags[a:z]),"Bad stage")
            tags[a:z]=bytes([tag])*(z-a)
    # Independently recover the exact survivor set, including partial
    # writes and later corrections. Never assign causality from an equal byte.
    starts=[row[0]for row in ledger]
    raw,_,links=products()
    # The one direct struct.pack_into table bypasses historical slice hooks.
    # Require the freshly compiled directory digest from the typed linker.
    a,z=next((a,z)for a,z,n,*_ in ledger if n=="EnglishEvents")
    raw[sha(new[a:z])]=new[a:z]
    support=bytearray(len(old))
    claims=[]
    activity=defaultdict(Counter)
    for entry in inv["placements"]:
        a,z,h=entry["start"],entry["end"],entry["product"]
        data=raw[h]
        require(entry["sites"] and len(data)==z-a and 0<=a<z<=len(old)
                and (old[a:z]==data)==entry["exact"],"Bad product span")
        owners=[bisect_right(starts,i)-1 for i in (a,z-1)]
        retained=replaced=equal=0
        for i,v in enumerate(data,a):
            if v==old[i]:
                if tags[i]:
                    support[i]=1
                    if mask[i]:
                        replaced+=1
                    else:
                        retained+=1
                else:
                    equal+=1
        status=("superseded"if not retained+replaced else "replaced"if not retained else
                "mixed"if replaced else "retained")
        claims.append([*owners,status,retained,replaced,equal,len(data)-retained-replaced-equal])
        activity[h][status]+=1
    totals=Counter()
    progress=defaultdict(Counter)
    kinds=defaultdict(Counter)
    per_owner=[]
    for index,(a,z,n,k,src,digest) in enumerate(ledger):
        require(sha(new[a:z])==digest,"Output trace mismatch "+n)
        c=Counter()
        for i in range(a,z):
            jp=stock[i%SIZE]
            require(bool(tags[i])==(old[i]!=jp) and bool(mask[i])==(old[i]!=new[i]),"Bad difference mask")
            if tags[i]:
                require(support[i],f"Unattributed modification {i:06X}")
                key="retained"if not mask[i]else "restored"if jp==new[i]else "revised"
                progress[tags[i]][key]+=1
            else:
                key="introduced"if mask[i]else "equal"
            c[key]+=1
        totals.update(c)
        kinds[k].update(c)
        per_owner.append(c)
    stage=[]
    for i,row in enumerate(inv["stages"],1):
        c=progress[i]
        require(row["producer"]and row["purpose"]and sum(c.values())==row["last"],"Missing build history")
        # At expansion, transitions() clones both the pre-Azalea bytes and
        # their lineage. Each prior transition has two independent successors.
        require(row["size"] in (SIZE,2*SIZE),"Bad historical extent")
        shadow=row["changed"] if row["size"]==SIZE else 0
        c["revertedByHistory"]=row["restored"]
        c["overwrittenByHistory"]=row["changed"]+shadow-row["restored"]-row["last"]
        require(min(c.values())>=0,"Bad transition count")
        stage.append(dict(name=row["name"],purpose=row["purpose"],producer=row["producer"],
                          transitions=row["changed"],shadow=shadow,bytes=c))
    unit={h:dict(status=activity[h]or {"intermediate link only":1},sources=sorted({x["source"]for x in sites}))
          for h,sites in links.items()}
    require(len(stage)==138 and len(unit)==343 and len(claims)==54909 and
            totals["retained"]+totals["restored"]+totals["revised"]==2306216,"Historical population")
    print("Physical bytes",dict(totals),"placements",dict(Counter(x[2]for x in claims)))
    return dict(totals=totals,byKind=kinds,ledger=per_owner,stages=stage,units=unit,
                placements=claims,inventory=sha((ARCHIVE/"migration.json").read_bytes()))


def main():
    stock=shared()
    old=reference()
    target=OUT/"english"
    new=(target/"rs3.sfc").read_bytes()
    meta=read(target/"manifest.json")
    require(sha(old)==BB and sha(new)==meta["sha256"]and audit(stock,new,meta["ledger"])==meta["sizes"],
            "Unverified reconciliation inputs")
    pointers=relocated(old,new)
    changes,mask=compare(old,new,meta["ledger"])
    result=account(old,new,stock,meta["ledger"],mask)
    result.update(changes=changes,pointers=pointers,english=sha(new),blackberry=BB,
                  allocations=sha(encoded(meta["ledger"])))
    (OUT/"reconciliation.json").write_bytes(encoded(result))


if __name__=="__main__":
    main()
