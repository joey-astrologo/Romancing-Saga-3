"""Name exchange is a byte round trip, not a promise of glyph compatibility."""
from concurrent.futures import ThreadPoolExecutor
from tools.cartridge import require,sha
from .exchange import pp,ex,restore
from .trials import carts,play,OUT,encoded


def enter(source,length):
    keys={t:k for t,k in pp.buttons(7,570,570).items()}
    steps=["down"]+["b"]*(4 if source=="japanese" else 8)
    if length==8:
        steps+=["down"]*4+["right"]*2
    steps+=["a"]*length
    keys.update(pp.pulse({570+i*30:k for i,k in enumerate(steps)}))
    shift=810
    keys.update({t+shift:k for t,k in pp.buttons(7,8100,8890).items()if t>=600})
    data=play(carts()[source],8890+shift,keys,[1500,8910,9700],[1470,8910,9230])
    slot=ex.stored(data["save"],0)
    raw=slot[248:256]
    print(source,length,raw.hex(),flush=True)
    return data


def check():
    cases=[(s,n) for s in carts() for n in [1,8]]
    def run(case):
        source,n=case
        data=enter(*case)
        code=({1:0x51,8:0x67} if source=="japanese" else {1:0xe6,8:0xfc})[n]
        name=bytes([code])*n+bytes([0x50])*(8-n)
        require(ex.stored(data["save"],0)[248:256]==name and
                all(m[0xf300:0xf308]==name for m in data["ram"].values()),"Name length or encoding")
        loads=[restore((7,source,target,"SFC_CORE",data["save"])) for target in carts()]
        require(len({r["state"]for r in loads})==1 and loads[1]["preview"]==loads[2]["preview"]
                and loads[1]["field"]==loads[2]["field"],"Name exchange")
        return dict(source=source,length=n,name=name.hex(),cache=data["cache"],save=sha(data["save"]),
                    screens=[sha(data["video"][i]) for i in sorted(data["video"])],loads=loads)
    with ThreadPoolExecutor(2) as pool:
        records=list(pool.map(run,cases))
    for a,b in zip(records[2:4],records[4:]):
        require(a["save"]==b["save"] and a["screens"]==b["screens"],"Changed keyboard")
    (OUT/"custom.json").write_bytes(encoded(records))
    print("PASS controller keyboard limits and 18 cold reloads")


if __name__=="__main__":
    check()
