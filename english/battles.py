"""Run the Japanese combat models on disposable shared encounter checkpoints."""
from concurrent.futures import ThreadPoolExecutor
from tools import combat,special,routes,survey
from tools.cartridge import require,sha
from tools.resources.combat_checks import forest
from .build import ROOT,OUT,encoded
from .trials import carts

HOME=OUT/"combat"


def practice(job,control=None,raw=False):
    side,topic,case,end,seed=job
    game=carts()[side]
    folder=HOME/("aligned" if control else topic)/case/side
    if raw and case=="normal":
        end=14100
        folder=HOME/"longer"/case/side
    folder.mkdir(exist_ok=True,parents=True)
    source=ROOT/"tests/mesen"
    script=folder/"probe.lua"
    body=(source/(topic+".lua")).read_text()
    if raw and case=="normal":
        body=body.replace("normal=13320","normal=14100")
    if control:
        anchor='hook(0xC2032E,function(pc)'
        positions=",".join(str(x["index"])for x in control)
        hook="""
local positions={%s}
local index=0
hook(0xC2032E,function(pc)
    if active then
        index=index+1
        record("original",pc,index,w(0x914))
        if positions[index] then put(0x914,positions[index]) put(0x915,positions[index]>>8) end
    end
end)
"""%positions
        body=body.replace(anchor,hook+anchor)
    script.write_bytes((source/"routes.lua").read_bytes()+b"\n"+body.encode())
    trace=survey._capture(game,script,folder,scenario=case,seed=seed,fixture=True,timeout=250)
    rows,_=routes.read(trace,case,end)
    if topic=="commander":
        result=special.commander(case,rows,game)
    else:
        rng=combat.draws(game,rows)
        if raw:
            final=special.events(rows,"phase",0xc20837)
            require(len(final)==1 and final[0][5:7]==(0,2)
                    and len(special.events(rows,"field"))==1,"English victory and return")
            return dict(trace=sha(trace.encode()),draws=len(rng),field=special.events(rows,"field")[0][0],
                        index=rng[21]["index"],outcome=final[0][5:7])
        if control:
            def sequence(data):
                return [dict(v,frame=0)for v in data]
            require(sequence(rng)==sequence(control),"Range draw callers, inputs or outputs changed")
        rounds,choices=combat.turns(game,rows)
        first=next(r for r in rows if r[1]=="phase" and r[2]>1)
        forest(game,first[9].to_bytes(1280,"big"))
        result=dict(rng=rng,rounds=rounds,choices=choices,**combat.roster(case,rows),
                    **combat.effects(game,rows,case))
    print("OK",side,topic,case,flush=True)
    (folder/"result.json").write_bytes(encoded(result))
    return result


def logical(v):
    result=dict(v)
    result.pop("field_frame",None)
    if "phases" in v:
        result["phases"]=[p[1:] for p in v["phases"]]
        for name in ("effects","writes","rng"):
            result[name]=[dict(row,frame=0) for row in v[name]]
    return result


def main():
    seed=routes.forest_state(ROOT,ROOT/"build",carts()["japanese"],"original")
    cases=[("combat",name,end)for name,end in combat.CASES.items()]
    cases.extend(("commander",name,12700) for name in ("command","back","items","escape"))

    def compare(job):
        topic,case,n=job
        result={}
        for s in carts():
            request=s,topic,case,n,seed
            control=None
            if topic=="combat" and s!="japanese" and case!="escape":
                control=result["japanese"]["rng"]
                if case=="defeat":
                    live=practice(request)
                    timed=dict(index=live["rng"][21]["index"],model=live)
                else:
                    timed=practice(request,raw=True)
                require(timed["index"]+1==control[21]["index"],"Changed first turn clock")
                result[s+"_timed"]=timed
            result[s]=practice(request,control)
        require(result.get("english_timed")==result.get("blackberry_timed"),"Live battle trace")
        require(result["english"]==result["blackberry"],"English model mismatch "+case)
        for key,v in logical(result["japanese"]).items():
            require(logical(result["english"])[key]==v,"Combat "+case+" "+key)
        return result

    with ThreadPoolExecutor(3)as pool:
        results=list(pool.map(compare,cases))
    (HOME/"results.json").write_bytes(encoded(dict(seed=sha(seed),results=results)))
    print("PASS forest combat and commander models")


if __name__=="__main__":
    main()
