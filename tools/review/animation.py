"""Re-run animated scenes from a common, unedited, pre-input NMI."""
import json
from .. import routes, story, survey
from ..cartridge import fixture, require, sha
from ..special import events
from . import census


def pair(root,out,image,case,repeat=False):
    folder = out/"phase6/animation"
    folder.mkdir(parents=True,exist_ok=True)
    seed_trace = routes.replay(root,folder,image,"original","phase_seed","early",save=True)
    seed = (folder/"phase_seed/early/original/state.mss").read_bytes()
    boot = routes.read(seed_trace,"early",61)[0]
    probe = "legend" if case=="loop" else "ending"
    layers = ["routes","matched_phase"]+(["review_routes"] if case=="trio" else [])+[probe]
    if case=="cadence":
        layers.insert(-1,"review/cadence")
    dest = folder/("replicate" if repeat else "compare")/case
    dest.mkdir(parents=True,exist_ok=True)
    script = dest/"probe.lua"
    script.write_bytes(b"\n".join((root/"tests/mesen"/(n+".lua")).read_bytes() for n in layers))
    for side,cart in (("original",image),("rebuilt",(out/"rs3.sfc").read_bytes())):
        trace = survey.capture(cart,script,dest/side,scenario=case,fixture=probe=="ending",
                               seed=seed,timeout=600)
        rows,pics = routes.read(trace,case,9512 if case=="cadence" else story.LENGTH.get((probe,case),47000))
        require(events(rows,"boot")==boot,"Wrong initial NMI")
        if side=="original":
            old,first = rows,pics
        else:
            require(old==rows,"Same-state replay differs at "+case)
    return rows,first,pics,sha(seed)


def evidence(rows,first,second):
    """Keep register and memory equality independent of the frontend's frame history."""
    times = {r[2]:r[0] for r in events(rows,"screen")}
    require(len(times)==len(first) and first.keys()==second.keys()==times.keys(),"Animation samples")
    displays = events(rows,"display")
    captures = [k for k in first if "." not in k]
    memory = events(rows,"ppu")
    require(len(displays)==len(captures) and len(memory)==6*len(displays),"PPU dump count")
    results = {}
    for i,name in enumerate(captures):
        frame = times[name]
        require(displays[i][0]==frame,"Wrong register sample")
        block = memory[6*i:6*i+6]
        require([(r[0],r[2]) for r in block]==[(frame,j) for j in range(6)],"PPU chunk order")
        raw = [r[3].to_bytes(n,"big") for r,n in zip(block,[16384]*4+[512,544])]
        still = name.startswith(("shore","page"))
        labels = [name] if still else [name,name+".1",name+".2"]
        require([times[k] for k in labels]==list(range(frame,frame+len(labels))),"Publication times")
        a,b = [[sha(p[k]) for k in labels] for p in (first,second)]
        matches = [[u,v] for u,x in enumerate(a) for v,y in enumerate(b) if x==y]
        require(not name.startswith("page") or matches,"Static staff frame changed")
        x,y = first[name],second[name]
        require(len(x)==len(y)==256*239*3,"Animated screen mode")
        changed = 0 if x==y else sum(x[j:j+3]!=y[j:j+3] for j in range(0,len(x),3))
        results[name] = dict(frame=frame,display=displays[i][2:],vram=sha(b"".join(raw[:4])),
                             palette=sha(raw[4]),sprites=sha(raw[5]),original=a,rebuilt=b,
                             pixels=changed,aligned=matches)
    return results


def coast_reference(image):
    from . import cores
    times = range(469,493)
    video = cores.run(image,492,pictures=times)
    reference = {}
    for t in times:
        rgb = bytes((v<<3)|(v>>2) for v in cores.pixels(video,t))
        full = bytes(7*768)+rgb+bytes(8*768)
        reference.setdefault(sha(full),[]).append(t)
    pos = list(reference).index(story.COAST[0])
    require(tuple(reference)[pos:pos+4]==story.COAST,"Unexpected independent coast")
    return reference


