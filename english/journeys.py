"""Long power-on routes. Input tapes are controller buttons only."""
from concurrent.futures import ThreadPoolExecutor
from .fixtures import DIR,stage
from .trials import play,carts,cores,platforms,OUT,encoded,require,sha

TAPES={0:"medlar/a25b8736/princess.keys",1:"cumin-walk/thomas/paired/trial.keys",
       4:"cumin-walk/sarah/paired/trial.keys",5:"campanula/palace/finish/trial/ellen.keys",
       6:"rosemary/battle/trial/monika/keys.bin",7:"chamomile/dd28897e/routes/route.keys"}
ENDS=(38000,51000,27000,48500,87000,47000,37000,30977)


def tape(slot):
    raw=(DIR/TAPES[slot]).read_bytes()
    require(set(raw)<=set(range(12))|{255},"Bad controller tape")
    return raw


def keys(slot):
    end=ENDS[slot]
    if slot in TAPES:
        data=tape(slot)
        require(end<=len(data),"Truncated controller tape")
        return {i:cores.KEYS[k] for i,k in enumerate(data[:end]) if k!=255}
    if slot==2:
        t=11999
        buttons=platforms.buttons(slot,t,t)
    else:
        require(slot==3,"Unknown hero")
        raw=tape(0)
        buttons=platforms.buttons(3,7950,7950)
        walk=raw[9335:9855]+bytes([255])*100+raw[9855:10997]
        buttons.update({8100+i:cores.KEYS[k]for i,k in enumerate(walk)if k!=255})
        start=8100+len(walk)
        t=31999
        buttons.update({i:"a"for i in range(start,t)if (i-start)%30<4})
    for n,key in [(40,"down"),(26,"right"),(180,"a"),(150,"a"),(1300,"a")]:
        buttons.update({i:key for i in range(t,t+(4 if key=="a" else n))})
        t+=n
    # Adapt the archived army_radom command sequence to each camp arrival.
    for delay,key in [(0,"a"),(305,"a"),(670,"a"),(1135,"a"),(1210,"down"),
                      (1235,"down"),(1260,"down"),(1285,"a")]:
        buttons.update({i:key for i in range(t+delay,t+delay+5)})
    buttons.update({f:"a" for f in range(t+5350,end) if (f-t-5350)%120<5})
    return buttons


def sample(slot,side):
    word=platforms.word
    end=ENDS[slot]
    marks=[*range(6500,end,125),end]
    photos=[*range(7000,end,500),end]
    data=play(carts()[side],end,keys(slot),marks,photos)
    trail=[]
    states=[]
    for f in marks:
        m=data["ram"][f]
        pos=[word(m,0xd51b),word(m,0xd0a7),int.from_bytes(m[0x1300:0x1303],"little")]
        if not trail or trail[-1][1:]!=pos[:2]:
            trail.append([f,*pos[:2]])
        states.append([f,*pos,m[0xf000],m[0x76],word(m,0xd9aa),word(m,0xd9ac),
                       word(m,0x78)+65536*m[0x7a],sha(m[0xf000:0xf500]),sha(data["vram"][f])])
    result=dict(cache=data['cache'],trail=trail,states=states,save=sha(data["save"]),
                screens={n:sha(v)for n,v in data["video"].items()})
    print(slot,side,data["cache"][:10]," ".join("%03X"%row[1] for row in trail[-24:]),flush=True)
    return result


PATHS=((0x84e,0x852,0x854,0xb3e),(0x84e,0x852,0x853,0xb3e),
       (0x858,0x85a,0xaac,0x95f,0x85b,0xb40),
       (0x84e,0x852,0x858,0x85a,0xaac,0x95f,0x85b,0xb40),
       (0x84e,0x852,0x856,0xb3e),(0x84e,0x852,0x855,0xb3e),
       (0x84e,0x852,0x857,0xb3e),(0x400,0x410,0x411,0x401,0x40d,0x413,0x414,0xb4a))


def check(slot):
    left,right=[sample(slot,k)for k in ("english","blackberry")]
    for field in ("trail","states","screens","save"):
        require(left[field]==right[field],f"Changed {field} on route {slot}")
    sequence=iter(row[1]for row in left["trail"])
    require(all(event in sequence for event in PATHS[slot]),"Missing story beat "+str(slot))
    actors=(0,3,5,4,2,1,6,7)
    active=[row for row in left["states"]if row[1] in PATHS[slot]]
    require(any(r[4]==actors[slot] for r in active),"Wrong protagonist")
    if slot in (2,3):
        require(any(r[3]==0xc3476f for r in active) and active[-1][1:3]==[0xb40,0x262],
                "Army battle or return to camp")
    if slot==7:
        require(any(r[1]==0xb4a and r[3]==0xc1cee0 for r in active),"Missing palace battle")
    return dict(slot=slot,end=ENDS[slot],controls=sha(encoded(keys(slot))),trail=left["trail"],
                samples=len(left["states"]),pictures=len(left["screens"]),
                english=left["cache"],blackberry=right["cache"])


if __name__=="__main__":
    stage()
    with ThreadPoolExecutor(3)as pool:
        report=list(pool.map(check,range(8)))
    (OUT/"journeys.json").write_bytes(encoded(report))
    print("PASS eight power-on routes",sum(ENDS),"frames per build")
