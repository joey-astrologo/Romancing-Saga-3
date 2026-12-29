"""Controller-only 8D1 link with 8C1 CPU and DMA monitors, independent of later hooks."""
from concurrent.futures import ThreadPoolExecutor

from english.build import shared
from english.exchange import ACTORS, ALT, WHEN
from research.c1 import save
from research.c1.matrix import instrument, inspect
from tools import survey
from tools.cartridge import require, sha
from tools.review.exchange import PLACES
from enhanced import layout, OUT, START, MEDIA

BASE = OUT/"tests/boundary"


def identity():
    parts,english = layout.sections(shared())
    plan = layout.Planner(parts)
    plan.place("EnhancedModule",START,b"RS3E\0\0\0\x80ENGLISH\0","enhanced/asm/identity.asm",
               "Enhanced identity and services",256)
    image,ledger = plan.link()
    layout.audit(image,ledger,english,plan.changes)
    return image


def observe(job):
    i,image = job
    n = ALT.get(i,WHEN[i])
    folder = BASE/str(i)
    folder.mkdir(exist_ok=True,parents=True)
    script = folder/"probe.lua"
    script.write_text(instrument(f"""
hook(0x00ff00,function()
    assert(emu.getMemorySize(emu.memType.snesSaveRam)=={MEDIA})
    for i=0,{MEDIA-1} do emu.write(i,255,emu.memType.snesSaveRam) end
end)
run({n},function() return opening({i},false) end,nil,function()
    record("field",b(0xf000),w(0xd0a7),w(0xd9aa),w(0xd9ac),b(0x76))
    record("save",sample(emu.memType.snesSaveRam,{MEDIA}))
end)
"""))
    trace = survey._capture(image,script,folder,scenario=str(i),timeout=180,fixture=True)
    clean,audit = inspect(trace,image)
    field,raw,done = clean.splitlines()
    place = {2:"court",7:"room"}.get(i,"forest")
    area,x,y,*_ = PLACES[place]
    require(field==f"field {n} {ACTORS[i]:X} {area:X} {x:X} {y:X} 0" and
            done==f"DONE {n} {i}",f"Opening {i}: {field}")
    require(bytes.fromhex(raw.split()[2])==bytes([255])*MEDIA,"Unexpected SRAM store")
    return dict(audit=audit,frames=n,field=field)


def main():
    image = identity()
    require(sha(image)=="9bc6f9852963c903a6071f4ee97bc665b8bbf43a582c70be7e86d2a09de5a0fc",
            "Changed identity-only control")
    with ThreadPoolExecutor(4) as pool:
        runs = list(pool.map(observe,[(i,image) for i in range(8)]))
    save(BASE/"result.json",dict(image=sha(image),runs=runs))
    print("PASS eight Enhanced identity openings",sum(r["frames"] for r in runs),"frames")


if __name__=="__main__":
    main()
