"""Compose additional gameplay probes with explicit provenance for every input."""
from .. import routes, survey

CASES = {
    "below":("court",10500,True), "threshold":("court",10500,True),
    "market":("commerce",13600,True), "drill":("orders",13800,True),
    "duel":("bracket",12400,False), "machine":("lessons",5800,False),
    "trio":("ending",47000,False),
}


def replay(root,out,image,side,case):
    src = root/"tests/mesen"
    base,length,room = CASES[case]
    directory = out/"phase6/challenges"/case
    directory.mkdir(parents=True,exist_ok=True)
    script = directory/"probe.lua"
    code = b"\n".join((src/(n+".lua")).read_bytes() for n in ("routes","review_routes",base))
    if not script.exists() or script.read_bytes()!=code:
        script.write_bytes(code)
    seed = routes.room_state(root,out,image,side) if room else None
    trace = survey.capture(image,script,directory/side,scenario=case,seed=seed,fixture=True,timeout=480)
    return routes.read(trace,case,length,hires=True)


def cross(root,out,cart,side,seed,origin):
    directory = out/"phase6/challenges"/"clock"/origin
    directory.mkdir(parents=True,exist_ok=True)
    src = root/"tests/mesen"
    script = directory/"probe.lua"
    layers = ("routes","drill","review_routes","orders")
    script.write_bytes(b"\n".join((src/(n+".lua")).read_bytes() for n in layers))
    trace = survey.capture(cart,script,directory/side,scenario="drill",seed=seed,fixture=True,timeout=220)
    return routes.read(trace,"drill",13800)[0]
