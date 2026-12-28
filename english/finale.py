"""Disposable FE encounter and credits tests. No personal SRAM or persistent HOME."""
from .scenarios import HOME,ROOT,survey,routes,carts,sha,require,encoded
from .exchange import save
from .movie import timeline,cadence,clocks
from concurrent.futures import ThreadPoolExecutor


def capture(side,case,end):
    if case=="win" and side!="blackberry":
        return timeline((side,0),end)
    folder=HOME/"finale"/case/str(end)/side
    folder.mkdir(exist_ok=True,parents=True)
    probe=folder/"probe.lua"
    probe.write_text((ROOT/"tests/mesen/routes.lua").read_text()+"\n"+
                     (ROOT/"english/finale.lua").read_text().replace("LAST",str(end)))
    raw,_=save((7,"english"))
    trace=survey._capture(carts()[side],probe,folder,scenario=case,sram=raw,fixture=True,timeout=450)
    return routes.read(trace,case,end)


def validate(rows,case,side):
    def hits(kind,pc=None):
        return [r for r in rows if r[1]==kind and (pc is None or r[2]==pc)]
    encounter=0xa24 if case=="alternate" else 0xa22
    start,=hits("field",0xc20000)
    finish,=hits("field",0xc2004f)
    require(start[3]==finish[3]==encounter and start[7:10]==(7,1,0xfe)
            and finish[11]==(1 if case=="loss" else 0x200),"Wrong final encounter or result")
    round_,=hits("round")
    actors=round_[-1].to_bytes(1280,"big")
    changes=hits("adjust")
    require(len(changes)==int(case!="loss"),"Victory assistance")
    if changes:
        expected=bytearray(actors)
        for p in range(20,640,128):
            expected[p:p+2]=bytes(2)
        require(bytes(expected)==changes[0][-1].to_bytes(1280,"big")!=actors,"Changed assist")
    order=[r[3]for r in hits("request")]
    require(order[0]==encounter and order[1:4]==[0x804,0xb45,0xb41],"Post-battle return")
    result=dict(order=order,battle=[start[0],finish[0]],actors=sha(actors),rng=round_[3])
    pages=hits("field",0xc2fe61)
    logo=hits("field",0xc2ff05)
    lines=[r[2:]for r in hits("line")]
    if case=="loss":
        require(order[-1]==0x805 and len(order)==5 and not pages,"Defeat")
        return result
    enter,=hits("step",0xfcb029)
    require(order[8]==0xae4 and enter[3:]==(0x17,0xae4),"Movie entry")
    if case=="alternate":
        require(len(order)==9 and not pages,"Short alternate encounter")
        return result
    if side=="blackberry":
        require(order[-1]==0xae4 and len(order)==9 and not pages and not logo
                and not hits("step",0xfcb02b) and hits("field")[-1][-1]==0xeab2e3,
                "Historical failure no longer reproduced")
        return dict(result,blocked=True)
    resume,=hits("step",0xfcb02b)
    end,=logo
    observed=cadence(rows)
    require(resume[0]-enter[0]-observed["lead"]==10697 and len(order)==101 and 0xaf1 in order
            and [r[12] for r in pages]==list(range(18)) and end[12:14]==(18,63)
            and [r[0]for r in lines]==list(range(63)),"Ending, credits or movie length")
    return dict(result,clock=observed,credits=lines,logo=end[0],duration=resume[0]-enter[0])


def test():
    results={}
    with ThreadPoolExecutor(3) as pool:
        for case,end in (("win",55000),("alternate",8500),("loss",5250)):
            games=list(carts())
            cases={}
            observed={}
            for side,(rows,images) in zip(games,pool.map(lambda k:capture(k,case,end),games)):
                observed[side]=rows
                result=validate(rows,case,side)
                result["pictures"]={k:sha(v)for k,v in images.items()}
                result["rom"]=sha(carts()[side])
                cases[side]=result
            jp,bb,en=cases.values()
            require(jp["actors"]==bb["actors"]==en["actors"] and jp["order"]==en["order"]
                    and bb["order"]==en["order"][:len(bb["order"])],"Boss slots or ending requests")
            if case=="win":
                controls=clocks(observed["japanese"],observed["english"])
                (HOME/"finale/clocks.json").write_bytes(encoded(controls))
                require(jp["credits"]==en["credits"],"Staff line selections")
            results[case]=cases
    (HOME/"finale/report.json").write_bytes(encoded(results))
    print("PASS assisted FE, alternate and defeat. Movie exit, 101 requests, 63 rows and logo")


if __name__=="__main__":
    test()
