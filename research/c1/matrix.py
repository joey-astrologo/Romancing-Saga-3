"""Exercise real engine consumers under bus monitors, using generated fixtures only."""
from concurrent.futures import ThreadPoolExecutor
from functools import lru_cache
import json

from english import economy, exchange, finale, scenarios
from tools import combat, menus, persistence, routes, special, survey
from research.stress import WINDOWS
from . import HERE, ROOT, OUT, read, require, save, sha, variant

SRC = ROOT/"tests/mesen"


def instrument(body):
    common = read(SRC/"routes.lua")
    anchor = "local function run("
    end = 'record("DONE",route)'
    require(common.count(anchor) == common.count(end) == 1, "Changed shared route")
    return common.replace(anchor, read(HERE/"monitor.lua")+"\n"+anchor).replace(
        end, "auditFinish() "+end)+"\n"+body


def crosses(bank, lo, ctl, n):
    """Can an MDMA address fall in one of the screened windows? Include wrap."""
    if ctl & 128:
        return False
    for a,b in WINDOWS:
        if bank != a >> 16:
            continue
        left,right = a & 65535,b & 65535
        if left <= lo < right:
            return True
        if not ctl & 8:
            distance = (lo-right+1 if ctl & 16 else left-lo) & 65535
            return distance < (n or 65536)
    return False


def inspect(trace,image):
    evidence, lines = {}, []
    for line in trace.splitlines():
        if not line.startswith("audit"):
            lines.append(line)
            continue
        tag,frame,*values = line.split()
        if tag == "auditHit":
            raise ValueError("Candidate bus access "+line)
        if tag == "auditChannel":
            kind,ch,ctl,bank,lo,n = (int(x,16) for x in values)
            require(not kind and not crosses(bank,lo,ctl,n), "Review transfer "+line)
            evidence["channels"] = evidence.get("channels",0)+1
        elif tag == "auditBacking":
            p,v = (int(x,16) for x in values)
            require(v == image[p], "Wrong backing after state load")
            evidence.setdefault("positions",[]).append(p)
        elif tag == "auditTiming":
            evidence["traffic"] = [int(x,16) for x in values]
        else:
            require(tag in ("auditOam","auditCgram") and len(values[0]) == (1088 if tag=="auditOam" else 1024),
                    "Bad video sample")
            evidence[tag[5:]] = sha(bytes.fromhex(values[0]))
    require(evidence["positions"] == [a+32 for a,b in WINDOWS] and evidence["traffic"][1]>0 and
            "Oam" in evidence and "Cgram" in evidence, "Incomplete monitor")
    return "\n".join(lines)+"\n",evidence


