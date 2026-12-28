"""Run engine models against controller-derived and disposable scenarios."""
from concurrent.futures import ThreadPoolExecutor
import sys
from tools import characters,items,menus,special,routes,survey
from tools.cartridge import require,sha
from tools.review import gameplay
from .build import ROOT,OUT,encoded,read
from .trials import carts
from .media import BASE

HOME=OUT/"scenarios"


def court_driver(body,image):
    # Both menus changed text length. Index the actual pause before the
    # response rather than compare elapsed frames.
    jp=carts()["japanese"]
    for a,b,n in ((0xfc595e,0x539290,10),(0xfc6e36,0x4de05d,16),(0xfc5ab2,0x5398e5,65)):
        require(jp[a-0xc00000:a-0xc00000+n]==image[b:b+n],"Changed government command")
        body=body.replace(hex(a),hex(b))
    return body.replace("b(0x7a)==0xfc","b(0x7a)==0x53").replace(
        "last>=0x5900 and last<=0x5b01","last>=0x98e5 and last<=0x9921")


def government(case,rows,image):
    # Compare only the interpreter cursor in the Japanese coordinate system.
    # Keep the original RAM observations and every economic check.
    pc={0x5398e5:0xfc5ab2,0x539921:0xfc5aee,0x4de07c:0xfc6e55,
        0x4de086:0xfc6e5f,0x5392a8:0xfc5976}
    matched=[(*r[:4],pc.get(r[4],r[4]),*r[5:]) if r[1]=="throne" else r for r in rows]
    return special.government(case,matched,image)


def orders(case,rows,image):
    # AAE has a nine-column frame instead of eight and the guide has four waits.
    state=special.events(rows,"training")
    require(any(r[4:7]==(0x73142b,1,0x904) for r in state),"Army orders")
    if case=="start":
        require(special.requests(rows)==[0xaae,0xaaf] and
                special.one(rows,"scenario",0xc30000)[3:]==(128,2) and
                special.one(rows,"training",0xc30000)[3:9]==(0xaaf,0x73026b,1,0x904,0,0x35)
                and 0xc3431b in special.samples(rows),"Army initialization")
        return dict(scenario=2,entry=0xc3431b)
    prep=case=="prep"
    end=dict(prep=0xfca7ea,standby=0x731435,guide=0x7315e9)[case]
    require(special.requests(rows)==([0xaae,0xab0] if prep else [0xaae])
            and not special.events(rows,"training",0xc30000) and
            state[-1][4:9]==(end,0,0x904,0,5*prep),"Orders exit")
    require([r[9]for r in state if r[2]==0xc50003]==([10]if prep else []),"Formation screen")
    if case=="guide":
        markers=iter(r[4]for r in state)
        require(all(pc in markers for pc in (0x7314ca,0x731564,0x7315ae,0x7315e8,end)),"Guide pages")
    return dict(end=end,scenario=state[-1][8])


def fusion(case,rows,image):
    # 984 contains the opening text, so route through the installed start
    # instead of warping into the now-shadowed Japanese event.
    jp=carts()["japanese"]
    pc={0x7303a8:0xfc73c3,0x73f308:0xfc744e,0x73b458:0xfc7789}
    for p,n in ((0x73f308,12),(0x73b458,9)):
        old=pc[p]-0xc00000
        require(image[p:p+n]==jp[old:old+n],"Lesson choices")
    require(special.one(rows,"lesson",1)[4]==0x7303a8,"Wrong installed lesson")
    matched=[(*r[:4],pc.get(r[4],r[4]),*r[5:]) if r[1]=="lesson" else r for r in rows]
    return special.instruction(case,matched,image)


def cases():
    for name,keys,n,check in (
        ("counter",gameplay.COUNTERS,8800,gameplay.counter),
        ("gear",characters.EQUIP,9000,characters.gear),
        ("items",("single","group","atcap","move"),9240,items.validate),
        ("overflow",("carry","maximum"),8940,menus.overflow),
        ("recruit",characters.COUNTS,7910,characters.recruit)):
        for case in keys:
            yield name,case,n,check,True
    for name,keys,n,check,seed in special.RUNS:
        # Commerce has a dedicated three-way seed and multiplier control.
        if name not in ("commander","commerce"):
            for case in keys.split():
                yield name,case,special.LENGTHS.get(case,n),check,bool(seed)


