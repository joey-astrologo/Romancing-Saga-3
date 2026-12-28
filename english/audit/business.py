"""Check the installed trade translation against the assisted economic controls."""
import runpy
from pathlib import Path
from tools import (trade_setup_check as setup, trade_actions_check as actions,trade_results_check as results,
                   trade_firms_check as firms,trade_panels_check as panels)
from tools.trade_actions_check import trace,image,banner
from tools.remaster import check

scenes=runpy.run_path(str(Path(__file__).with_name("scenes.py")))
JP,BB,NEW,OUT,r=[scenes[k]for k in ("JP","BB","NEW","OUT","r")]


def values(rows,k):
    return [s for _,tag,s in rows if tag==k]


def states(rows):
    return [(i,s.split()) for i,k,s in rows if k=="state"]


def matched(mod,key,rows):
    driver=Path(__file__).with_name("market.lua")
    home=OUT/"market"/r.sha(driver.read_bytes())[:8]/mod.t.__name__/key
    seeds=values(trace(NEW,home/"natural"/r.sha(NEW)[:8]),"initialseed")
    path=home/"-".join(seeds)
    orig,en=[trace(c,path/r.sha(c)[:8]) for c in (JP,NEW)]
    check(seeds and values(orig,"initialseed")==values(en,"initialseed")==seeds,"Missing seed")
    draws=values(orig,"random")
    check(draws==values(en,"random"),"Different market draws "+key)
    tags={"natural","initialseed","random"}
    check([row for row in en if row[1] not in tags]==rows,"Seed control changed")
    for tag in ("capture","quarter","settled","defense","warning","done","screen"):
        check(values(orig,tag)==values(en,tag),"Trade outcome "+tag)
    return orig,dict(seeds=seeds,draws=len(draws),digest=r.sha("".join(draws).encode()))


def validate(mod,key):
    def folder(c):
        return mod.t.ROOT/r.sha(c)[:8]/key
    natural=trace(JP,folder(JP))
    current=trace(NEW,folder(NEW))
    result=scenes["paired"](folder)
    result["ppu"]=scenes["video"](mod.t,key)
    left=natural
    if mod in (results,actions) or key=="raid":
        left,result["control"]=matched(mod,key,current)
    if mod is setup and key!="raid":
        setup.compare(left,current,key)
    if mod is results and key in ("purchase","news"):
        expected="439942 38 5 2 2 0" if key=="purchase" else "541830 39 5 2 2 16"
        check(values(current,"quarter")==[expected] and values(current,"settled")==["1056 60 1516"],
              "Unexpected cash, rank, skills or holdings")
    if key=="raid":
        check(values(current,"defense")==values(current,"warning")==["0 2 2 10 72 1 89 1"],
              "Rival bid warning")
        check(states(current)[-1][1]=="439942 255 89 143000 00014200 00071000 00117872 00750000".split(),
              "Final defense")
    x,y=states(left),states(current)
    check(len(x)==len(y)>0,"Trade sample count")
    diffs={}
    for (i,a),(j,b)in zip(x,y):
        check(i==j and len(a)==len(b)==8 and a[:5]==b[:5],"Trade selection, estimate or fee "+key)
        if a[5:7]!=b[5:7]:
            diffs[i]=[a[5:7],b[5:7]]
    # AA47 and AAA2 are animated totals. $0A00 is direct page scratch,
    # used for an estimate only during the funding list.
    times={"raid":[2460,3240,3300],"capital":[2460,2640],"test-capital":[2460,2640],
           "test-group":[2460],"news":[2460],"purchase":[2460],"funding":[2520]}
    check(sorted(diffs)==times.get(key,[]),"Coin timing "+key+str(diffs))
    if mod is firms:
        check(x[-1][1][6]==y[-1][1][6]==("00092532" if key=="wide" else "00083076"),"First funding")
    result.update(animation=diffs,states=len(x),original=states(natural),english=y,
                  original_quarter=values(natural,"quarter"),quarter=values(current,"quarter"))
    return result


def labels():
    groups={}
    for mod in (setup,results,actions):
        mod.limits(NEW)
    setup.visuals(NEW)
    results.visuals(NEW)
    for k in ("normal","wide"):
        path=firms.t.ROOT/r.sha(NEW)[:8]/k
        im=image(path/"board.png")
        name="WWWWWWWW" if k=="wide" else "Julian"
        firms.teak_names.check_name(path/"board.png",name,label=firms.teak_suffix.title(name,5 if k=="wide" else 2))
        for label,x,y in [("Q",352,30),("Points",428,30),("Capital",64,286),("Next Earnings Forecast",64,350)]:
            firms.ink(im,label,x,y,firms.t.batch.width(label)-1)
    messages=panels.t.messages(NEW)
    for mode in panels.t.ROUTES:
        folder=panels.t.ROOT/r.sha(NEW)[:8]/("test-"+mode)
        if mode=="group":
            banner(folder/"8.png","Those in the Claudius business, the time is now!",True)
        elif mode=="capital":
            banner(folder/"8.png","The representatives are calming down.",False)
        else:
            groups[mode]=panels.visuals(mode,folder,messages)
    return dict(templates=actions.displays(NEW),grid=firms.grid(NEW),panels=setup.audit(NEW),labels=groups)


def verify():
    rows={}
    for mod,modes in ((setup,setup.t.ROUTES),(actions,actions.t.ROUTES),
                      (results,("news","partners","funding","purchase")),(firms,("normal","wide")),
                      (panels,["test-"+k for k in panels.t.ROUTES])):
        for key in modes:
            rows[mod.__name__+"/"+key]=validate(mod,key)
    follow={}
    for key in ("group","capital"):
        a,b,c=[states(trace(cart,OUT/"coins"/key/r.sha(cart)[:8]))for cart in (JP,BB,NEW)]
        check(a[-1][1][:7]==b[-1][1][:7] and b==c,"Later totals "+str([a[-1],c[-1]]))
        follow[key]=[a[-4:],b[-4:]]
    details=labels()
    scenes["save"]("business",dict(routes=rows,checks=details,extended=follow))
    print("PASS",len(rows),"business routes",sum(len(v["ppu"])for v in rows.values()),"PPU states",details)


if __name__=="__main__":
    verify()