def cases():
    room = (scenarios.BASE/"english/room/katarina/8100/state.mss").read_bytes()
    jp = (scenarios.BASE/"japanese/room/katarina/state.mss").read_bytes()
    forest = routes.forest_state(ROOT,ROOT/"build",scenarios.carts()["japanese"],"original")
    raw,_ = exchange.save((7,"english"))
    for case,end in (("win",55000),("loss",5250),("alternate",8500)):
        body = read(ROOT/"english/finale.lua").replace("LAST",str(end))
        body = read(HERE/"pictures.lua")+"\n"+body
        if case=="win":
            body = body.replace("run(55000",read(HERE/"movie.lua")+"\nrun(55000")
        yield "finale",case,end,body,dict(sram=raw),None
    for topic,case,n,check,seed in scenarios.cases():
        body = read(SRC/(topic+".lua"))
        if topic=="court":
            body = scenarios.court_driver(body,variant(-1))
            check = scenarios.government
        if topic=="orders":
            check = scenarios.orders
        if topic=="lessons" and case not in ("zweig","forest"):
            body = body.replace("0xfc73c3,0x7414","0x7303a8,0x04ae")
            check = scenarios.fusion
        if topic=="bracket" and case in ("advance","simulate"):
            draws = "306,489,755,953,192"+(",114,308" if case=="advance" else "")
            ext = read(ROOT/"english/bracket.lua").replace("DRAWS",draws)
            body = body.replace("local opened=false",ext+"\nlocal opened=false")
        yield topic,case,n,body,dict(seed=room) if seed else {},check
    for case in ("command","back","items","escape"):
        yield "commander",case,12700,read(SRC/"commander.lua"),dict(seed=forest),special.commander
    for case,end in combat.CASES.items():
        yield "combat",case,end,read(SRC/"combat.lua"),dict(seed=forest),None
    for case,report in read(scenarios.HOME/"math/report.json").items():
        seeds = report["japanese"]["initial"]
        body = economy.HOOK%(",".join(map(str,seeds)),"")+read(SRC/"commerce.lua")
        yield "commerce",case,special.LENGTHS.get(case,11173),body,dict(seed=jp),None
    body = read(SRC/"persistence.lua")
    yield "persistence","write",9880,body,dict(seed=room),None
    path = scenarios.BASE/"english/persistence/write"
    rows,_ = routes.read(read(path/"survey.tsv"),"write",9880)
    seed,_ = persistence.inspect(variant(-1),"write",rows,persistence.BLANK)
    for case,data in persistence.readers(seed):
        yield "persistence",case,750,body,dict(sram=data),None
    for case,n in menus.CASES.items():
        body = read(SRC/"menus.lua")
        if case=="inventory":
            body = body.replace("0xC5D24B,","0xE3F4A2,0x5DF4A2,").replace(
                "0xC5D669,","0xE3F8C0,0x5DF8C0,")
        yield "menus",case,n,body,dict(seed=room),None


@lru_cache(None)
def start():
    """Use identical power-on entropy on both sides, before the first opcode."""
    folder = OUT/"power"
    folder.mkdir(exist_ok=True,parents=True)
    script = folder/"probe.lua"
    script.write_text(read(SRC/"routes.lua")+"""
hook(0x00ff00,function()
    local h=assert(io.open(os.getenv("HOME").."/state.mss","wb"))
    h:write(emu.createSavestate()) h:close()
    record("DONE",route) log:close() emu.stop(0)
end)
""")
    survey._capture(variant(-1),script,folder,save=True)
    return (folder/"state.mss").read_bytes()


def paired(body,args):
    if "seed" in args:
        return body,args
    # Keep the seed inside the existing survey input key, including the
    # optional generated save. Split it before loading the emulator state.
    raw = args.get("sram",b"")
    setup = f"""
hook(0x00ff00,function()
    local h=assert(io.open(os.getenv("HOME").."/seed.mss","rb"))
    local state=h:read("*a") h:close()
    emu.loadSavestate(state:sub({len(raw)+1}))
    if {len(raw)}>0 then
        h=assert(io.open(os.getenv("HOME").."/seed.srm","wb"))
        h:write(state:sub(1,{len(raw)})) h:close()
    end
end)
"""
    return setup+body,dict(seed=raw+start())


