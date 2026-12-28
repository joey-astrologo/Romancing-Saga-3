"""Verify the training menu in its inherited AAC choice context."""
from concurrent.futures import ThreadPoolExecutor
from .pictures import PHOTO,ROOT,BASE,OUT,sha,carts,survey,routes,require,encoded
from PIL import Image


def capture(job):
    side,case=job
    image=carts()[side]
    folder=OUT/"soldier"/sha(image)/case
    folder.mkdir(parents=True,exist_ok=True)
    script=folder/"probe.lua"
    shared=(ROOT/"tests/mesen/routes.lua").read_text()
    times=(8120,8140,8180,8200,8240,8260,8300,8320) if case=="standby" else (8140,8200,8260,8320)
    frames=",".join(f"[{n}]=true"for n in times)
    shared=shared.replace("local function run(",PHOTO.replace("FRAMES",frames)+"local function run(")
    shared=shared.replace("if observe then","snapExtra(frame)\n        if observe then")
    body=(ROOT/"tests/mesen/orders.lua").read_text().replace("put(0xd6be,0xae)","""put(0xd6be,0xac)
 for _,i in ipairs({0x88,0xa5,0x80,0xb3}) do
   local p=0xf46a+i//2
   put(p,(b(p)&(i%2==0 and 15 or 240))+(i==0xb3 and 1 or 0))
 end
 """)
    body=body.replace("local function control(f)", """local function control(f)
 if f>=7980 and f<7984 then return "a" end
 f=f-180""")
    script.write_text(shared+"\n"+body)
    seed=(BASE/side/"room/katarina"/("" if side=="japanese" else "8100")/"state.mss").read_bytes()
    trace=survey._capture(image,script,folder,scenario=case,fixture=True,seed=seed,timeout=240)
    rows,pics=routes.read(trace,case,9300,hires=True)
    requests=[r[3] for r in rows if r[1]=="request"]
    require(requests==[0xaac,0xaae]+dict(start=[0xaaf],prep=[0xab0],guide=[],standby=[])[case],
            "Soldier dispatch")
    state=[r for r in rows if r[1]=="training"][-1]
    japanese=side=="japanese"
    dest=dict(prep=(0xfca7ea,0xfca7ea),start=(0x73026b,0xfca74b),
              standby=(0x731435,0xfca686),guide=(0x7315e9,0xfca700))
    require(state[4:7]==(dest[case][japanese],int(case=="start"),0x804 if japanese else 0x904),
            "Training result")
    require([r[3:]for r in rows if r[1]=="scenario"]==([(128,2)] if case=="start" else []),
            "Training battle")
    result=dict(requests=requests,final=state,trace=sha(trace.encode()))
    if case=="standby" and not japanese:
        masks=set()
        highlights={}
        for j,t in enumerate(times):
            raw=pics["frame"+str(t)]
            img=Image.frombytes("RGB",(256,239),raw)
            ink={(x,y) for y in range(120,192) for x in range(256)
                 for r,g,b in [img.getpixel((x,y))] if r==255 and b==g}
            require(len(ink)==1311,"Training menu ink")
            masks.add(sha(encoded(sorted(ink))))
            active={p for p in ink if img.getpixel(p)[1]!=255}
            row=j//2
            if active:
                require(active=={p for p in ink if 127+16*row<=p[1]<141+16*row}
                        and len(active)==[350,342,381,238][row],"Training row alignment")
                highlights[row]=[t,sha(raw)]
            img.save(folder/f"frame{t}.png")
        require(len(masks)==1 and len(highlights)==4,"Training highlight sequence")
        result.update(mask=masks.pop(),highlights=highlights)
    return result


def run():
    jobs=[(s,c) for c in ("standby","start","prep","guide") for s in carts()]
    with ThreadPoolExecutor(2)as pool:
        results={s+"/"+c:v for (s,c),v in zip(jobs,pool.map(capture,jobs))}
    require(results["english/standby"]["mask"]==results["blackberry/standby"]["mask"],
            "Changed training text")
    (OUT/"soldier.json").write_bytes(encoded(dict(rom=sha(carts()["english"]),routes=results)))
    print("PASS AAC to AAE, all four inherited highlight masks and twelve dispatch tests")


if __name__=="__main__":
    run()
