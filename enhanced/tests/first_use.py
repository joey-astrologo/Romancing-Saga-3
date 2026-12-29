"""Unseeded Mesen install, arbitrary SRAM, refusal, power cuts and cold reload."""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from random import Random
import subprocess
import tempfile

from research.c1.pages import cores, mesen
from tools import persistence
from tools.mesen import environment
from enhanced import MEDIA, ROOT
from .boards import save_keys
from .media import cold, fixture, inspect, only, page, play, pp, require, route, select
from .power import symbols
from .probe import image, lua, run

T, OPEN = route(7)
OPEN = {f:k for f,k in OPEN.items() if f<T+380}
YES = pp.pulse({T+550:"left",T+613:"a"})
END = T+981
RANDOM = Random(13557).randbytes(MEDIA)


def check(out,slot=0,empty=0):
    raw = only(bytes([empty])*MEDIA,out,slot)
    require(inspect(raw,slot)[2]==7 and select(out)=={slot:raw},"First journal mismatch")
    cold(out,7,slot)


def fresh():
    # Real emulator persistence. No seed files, WRAM edits or Lua writes.
    with tempfile.TemporaryDirectory() as tmp:
        home = Path(tmp).resolve()
        cart,script = home/"cart.sfc",home/"test.lua"
        cart.write_bytes(image())
        env = environment(home,RS3_SURVEY_ROUTE="first")
        def boot(keys,end):
            script.write_text((ROOT/"tests/mesen/routes.lua").read_text()+"""
local mem=emu.memType.snesSaveRam
assert(emu.getMemorySize(mem)==32768)
local function save(name)
    local a={}
    for i=0,32767 do a[i+1]=string.char(emu.read(i,mem)) end
    local f=assert(io.open(os.getenv("HOME").."/"..name,"wb"))
    f:write(table.concat(a))
    f:close()
end
local keys="""+lua(keys)+f"""
run({end},function(i) return keys[i] end,function(i)
    if i==10 then save("initial") end
    if i=={T+510} then
        record("choice",b(0x1fb5),b(0x648))
        save("prompt")
    end
end,function() save("result") end)
""")
            r = subprocess.run([mesen(),"--testrunner","--timeout=140",cart,script],cwd=home,
                               env=env,capture_output=True,timeout=155)
            require(r.returncode==0,r.stdout[-400:])
            trace = (home/"survey.tsv").read_text()
            require(trace.endswith(f"DONE {end} first\n"),"Cold Mesen timeout")
            battery, = home.rglob("cart.srm")
            out = battery.read_bytes()
            require(out==(home/"result").read_bytes() and len(out)==MEDIA,"Disk mismatch")
            return (home/"initial").read_bytes(),out,trace

        require(not list(home.rglob("*.srm")),"Profile reuse")
        before,one,log = boot(OPEN|YES,END)
        require(len(set(before))==256 and before==(home/"prompt").read_bytes()
                and f"choice {T+510} 1 1" in log,"Expected untouched random RAM, default No")
        check(one)
        initial,two,_ = boot(save_keys(),1750)
        require(initial==one,"Cold frontend reload")
        inspect(only(one,two,0,1),0,1)
        cold(two,7)
        print("Fresh Mesen randomized boot, default No, save, cold disk reload and overwrite")


def loader(job):
    name,core,mode = job
    seed = Random(name).randbytes(MEDIA)
    data = play(END,OPEN|YES,seed=seed,core=core,mode=None if mode=="auto" else mode)
    check(data["save"])
    print("First save",name)


def refused():
    def replace(p,span):
        return RANDOM[:p]+span+RANDOM[p+len(span):]
    yield "mirror",RANDOM[:8192]*4
    yield "half",RANDOM[:16384]*2
    yield "sparse",replace(8192,bytes(4096))
    yield "torn",replace(8192+28,bytes(6))
    yield "foreign",replace(0x7000,b"RSX2")
    yield "old",replace(0x5000,b"RS3N\x04")
    yield "journal",replace(8192,page(fixture(),0))
    yield "damage",replace(8192,b"????"+page(fixture(),0)[4:])
    for i in range(3):
        raw = bytearray(inspect(page(fixture(),0),0))
        raw[:2] = persistence.checksum(raw,i).to_bytes(2,"little")
        yield "stock"+str(i),replace((0 if i!=1 else 24576)+2+2730*i,raw)


