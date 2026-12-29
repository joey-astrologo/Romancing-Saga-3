"""Use start-of-frame RAM snapshots to defeat Mesen turbo frame suppression."""
from concurrent.futures import ThreadPoolExecutor
from tools import routes, survey
from . import HERE, OUT, ROOT, read, require, save, sha, variant
from .matrix import cases, inspect, instrument, paired, start


def capture(job):
    case,source,index = job
    image = variant(index)
    folder = OUT/"synchrony"/case/str(index)
    folder.mkdir(parents=True,exist_ok=True)
    path = folder/"probe.lua"
    # On fast-forward Mesen may suppress drawing if less than 10 ms elapsed
    # between publications. Capture real data at StartFrame just before the
    # renderer makes that decision. This never advances emulated time.
    draw = read(HERE/"pictures.lua").split("local function run(")[0]
    prepare = """
emu.addEventCallback(function()
    local n=frame+1
    if n%300>=298 or n%300==0 then
        record("before",n,hex(0,131072),sample(emu.memType.snesVideoRam,65536))
    end
end,emu.eventType.startFrame)
"""
    body = read(ROOT/"english/finale.lua").replace("LAST","5000").replace('screen("f"..n)','draw("f"..n)')
    body,source = paired(draw+prepare+body,source)
    path.write_text(instrument(body))
    trace = survey._capture(image,path,folder,scenario=case,fixture=True,timeout=240,**source)
    clean,audit = inspect(trace,image)
    rows,pics = routes.read(clean,case,5000,hires=True)
    require(len(pics)==16 and sum(r[1]=="before" for r in rows)==48,"Missing snapshots")
    return dict(audit=audit,trace=sha(clean.encode()),frames={k:sha(v) for k,v in pics.items()})


def main():
    start()
    jobs = [(j[1],j[4],i) for j in list(cases())[:3] for i in (-1,3)]
    with ThreadPoolExecutor(3) as pool:
        results = list(pool.map(capture,jobs))
    report = {}
    for j,a,b in zip(jobs[::2],results[::2],results[1::2]):
        report[j[0]] = [a,b]
        print(j[0],[k for k in a["frames"] if a["frames"][k]!=b["frames"][k]])
    save(OUT/"synchrony.json",report)
    require(all(a==b for a,b in report.values()),"Synchronized RGB discrepancy")
    print("PASS 48 synchronous finale samples")


if __name__=="__main__":
    main()
