"""Compare trade seeds, Mode 7 products and settlement separately."""
from concurrent.futures import ThreadPoolExecutor
from tools import special,survey,routes
from tools.cartridge import require,sha
from .scenarios import HOME,ROOT,BASE,carts,encoded

HOOK="""
local seq={%s}
local i=0
hook(0xc432ee,function()
    i=i+1
    record('clock',w(0xa88),w(0xa8a))
    if seq[i] then
        for j=0,3 do emu.write(0xa88+j,(seq[i]>>(8*j))&255,emu.memType.snesWorkRam) end
    end
    record('seed',w(0xa88),w(0xa8a))
end)
local feed={%s}
local cursor=0
local function supply(n)
    for j=0,3 do emu.write(0xa88+j,(n>>(8*j))&255,emu.memType.snesWorkRam) end
end
local inside=false
hook(0xc4044d,function()
    inside=true
    cursor=cursor+1
    record('unforced',w(0xa88),w(0xa8a))
    if feed[cursor] then supply(feed[cursor]) end
    record('market',w(0xa88),w(0xa8a))
end)
hook(0x00ff07,function() if inside then record('split',cursor) end end)
hook(0xc404c8,function()
    inside=false
    record('next',w(0xa88),w(0xa8a))
end)
hook(0xc404b8,function()
    record('product',w(0xa8c),w(0xa8e))
    local value=feed[cursor+#feed//2]
    if value then
        local product=(value-0x300039)&0xffffffff
        for j=0,3 do emu.write(0xa8c+j,(product>>(8*j))&255,emu.memType.snesWorkRam) end
    end
end)
"""


def multiply(n):
    """C4:044D. Signed M7A, 24-bit partial products and carry at the third add."""
    low=((n&65535)^32768)-32768
    partial=(low*109&0xffffff)+((low*78&0xffffff)<<8)
    return (partial+((partial>>32)<<16)+(n&0xffff0000)*0x4e6d)&0xffffffff


def probe(side,case,seeds=(),feed=()):
    src=ROOT/"tests/mesen"
    target=HOME/("matched-products" if feed else "math")/case/side
    target.mkdir(exist_ok=True,parents=True)
    cart=carts()[side]
    state=BASE/"japanese/room/katarina/state.mss"
    script=target/"probe.lua"
    script.write_text((src/"routes.lua").read_text()+HOOK%(",".join(map(str,seeds)),",".join(map(str,feed)))+
                      (src/"commerce.lua").read_text())
    log=survey._capture(cart,script,target,scenario=case,fixture=True,seed=state.read_bytes(),timeout=180)
    rows,_=routes.read(log,case,special.LENGTHS.get(case,11173))
    def sequence(tag):
        return [a+b*65536 for _,_,a,b in special.events(rows,tag)]
    actual=sequence("seed")
    require(actual and (not seeds or actual==seeds),"Trade initialization count")
    data=special.trade(case,rows,cart) if side=="japanese" or feed or case=="cancel" else None
    rolls,products,outputs=map(sequence,("market","product","next"))
    require(len(rolls)==len(products)==len(outputs),"Missing multiplier return")
    if not feed:
        require(outputs==[(p+0x300039)&0xffffffff for p in products],"Trade seed addition")
    deviations=[i+1 for i,(a,p) in enumerate(zip(rolls,products)) if multiply(a)!=p]
    last=special.one(rows,"trade",0xc4c466)
    state=last[18].to_bytes(96,"big")
    cash=int.from_bytes(state[66:72],"little")
    settled=dict(cash=cash,inventory=sha(state),rating=state[32],owner=last[14],
                 rank=last[15],period=last[17])
    return dict(result=data,initial=actual,rolls=rolls,products=products,outputs=outputs,
                deviations=deviations,settled=settled,splits=special.events(rows,"split"),clock=sequence("clock"),
                rankings=[special.ranking(r)for r in special.events(rows,"rank")],trace=sha(log.encode()))


def main():
    with ThreadPoolExecutor(3)as pool:
        cases=("buy","fail","cancel")
        report={k:{"japanese":v}for k,v in zip(cases,pool.map(lambda k:probe("japanese",k),cases))}
        def compare(key):
            case,side=key
            ref=report[case]["japanese"]
            result=probe(side,case,ref["initial"],ref["rolls"]+ref["outputs"])
            require(all(ref[k]==result[k]for k in ("result","rolls","rankings","outputs","settled")),"Changed market")
            report[case][side]=result
            report[case][side+"_clock"]=probe(side,case,ref["initial"])
        list(pool.map(compare,[(case,side)for case in cases for side in ("blackberry","english")]))
    for case,values in report.items():
        a,b=values["blackberry_clock"],values["english_clock"]
        require(a==b,"English trade timing on common state")
        jp=values["japanese"]
        if case!="cancel":
            require(a["settled"]["rating"]==jp["settled"]["rating"] and
                    a["settled"]["owner"]==jp["settled"]["owner"],"Ownership or rating")
            diffs=[i for i,(x,y)in enumerate(zip(a["outputs"],jp["outputs"]))if x!=y]
            if diffs:
                i=diffs[0]
                require(a["rolls"][i]==jp["rolls"][i] and
                        i+1 in a["deviations"]+jp["deviations"],"Unexplained RNG divergence")
    (HOME/"math/report.json").write_bytes(encoded(report))
    print("PASS paired English RNG plus acquisition, loss and cancellation with controlled products")


if __name__=="__main__":
    main()
