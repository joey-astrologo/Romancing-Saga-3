"""Run the original three-save route with a 32 KiB board and synthetic guard bytes."""
from concurrent.futures import ThreadPoolExecutor
from tools import survey
from tools.review import cores as retro, exchange, platforms
from . import OUT, layout, require, save, sha, seal, variant
from .pages import PAGE, boot, cores, pattern
from .matrix import instrument, inspect

KEYS = platforms.buttons(7,8100,10180)
SEED = bytes([255])*PAGE+pattern("guard")[PAGE:]


def play(job):
    name,core,mode,index = job
    clone = bytearray(variant(index))
    for p in layout.HEADERS:
        clone[p+40] = 5
    image = seal(clone)
    if mode=="mesen":
        folder = OUT/"controller"/name/str(index)
        folder.mkdir(exist_ok=True,parents=True)
        script = folder/"probe.lua"
        controls = ",".join(f'[{f}]="{k}"' for f,k in KEYS.items())
        body = """
local keys={KEYS}
hook(0x00ff00,function()
    local f=assert(io.open(os.getenv("HOME").."/seed.mss","rb"))
    local data=f:read("*a") f:close()
    assert(emu.getMemorySize(emu.memType.snesSaveRam)==#data)
    for i=1,#data do emu.write(i-1,data:byte(i),emu.memType.snesSaveRam) end
end)
run(10180,function(f) return keys[f] end,nil,function()
    record("save",sample(emu.memType.snesSaveRam,32768))
end)
"""
        script.write_text(instrument(body.replace("KEYS",controls)))
        trace = survey._capture(image,script,folder,fixture=True,seed=SEED,timeout=180)
        clean,_ = inspect(trace,image)
        raw, = [bytes.fromhex(r.split()[2]) for r in clean.splitlines() if r.startswith("save ")]
    else:
        keys = {n:1<<retro.KEYS.index(key) for n,key in KEYS.items()}
        _,files = boot(core,mode,image,SEED,keys=keys)
        raw, = [v for k,v in files.items() if k.endswith((".srm",".ram"))]
    require(raw[:2]==b"\xff\x02" and raw[PAGE:]==SEED[PAGE:],name+" cursor or high SRAM changed")
    for i in range(3):
        exchange.stored(raw[:PAGE],i)
    print(name,index,sha(raw)[:10],flush=True)
    return dict(image=sha(image),save=sha(raw),core=sha(core.read_bytes()))


def main():
    jobs = [(*c,i) for c in cores() if c[0] in ("mesen","sfc","accuracy-metadata","bsnes") for i in (-1,3)]
    with ThreadPoolExecutor(4) as pool:
        results = list(pool.map(play,jobs))
    save(OUT/"play.json",{j[0]+"/"+str(j[3]):r for j,r in zip(jobs,results)})
    require(all(a["save"]==b["save"] for a,b in zip(results[::2],results[1::2])), "Save mismatch")


if __name__=="__main__":
    main()