def run(job):
    side,(topic,case,n,check,room)=job
    src=ROOT/"tests/mesen"
    path=HOME/topic/case/side
    cart=carts()[side]
    path.mkdir(exist_ok=True,parents=True)
    script=path/"probe.lua"
    body=(src/(topic+".lua")).read_text()
    if topic=="bracket" and case in ("advance","simulate"):
        stage="first" if side=="japanese" else "paired"
        path=HOME/"cup"/stage/case/side
        path.mkdir(exist_ok=True,parents=True)
        script=path/"probe.lua"
        draws="306,489,755,953,192"+(",114,308" if case=="advance" else "")
        ext=(ROOT/"english/bracket.lua").read_text().replace("DRAWS","" if side=="japanese" else draws)
        body=body.replace("local opened=false",ext+"\nlocal opened=false")
    if side!="japanese":
        if topic=="court":
            body=court_driver(body,cart)
            check=government
        if topic=="orders":
            check=orders
        if topic=="lessons" and case not in ("zweig","forest"):
            p=0x410000+5*0x984
            require(cart[p:p+5]==bytes.fromhex("a80373ae04"),"Unexpected lesson selector")
            body=body.replace("0xfc73c3,0x7414","0x7303a8,0x04ae")
            path=path/"selected"
            path.mkdir(exist_ok=True)
            script=path/"probe.lua"
            check=fusion
    script.write_bytes((src/"routes.lua").read_bytes()+b"\n"+body.encode())
    state=BASE/side/"room/katarina"/("" if side=="japanese" else "8100")/"state.mss"
    seed=state.read_bytes() if room else None
    override=topic!="gear" or case=="limit"
    trace=survey._capture(cart,script,path,scenario=case,fixture=override,seed=seed,timeout=220)
    rows,pics=routes.read(trace,case,n,hires=True)
    if topic=="bracket" and case in ("advance","simulate"):
        positions=special.events(rows,"toss")
        require(len(positions)==len(draws.split(",")),"Tournament rounds")
        if side=="japanese":
            require(",".join(str(r[3])for r in positions)==draws,"Tournament control positions")
    result=check(case,rows,pics,cart) if topic=="counter" else check(case,rows,cart)
    return dict(model=result,trace=sha(trace.encode()),assisted=override,room=room,
                screens={k:sha(v)for k,v in pics.items()})


def main():
    jobs=[(s,c)for c in cases() if not sys.argv[1:] or c[0] in sys.argv[1:] for s in carts()]
    def one(job):
        side,(topic,name,*_)=job
        try:
            v=run(job)
        except Exception as error:
            print("FAILED",topic,name,side,str(error)[:135],flush=True)
            return False
        (HOME/topic/name/side/"result.json").write_bytes(encoded(v))
        print("OK",topic,name,side,flush=True)
        return True
    with ThreadPoolExecutor(3)as pool:
        require(all(list(pool.map(one,jobs))),"Scenario validation")
    summary={}
    for name,key,*_ in (c for side,c in jobs if side=="japanese"):
        caseset={s:read(HOME/name/key/s/"result.json") for s in carts()}
        ja,bb,en=[r["model"] for r in caseset.values()]
        require(bb==en,"English outcome "+key)
        if name=="orders" and key in ("standby","guide"):
            # The two monitors separately require the exact local exit PCs.
            en={k:v for k,v in en.items() if k!="end"}
            ja={k:v for k,v in ja.items() if k!="end"}
        require(ja==en,"Changed scenario result "+key)
        summary[name+"/"+key]=caseset
    if not sys.argv[1:]:
        (HOME/"models.json").write_bytes(encoded(summary))
    print("PASS",len(summary),"three-way scenarios")


if __name__=="__main__":
    main()