def observe(job):
    (topic,case,n,body,args,check),index = job
    image = variant(-1 if index=="repeat" else index)
    folder = OUT/("matrix" if "seed" in args else "paired")/topic/case/str(index)
    folder.mkdir(exist_ok=True,parents=True)
    script = folder/"probe.lua"
    body,source = paired(body,args)
    script.write_text(instrument(body))
    trace = survey._capture(image,script,folder,scenario=case,fixture=True,timeout=660,**source)
    clean,audit = inspect(trace,image)
    rows,pics = routes.read(clean,case,n,hires=True)
    if topic == "finale":
        model = finale.validate(rows,case,"english")
    elif topic == "combat":
        draws = combat.draws(image,rows)
        require(draws and any(r[1]=="phase" for r in rows),"Combat missing")
        model = [len(draws),len(rows)]
    elif topic == "persistence":
        raw,model = persistence.inspect(image,case,rows,args.get("sram",persistence.BLANK))
        model = [sha(raw),model]
    elif topic=="commerce":
        state = special.one(rows,"trade",0xc4c466)
        model = [state[14],state[15],state[18].to_bytes(96,"big").hex()]
    elif topic=="counter":
        model = check(case,rows,pics,image)
    elif topic=="menus":
        # Map the relocated redraw sites back to the original locations only
        # for the Japanese route predicates. Compare the full trace separately.
        sites = {p+off:0xc5d209+off for p in (0xe3f460,0x5df460) for off in (0x42,0x460)}
        lights = [r for r in rows if r[1]=="light"]
        model = menus.validate(case,[(*r[:2],sites.get(r[2],r[2]),*r[3:]) if r[1]=="site" else r
                                     for r in rows if r[1]!="light"],pics,{k:[sha(v)] for k,v in pics.items()},
                               cycle=(lights,read(ROOT/"analysis/menus.json")))
        # Only after checking the published light poses against the original
        # four reference images, compare the exact CGRAM history and menu RGB.
        model["light"].pop("displayed")
        model["visible"].pop("field")
        pics.pop("field")
        clean = "\n".join(r.rsplit(" ",1)[0] if r.startswith("light ") else r
                          for r in clean.splitlines() if not (r.startswith("screen ") and r.split()[2]=="field"))
    else:
        model = check(case,rows,image)
    if topic=="finale":
        times = [r[0] for r in rows if r[1]=="screen" and "." not in r[2]]
        require(len(times)==(17 if case=="win" else 16) and all(
            [r[0] for r in rows if r[1]==kind]==times for kind in ("work","video","palette","objects")),
            "Missing display state")
        clean = "\n".join(r for r in clean.splitlines() if not r.startswith("screen "))
    result = dict(audit=audit,route=sha(clean.encode()),count=len(rows),
                  model=sha(json.dumps(model,default=str).encode()),
                  pictures={label:sha(v) for label,v in pics.items()})
    save(folder/"analysis.json",result)
    return result


def pictures(a,b):
    """Frontend samples are secondary to exact per-frame CPU and PPU storage."""
    left,right = a["pictures"],b["pictures"]
    require(set(left)==set(right),"Lost frames")
    gaps = []
    for k in left:
        if "." not in k:
            keys = [k,k+".1",k+".2"]
            if not {left[t] for t in keys} & {right[t] for t in keys}:
                gaps.append(k)
    require(all(int(k[1:])<5000 for k in gaps),"No matching final logo")
    return dict(different=sum(left[k]!=right[k] for k in left),unmatched=gaps)


def compare(a,b,film):
    return [k for k in a if a[k]!=b[k] and not (film and k=="pictures")]


def main():
    jobs = list(cases())
    start()
    report = {}
    def safe(job):
        try:
            return observe(job)
        except Exception as e:
            print("ERROR",job[0][:2],job[1],str(e)[:160],flush=True)
            return None
    with ThreadPoolExecutor(4) as pool:
        runs = list(pool.map(safe, [(j,i) for j in jobs for i in (-1,3)] +
                             [(j,"repeat") for j in jobs[:3]]))
    for j,a,b in zip(jobs,runs[::2],runs[1::2]):
        if a and b:
            diff = compare(a,b,j[0]=="finale")
            report["/".join(j[:2])] = [a,b,diff]
            if diff:
                print("Compare",j[:2],diff)
    save(OUT/"matrix.json",report)
    require(len(report)==len(jobs)==76, "Missing matrix cases")
    require(all(not diff for _,_,diff in report.values()),"Mesen divergence")
    displays = {}
    for j,repeat in zip(jobs[:3],runs[-3:]):
        a,b,_ = report["finale/"+j[1]]
        require(repeat and not compare(a,repeat,True),"Unstable stock repeat")
        displays[j[1]] = dict(probe=pictures(a,b),control=pictures(a,repeat))
    save(OUT/"displays.json",displays)
    print(displays)
    print("PASS 76 Mesen pairs")


if __name__ == "__main__":
    main()
