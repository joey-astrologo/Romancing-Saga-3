"""English cold-start saves. Use throwaway SRAM in isolated core processes only."""
from concurrent.futures import ThreadPoolExecutor

from tools.cartridge import require,sha
from tools.review import platforms as pp,exchange as ex
from tools import persistence as slots
from .trials import play,carts,OUT,encoded

ACTORS=(0,3,5,4,2,1,6,7)
WHEN=(9480,9600,12000,7950,9570,9450,14100,8100)
ALT={0:9180,6:13890}


def save(job):
    i,side=job
    t=WHEN[i] if side=="japanese" else ALT.get(i,WHEN[i])
    end=t+(2080 if i==7 else 790)
    marks=[t,t+320,end]
    if i==7:
        marks.extend(t+n for n in (560,970,1270,1610,1940))
    if i==6:
        marks.extend(range(11000,t,150))
    data=play(carts()[side],end,pp.buttons(i,t,end),marks,[t,t+320,end])
    raw=data["save"]
    live=data["ram"][t]
    hero=ACTORS[i]
    place={2:"court",7:"room"}.get(i,"forest")
    area,x,y,_,_=ex.PLACES[place]
    require((live[0xf000],pp.word(live,0xd0a7),pp.word(live,0xd9aa),pp.word(live,0xd9ac),live[0x76])
            ==(hero,area,x,y,0),"Field arrival "+str(job))
    last=2 if i==7 else 0
    require(raw[:2]==bytes([255,last])and raw[2+(last+1)*2730:]==slots.BLANK[2+(last+1)*2730:],
            "Slot cursor or trailing write "+str(job))
    for j in range(last+1):
        slot=ex.stored(raw,j)
        require(slot[2]==hero and slot[248:256]==live[0xf300:0xf308],"Wrong save hero")
    party=live[0xf319]
    state=[list(live[0xf000:0xf000+128*party:128]),live[0xf485],live[0xf4aa],live[0xf322],
           pp.word(live,0xf31a),sha(live[0xf32a:0xf36a]),sha(live[0xf400:0xf500])]
    return raw,dict(cache=data["cache"],writer=side,slot=i,frames=end,arrival=t,summary=state,save=sha(raw))


def compare(ja,en):
    require(ja[1]==en[1],"Cursor mismatch")
    results=[]
    for j in range(ja[1]+1):
        left=ex.stored(ja,j)
        right=ex.stored(en,j)
        # +104 is F30C, elapsed seconds. +105 resumes at F30E (frames not saved).
        adjusted=bytearray(left)
        adjusted[0x104]=right[0x104]
        delta=ex.delta(adjusted,right)
        results.append(dict(seconds=[left[0x104],right[0x104]],actor_fields=delta))
    return results


def restore(job):
    i,writer,reader,core,raw=job
    keys=pp.pulse({**pp.START,330:"a"})
    data=play(carts()[reader],750,keys,[720,750],[295,720],seed=raw,core=core)
    slot=ex.stored(raw,raw[1])
    area,x,y,*_=ex.PLACES[{2:"court",7:"room"}.get(i,"forest")]
    for f,w in data["ram"].items():
        require((w[0xf000],pp.word(w,0xd0a7),pp.word(w,0xd9aa),pp.word(w,0xd9ac),w[0x76])
                ==(ACTORS[i],area,x,y,0) and w[0xf300:0xf308]==slot[248:256],
                f"Field load {i} {writer} {reader} {core} {f}")
    require(data["save"]==raw and data["region"]==0,"Load changed media")
    w=data["ram"][720]
    return dict(cache=data["cache"],reader=reader,writer=writer,slot=i,core=data["core"],seed=sha(raw),
                state=sha(w[0xf000:0xf308]+w[0xf30e:0xf560]),preview=sha(data["video"][295]),
                field=sha(data["video"][720]))


def test():
    images=carts()
    keys=[(i,side)for i in range(8)for side in images]
    with ThreadPoolExecutor(3)as pool:
        saved=dict(zip(keys,pool.map(save,keys)))
        changes=[]
        for i in range(8):
            ja,bb,en=[saved[i,s] for s in images]
            require(ja[1]["summary"]==en[1]["summary"]==bb[1]["summary"] and bb[0]==en[0],
                    "Party, flags, bag or English save mismatch "+str(i))
            changes.append(compare(ja[0],en[0]))
        print("Verified 24 controller saves",flush=True)
        jobs=[(i,w,r,core,saved[i,w][0])for i in range(8)for w in images for r in images
              for core in (("SFC_CORE","ACCURACY_CORE")if i in (0,2,7)else ("SFC_CORE",))]
        readers=list(pool.map(restore,jobs))
    for r in readers:
        group=[v for v in readers if (v["slot"],v["core"],v["writer"])==(r["slot"],r["core"],r["writer"])]
        require(len({v["state"]for v in group})==1,"Cross-language state mismatch")
        require(len({(v["preview"],v["field"])for v in group if v["reader"]!="japanese"})==1,
                "Changed English load screens")
    result=dict(writes=[v[1]for v in saved.values()],changes=changes,loads=readers)
    (OUT/"exchange.json").write_bytes(encoded(result))
    print("Validated",len(readers),"load cases")


if __name__=="__main__":
    test()
