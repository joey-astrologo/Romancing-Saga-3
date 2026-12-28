"""Trace the movie at its own VBlank and at each instruction checkpoint."""
from concurrent.futures import ThreadPoolExecutor
from .scenarios import HOME, ROOT, survey, routes, carts
from .exchange import save
from .build import require, sha, encoded

def timeline(key,end=14700):
    side,trial=key
    folder=HOME/"finale"/("clocks" if end==14700 else "extended")/str(trial)/side
    folder.mkdir(exist_ok=True,parents=True)
    probe=folder/"probe.lua"
    script=(ROOT/"tests/mesen/routes.lua").read_text()+"\n"+(ROOT/"english/finale.lua").read_text().replace("LAST","14700")
    probe.write_text(script.replace("run(14700",f"""
-- cold trial {trial}
local vbl=0
hook(0xeab2e3,function() vbl=vbl+1 end)
for _,a in ipairs({{0xea9601,0xeaadcc,0xfcb029,0xfcb02b}})do
 hook(a,function(pc)record("movie",pc,vbl)end)
end
hook(0xc01bc6,function(pc)
 if ptr(0x78)==0xfcb029 or ptr(0x78)==0xfcb02b then record("clock",ptr(0x78),vbl) end
end)
run(14700"""))
    if end!=14700:
        probe.write_text(probe.read_text().replace("run(14700","run("+str(end)))
    raw,_=save((7,"english"))
    trace=survey._capture(carts()[side],probe,folder,scenario="win",sram=raw,fixture=True,timeout=500)
    rows,pics=routes.read(trace,"win",end)
    return rows,pics


def cadence(rows):
    events=[r for r in rows if r[1] in ("clock","movie")]
    start,*middle,end=events
    require(start[1:]==("clock",0xfcb029,0) and end[1:]==("clock",0xfcb02b,10456),
            "Movie clock changed")
    require(len(middle)==750 and sum(r[2]==0xeaadcc for r in middle)==749 and
            sum(r[2]==0xea9601 for r in middle)==1,"Movie transitions")
    delay=middle[0][0]-start[0]-174
    require(delay in (0,1,2) and end[0]-start[0]-delay==10697,"Unknown startup or playback length")
    sequence=[[t-start[0]-delay,pc,count]for t,k,pc,count in events[1:]]
    return dict(lead=delay,begin=start[0],end=end[0],vbl=end[3],checkpoints=len(middle),
                timing=sha(encoded(sequence)))


def clocks(first,second):
    # Match all 750 samples, their frame spacing, the transfer count and
    # the return. Establish the exact 10,697-frame timing on both images.
    report={key:[cadence(rows)] for key,rows in zip(("japanese","english"),(first,second))}
    for trial in range(8):
        targets=[key for key,samples in report.items() if trial<(5 if key=="japanese" else 3) or not any(r["lead"]==0 for r in samples)]
        if not targets:
            break
        with ThreadPoolExecutor(2)as pool:
            pairs=pool.map(timeline,[(side,trial)for side in targets])
            for side,(rows,pics) in zip(targets,pairs):
                report[side].append(cadence(rows))
    require(all(any(s["lead"]==0 for s in rows) for rows in report.values()) and
            len({s["timing"]for samples in report.values()for s in samples})==1,
            "No common movie timing")
    return report
