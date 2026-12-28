"""Additional private screen samples along the model-checked routes."""
from concurrent.futures import ThreadPoolExecutor
from PIL import Image
from ..scenarios import (cases,ROOT,OUT,BASE,carts,sha,encoded,survey,routes,
                         fusion,orders,court_driver,government,require)

FRAMES={
    "gear/wear":(8100,8300,8400,8500,8700),
    "items/group":(8100,8300,8500,8700),
    "overflow/maximum":(8100,8300,8500,8700),
    "court/tax":(8000,8200,8400,8600,8800,9000,9300,9800),
    "orders/start":(7970,8100,8400,8800,9200),
    "orders/guide":(8230,8360,8480,8580,8660,8750,8840),
    "orders/prep":(8230,8360,8440,8600),
    "strategy/army_win":(1450,2000,2600,3200,4000),
    "strategy/army_loss":(1450,2000,2600,3200,4000),
    "lessons/none":(1200,1500,1700,1950,2150),
    "lessons/galaxy":(1200,1500,1700,1950,2150),
    "lessons/zweig":(1400,1700,2000,2300),
}
PHOTO="""
local captures={FRAMES}
local function snapExtra(n)
    if not captures[n] then return end
    local raw=emu.getScreenBuffer()
    local colors={}
    for i,v in ipairs(raw) do colors[i]=string.format("%06X",v&0xffffff) end
    record("screen","frame"..n,table.concat(colors))
end
"""


def capture(job):
    side,(topic,case,end,check,room)=job
    key=topic+"/"+case
    image=carts()[side]
    folder=OUT/"illustrations"/sha(image)/topic/case
    folder.mkdir(parents=True,exist_ok=True)
    script=folder/"probe.lua"
    shared=(ROOT/"tests/mesen/routes.lua").read_text()
    requested={t+step for t in FRAMES[key] for step in range(-2,3)}
    frames=",".join(f"[{n}]=true"for n in sorted(requested))
    shared=shared.replace("local function run(",PHOTO.replace("FRAMES",frames)+"local function run(")
    shared=shared.replace("if observe then","snapExtra(frame)\n        if observe then")
    body=(ROOT/f"tests/mesen/{topic}.lua").read_text()
    if topic=="court":
        body=court_driver(body,image)
        check=government
    if topic=="orders":
        check=orders
    if topic=="lessons"and case!="zweig":
        body=body.replace("0xfc73c3,0x7414","0x7303a8,0x04ae")
        check=fusion
    script.write_text(shared+"\n"+body)
    seed=(BASE/side/"room/katarina/8100/state.mss").read_bytes()if room else None
    trace=survey._capture(image,script,folder,scenario=case,fixture=topic!="gear",seed=seed,timeout=240)
    rows,pics=routes.read(trace,case,end,hires=True)
    check(case,[r for r in rows if r[1]!="screen"],image)
    require(set(pics)=={f"frame{n}"for n in requested},"Incomplete screen set")
    for name,data in pics.items():
        if int(name[5:]) not in FRAMES[key]:
            continue
        size=(256,239)if len(data)==256*239*3 else (512,478)
        Image.frombytes("RGB",size,data).save(folder/f"{name}.png")
    return key,{k:sha(v)for k,v in pics.items()}


def run():
    jobs=[c for c in cases()if "/".join(c[:2])in FRAMES]
    with ThreadPoolExecutor(2)as pool:
        rows={s:dict(pool.map(capture,[(s,c)for c in jobs]))for s in ("blackberry","english")}
    require(set(rows["english"])==set(FRAMES),"Missing visual route")
    nearby=rows
    rows={side:{k:{"frame"+str(n):pics["frame"+str(n)] for n in FRAMES[k]}
                for k,pics in cases.items()} for side,cases in nearby.items()}
    delta={k:[name for name,v in pictures.items()if rows["blackberry"][k][name]!=v]
           for k,pictures in rows["english"].items()}
    drift={}
    for k,frames in delta.items():
        for name in frames:
            for s,t in (("blackberry","english"),("english","blackberry")):
                matches=[offset for offset in (-2,-1,1,2)
                         if nearby[t][k]["frame"+str(int(name[5:])+offset)]==rows[s][k][name]]
                if not matches:
                    drift.setdefault(k,[]).append([name,s])
    report=dict(rom=sha(carts()["english"]),screens=rows,differences=delta,
                nearby=nearby,without_match=drift)
    print("No exact adjacent image",drift)
    (OUT/"illustrations.json").write_bytes(encoded(report))
    print("Sampled",sum(map(len,FRAMES.values())),"frames per side. Raw differences",delta)


if __name__=="__main__":
    run()
