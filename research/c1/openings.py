"""Observe the exact 16 KiB demonstration alone on eight paired Mesen starts."""
from concurrent.futures import ThreadPoolExecutor
from english.exchange import ACTORS, ALT, WHEN
from tools import survey
from tools.review import exchange
from . import OUT, require, save, sha, variant
from .matrix import instrument, inspect, paired, start
from .reserve import TRIAL, probe


def observe(job):
    i,image,side = job
    n = ALT.get(i,WHEN[i])
    folder = OUT/"openings"/str(i)/side
    folder.mkdir(exist_ok=True,parents=True)
    script = folder/"probe.lua"
    body,source = paired(f"""
run({n},function() return opening({i},false) end,nil,function()
    record("field",b(0xf000),w(0xd0a7),w(0xd9aa),w(0xd9ac),b(0x76))
    record("memory",hex(0,131072),sample(emu.memType.snesVideoRam,65536),
           sample(emu.memType.snesSaveRam,8192))
    local bytes={{}}
    for p={TRIAL[0]},{TRIAL[1]-1} do
        bytes[#bytes+1]=string.format("%02X",emu.read(p,emu.memType.snesPrgRom))
    end
    record("trial",table.concat(bytes))
end)
""",{})
    script.write_text(instrument(body))
    trace = survey._capture(image,script,folder,scenario=str(i),timeout=180,**source)
    clean,audit = inspect(trace,image)
    field,memory,trial,done = clean.splitlines()
    a,b = TRIAL
    require(trial.startswith(f"trial {n} ") and bytes.fromhex(trial.split()[2])==image[a:b],
            "Wrong trial backing after reset state load")
    place = {2:"court",7:"room"}.get(i,"forest")
    area,x,y,*_ = exchange.PLACES[place]
    require(field==f"field {n} {ACTORS[i]:X} {area:X} {x:X} {y:X} 0" and done==f"DONE {n} {i}" and
            memory.startswith(f"memory {n} ") and
            [len(x) for x in memory.split()[2:]]==[262144,131072,16384],"Wrong field for "+str(i))
    return dict(audit=audit,state=sha((field+"\n"+memory).encode()),frames=n)


def main():
    start()
    images = (variant(-1),probe())
    jobs = [(i,image,str(side)) for i in range(8) for side,image in enumerate(images)]
    with ThreadPoolExecutor(4) as pool:
        result = list(pool.map(observe,jobs))
    require(result[::2]==result[1::2],"Opening divergence")
    save(OUT/"openings.json",dict(images=list(map(sha,images)),results=result[::2]))
    print("PASS eight paired field arrivals on trial slice")


if __name__=="__main__":
    main()
