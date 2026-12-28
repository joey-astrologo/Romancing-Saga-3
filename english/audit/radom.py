"""Distinguish the nested strategy fixture from both ordinary victory routes."""
from concurrent.futures import ThreadPoolExecutor
from tools import survey,routes
from ..build import ROOT,OUT,encoded,read,require,sha
from ..journeys import ENDS,keys,platforms,play,carts

WATCH="""
hook(0x532d00,function(pc)
    record("guard",pc,ptr(0x78),w(0x7b),b(0x77),w(0xd51b))
end)
hook(0xc02095,function(pc)
    record("speaker",pc,ptr(0x78))
end)
"""


def nested(side):
    image=carts()[side]
    folder=OUT/"radom"/sha(image)
    folder.mkdir(exist_ok=True,parents=True)
    probe=folder/"probe.lua"
    source=ROOT/"tests/mesen"
    body=(source/"strategy.lua").read_text().replace("run(4400",WATCH+"\nrun(4400")
    probe.write_text((source/"routes.lua").read_text()+"\n"+body)
    trace=survey._capture(image,probe,folder,scenario="army_win",fixture=True)
    rows,_=routes.read(trace,"army_win",4400)
    guards=[r[2:]for r in rows if r[1]=="guard"]
    require(guards==[(0x532d00,0xfc3107,0x31d8,1,0xb40)] and
            not any(r[1]=="speaker" and r[3]==0x532800 for r in rows) and
            any(r[1]=="event" and 0xfc3109<=r[4]<0xfc31d8 for r in rows),"Nested strategy guard")
    return dict(hash=sha(trace.encode()),guards=guards)


def normal(job):
    side,slot=job
    end=ENDS[slot]
    data=play(carts()[side],end,keys(slot),[*range(6500,end,125),end],[*range(7000,end,500),end])
    observations=[]
    for frame,w in sorted(data["ram"].items()):
        event=platforms.word(w,0xd51b)
        pc=int.from_bytes(w[0x78:0x7b],"little")
        if event!=0xb40 or not w[0x76]:
            continue
        limit=platforms.word(w,0x7b)
        require(not 0xfc3109<=pc<0xfc31d8 and w[0x77]==0,"Ordinary Japanese speech")
        if 0x532800<=pc<0x532a6c:
            require(limit==0x2a6c,"Unexpected translated bound")
        observations.append([frame,pc,limit])
    require(any(p==0xfc3106 and q==0x31d8 for _,p,q in observations) and
            sum(0x532800<=p<0x532a6c for _,p,q in observations)>=4 and
            observations[-1][1]==0x532a66,"Ordinary speech handoff")
    return dict(cache=data["cache"],positions=observations)


def run():
    slots=read(OUT/"coverage.json")["slots"]
    require(slots["85B"]["from"]==["AAC"] and slots["85B"]["destination"]==0x532800,
            "Review the caller and Radom context")
    with ThreadPoolExecutor(2)as pool:
        results={s:dict(diagnostic=nested(s),routes=list(pool.map(normal,[(s,2),(s,3)])))
                 for s in ("blackberry","english")}
    for a,b in zip(results["blackberry"]["routes"],results["english"]["routes"]):
        require(a["positions"]==b["positions"],"Changed speech")
    (OUT/"radom.json").write_bytes(encoded(results))
    print("PASS both normal Radom routes and the rejected nested entry")


if __name__=="__main__":
    run()
