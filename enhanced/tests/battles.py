"""Long controller-only coverage beyond the first controllable field."""
from concurrent.futures import ThreadPoolExecutor
from english import journeys
from .media import (PLUS, fixture, inspect, load_keys, only, page, play,
                    pp, require, route, word)


def journey(i):
    donor = fixture()
    keys = {n:b for n,b in route(i,0,1)[1].items() if n<PLUS+290}
    # Knowledge changes the army menu and the input frame that wins.
    keys.update({n+PLUS+(5 if i==2 and n>=1150 else 0):b
                 for n,b in journeys.keys(i).items() if n>290})
    t = journeys.ENDS[i]+PLUS
    if i==7:
        # Sample the palace battle through its first rounds, before any loss.
        t = end = 25500
    else:
        end = t+600
        keys.update({n:b for n,b in pp.buttons(2,t,t+580).items() if n>=t})
    data = play(end,keys,[*range(1140+PLUS,t,150),t],seed=donor)
    rows = data["ram"]
    events = iter(word(w,0xd51b) for w in rows.values())
    require(all(v in events for v in journeys.PATHS[i]),"Missed story event")
    for f,w in rows.items():
        require(w[0x1f93]==2 and w[0x1f95]==0 and w[0x1f9e]==167 and sum(w[0x1fc0:0x1fc8])==8,
                f"Lost carry session {i} {f}")
    vectors = {int.from_bytes(w[0x1300:0x1303],"little") for w in rows.values()}
    if i==7:
        require(0xc1cee0 in vectors and data["save"]==donor,"Palace battle")
    else:
        require(0xc3476f in vectors and word(rows[t],0xd0a7)==0x262,"Army battle or camp")
        inspect(only(donor,data["save"],1),1,0,True)
        cold = play(1000,load_keys(1),[900],seed=data["save"])
        w = cold["ram"][900]
        require(word(w,0xd0a7)==0x262 and w[0x1f93]==2 and cold["save"]==data["save"],
                "Post-army save and reload")
    print("PASS story and battle",i,end)


if __name__=="__main__":
    journeys.stage()
    with ThreadPoolExecutor(2) as pool:
        list(pool.map(journey,(2,7)))
