"""Optional diagnostic of turbo frame skipping. See synchrony for the exact gate."""
from concurrent.futures import ThreadPoolExecutor
from tools import routes, survey
from . import HERE, OUT, ROOT, read, require, save, sha, variant
from .matrix import cases, inspect, instrument, paired, start


def capture(job):
    case,source,points,index = job
    image = variant(index)
    folder = OUT/"adjacent"/case/str(index)
    folder.mkdir(parents=True,exist_ok=True)
    path = folder/"probe.lua"
    anchors = ",".join(str(p) for p in points)
    draw = read(HERE/"pictures.lua").split("local function run(")[0]
    body = read(ROOT/"english/finale.lua").replace("LAST","5000").replace(
        'if n==logo or (n<5000 and n%300==0) then screen("f"..n) end',
        'for _,p in ipairs({'+anchors+'}) do if math.abs(n-p)<=6 then draw("f"..n) end end')
    body,source = paired(draw+body,source)
    path.write_text(instrument(body))
    trace = survey._capture(image,path,folder,scenario=case,fixture=True,timeout=240,**source)
    clean,audit = inspect(trace,image)
    rows,pics = routes.read(clean,case,5000,hires=True)
    require(len(pics)==13*len(points),"Short RGB sample")
    return rows,audit,{int(k[1:]):sha(v) for k,v in pics.items()}


def main():
    start()
    displays = read(OUT/"displays.json")
    jobs = []
    for _,case,_,_,source,_ in list(cases())[:3]:
        # Always retest the original mismatches. Add new events observed on
        # either the current stock/stock or the stock/substitution pair.
        points = {1800,2100,2700,3300,4500,4800}
        for run in displays[case].values():
            points.update(int(k[1:]) for k in run["unmatched"])
        jobs.extend((case,source,sorted(points),i) for i in (-1,3))
    with ThreadPoolExecutor(3) as pool:
        results = list(pool.map(capture,jobs))
    report = {}
    for j,a,b in zip(jobs[::2],results[::2],results[1::2]):
        require(a[:2]==b[:2],"Adjacent CPU or DMA difference")
        group = {}
        for p in j[2]:
            frames = range(p-6,p+7)
            matches = [(i,k) for i in frames for k in frames if a[2][i]==b[2][k]]
            group[p] = dict(common=len({a[2][i] for i,k in matches}),
                            aligned=sum(i==k for i,k in matches),
                            nearest=min((abs(i-k) for i,k in matches),default=None))
        report[j[0]] = group
    save(OUT/"adjacent.json",report)
    missed = [(case,p) for case,v in report.items() for p,r in v.items() if not r["common"]]
    print("Adjacent groups",sum(len(v) for v in report.values()),"without common frames",missed)


if __name__=="__main__":
    main()