def refuse(case):
    name,seed = case
    # A surviving page makes Continue the initial selection. Load it,
    # then try saving back with the damaged guard still in place.
    if name=="journal":
        out = play(1420,save_keys(),[900,1400],seed=seed)
        require(out["ram"][900][0xf000]==7,"Lost surviving page")
        w = out["ram"][1400]
    else:
        out = play(END,OPEN|YES,[T+510,END],seed=seed)
        w = out["ram"][T+510]
    require(seed==out["save"] and w[0x1e1a] and w[0x1f9f] and not w[0x1fb5],
            "Expected first use refusal "+name)
    print("Refused",name)


def answer(key):
    out = play(END,OPEN|pp.pulse({T+550:key}),[T+510,END],seed=RANDOM)
    w = out["ram"][T+510]
    require(w[0x1fb5]==w[0x648]==1 and out["save"]==RANDOM and not out["ram"][END][0x1fb5],
            "Default No/cancel")
    print("Declined",key)


def stale():
    new = bytearray(RANDOM)
    new[14] ^= 1
    obs = f"if n=={T+513} then emu.write(14,{new[14]},sram) end"
    log,out = run("changeDuringConfirmation",END,OPEN|YES,seed=RANDOM,observe=obs,
                  finish='record("result",b(0x1f9f),b(0x64d))')
    require(new==out and log[0][2:]==["1","0"],"Changed board accepted")
    print("Refused stale confirmation")


def fault():
    pc = symbols()["ClearWord"]+5
    require(image()[pc:pc+2]==b"\xb7\x00","Missing readback")
    body = f"hook({pc},function() emu.write(32767,1,sram) end)"
    log,out = run("firstReadbackFault",END,OPEN|YES,body,seed=RANDOM,
                  finish='record("result",b(0x1f9f),b(0x64d))')
    require(out==bytes(15)+b"\xa9"+RANDOM[16:-2]+b"\0\1" and log[0][2:]==["1","0"],
            "Missed first-use write failure")
    check(play(END,OPEN|YES,seed=out)["save"])
    print("Clear fault stopped, later retry succeeded")


def interrupt(stage):
    label,visit = [("MarkSetup",5),("ClearBank",1),("ClearBank",3),("FinishSetup",1)][stage]
    pc = symbols()[label]
    body = f"""
local pc={pc}
local rom=emu.memType.snesPrgRom
local x,y=emu.read(pc,rom),emu.read(pc+1,rom)
local hits,wait,reset=0,false,false
hook(pc,function()
    hits=hits+1
    if hits=={visit} then
        emu.write(pc,0x80,rom)
        emu.write(pc+1,0xfe,rom)
        wait=true
    end
end)
hook(0x00ff00,function() if reset then record("reset") end end)
"""
    observe = """
if wait then
    emu.write(pc,x,rom)
    emu.write(pc+1,y,rom)
    reset,wait=true,false
    emu.reset()
end"""
    keys = OPEN|YES|pp.pulse({T+855:"start",T+912:"start"})
    log,out = run(f"resetSetup{stage}",END,keys,body,observe=observe,seed=RANDOM)
    require([row[0] for row in log]==["reset"] and out!=RANDOM,"No initialization reset")
    if stage:
        n = [0,32768,16384,16][stage]
        require(out==bytes(15)+b"\xa9"+RANDOM[16:n]+bytes(MEDIA-n),"Wrong erase frontier")
    else:
        require(out==RANDOM[:8]+bytes(8)+RANDOM[16:],"Marker interrupted")
    data = play(END,OPEN|YES,[T+510],seed=out)
    require(data["media"][T+510]==out and data["ram"][T+510][0x648]==1,"Missing new consent")
    check(data["save"])
    print("Restarted safely",label,visit)


def main():
    jobs = [j for j in cores() if j[0]!="mesen" and not j[0].endswith("-auto")]
    require(len(jobs)==8,"Missing loader")
    with ThreadPoolExecutor(4) as pool:
        runs = [pool.submit(fresh),pool.submit(stale),pool.submit(fault)]
        runs.extend(pool.submit(loader,j) for j in jobs)
        runs.extend(pool.submit(interrupt,i) for i in range(4))
        runs.extend(pool.submit(answer,k) for k in ("a","b"))
        runs.extend(pool.submit(refuse,c) for c in refused())
        for r in runs:
            r.result()
    for i in (1,2):
        keys = OPEN|YES|pp.pulse({T+316:"down" if i==1 else "up"})
        check(play(END,keys,seed=RANDOM)["save"],i)


if __name__=="__main__":
    main()