def seeded_coast(rows,pics,ref):
    # Compare entire 239-line images to consecutive independently rendered
    # frames. A publication can skip a phase. Keep all the original anchors.
    keys = [f"shore{t}" for t in range(477,484)]
    require([r[0] for r in events(rows,"scroll")]==list(range(477,484)),"Coast state timing")
    phases = []
    for t,k in enumerate(keys,477):
        frame = pics.pop(k)
        pin = sha(frame)
        require(pin in ref and min(abs(t-n) for n in ref[pin])<=6,"Unexpected shoreline")
        phases.append(ref[pin])
        if pin in story.COAST[1:3]:
            pics["coast" if pin==story.COAST[1] else "coast-next"]=frame
    require(phases==sorted(phases) and phases[3] in [ref[k] for k in story.COAST[1:3]]
            and "coast" in pics and "coast-next" in pics,"Coast reference pair")
    return phases


def cadence(root,out,image,results):
    """Two trials per image, fixed before comparing. Never select a best trial."""
    trials = {}
    traces = []
    for repeat in (False,True):
        r,x,y,seed = pair(root,out,image,"cadence",repeat)
        require(len(x)==24 and [v[0] for v in events(r,"screen")]==list(range(9488,9512)),
                "Movie sampling window")
        traces.append(r)
        for side,p in (("original",x),("rebuilt",y)):
            trials[side+str(int(repeat))] = [sha(v) for v in p.values()]
    require(traces[0]==traces[1] and seed==results["pair"]["seed"],"Changed state on repeat")
    matches = {}
    for i,(k,a) in enumerate(trials.items()):
        for j,(m,b) in enumerate(trials.items()):
            if j<=i:
                continue
            matches[k+"/"+m]=dict(common=len(set(a)&set(b)),same_time=sum(u==v for u,v in zip(a,b)))
    movies = {k:results[k]["frames"]["movie9500"] for k in ("pair","convoy","trio")}
    refs = {k+"/"+side:window[side] for k,window in movies.items() for side in ("original","rebuilt")}
    which = {k:{t:[seq.index(v)+9488 if v in seq else None for v in frames]
                for t,seq in trials.items()} for k,frames in refs.items()}
    print("Movie cadence",matches)
    return dict(trials=trials,matches=matches,appearances=which,trace=sha(repr(traces[0]).encode()))


def check(root,out,image,cases=("pair","convoy","trio","staff","loop")):
    report = out/"phase6/animation/report.json"
    report.unlink(missing_ok=True)
    results = {}
    for case in cases:
        rows,first,second,seed = pair(root,out,image,case)
        probe = "legend" if case=="loop" else "ending"
        if case=="loop":
            # The first FF3423 is before the saved NMI. Verify the complete
            # cold sequence separately and compare every post-seed operand.
            for side,cart in (("original",image),("rebuilt",(out/"rs3.sfc").read_bytes())):
                trace = routes.replay(root,out,cart,side,"legend","loop",timeout=300)
                cold,old_pics = routes.read(trace,case,18000)
                scene = story.legend(case,cold,image)
                story.coast(cold,old_pics)
                require([v[1:] for v in cold if v[0]>=60 and v[1] in ("show","step","request")]==
                        [v[1:] for v in rows if v[1] in ("show","step","request")],
                        "Legend suffix differs from cold replay")
        else:
            scene = story.ending(case,rows,image)
        story.script(rows,image)
        panels = scene.get("panels",0)
        if case=="loop":
            ref = coast_reference(image)
            scene["coast_matches"] = []
        for p in first,second:
            base = {k:v for k,v in p.items() if "." not in k}
            if case=="loop":
                scene["coast_matches"].append(seeded_coast(rows,base,ref))
            story.validate_captures(probe,case,rows,base,panels)
        frames = evidence(rows,first,second)
        unmatched = [k for k,v in frames.items() if not v["aligned"]]
        nominal = [k for k,v in frames.items() if v["pixels"]]
        print(case,len(frames),"checkpoints, changed at capture",nominal,"no adjacent match",unmatched)
        results[case]=dict(seed=seed,scene=scene,frames=frames,unmatched=unmatched,nominal=nominal,
                           shared_trace=sha(repr(rows).encode()))
    if len(cases)==5:
        details = cadence(root,out,image,results)
        (report.parent/"cadence.json").write_text(json.dumps(details,sort_keys=True,indent=2)+"\n")
        report.write_text(json.dumps(results,sort_keys=True,indent=2)+"\n")
        print("PASS common-state CPU probes, DMA, VRAM, palette and OAM. See report for image deltas")


if __name__=="__main__":
    check(census.ROOT,census.ROOT/"build",fixture())
