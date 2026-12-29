"""Production-path write trace, staged power cuts, real reset and cold reload."""
from concurrent.futures import ThreadPoolExecutor
from research.c2.model import STAGES
from enhanced import OUT, NAME
from .media import fixture, cold, inspect, page, require, pp, route
from .boards import save_keys
from .probe import run


def symbols():
    return {name:int(addr.replace(":",""),16) for addr,name in (
        row.split() for row in (OUT/(NAME+".sym")).read_text().split("[labels]")[1].splitlines() if row)}


MONITOR = """
local pause,fault,checkpoint,step,verify=PARAMS
local count,steps,stopped,reset,clock=0,0,false,false,nil
local ro=emu.memType.snesPrgRom
local lo,audio,nmi,irq,dma,wait=0x2000,0,0,0,0,0
local old0,old1=emu.read(checkpoint,ro),emu.read(checkpoint+1,ro)
local function active() return clock and not reset and steps<11 end
local function inject()
    local p=0x3000+80
    emu.write(p,emu.read(p,sram)~1,sram)
    record("fault",steps)
end
hook(0xc5ed20,function(pc)
    cpu(pc)
    clock=emu.getState().masterClock
end)
hook(0xc5ed24,function(pc)
    cpu(pc)
    record("returned",emu.getState().masterClock-clock,b(0x1f9f),b(0x64d))
end)
hook(step,function()
    if stopped then return end
    steps=steps+1
    record("cut",steps,count,emu.getState().masterClock-clock)
    if fault==steps then inject() end
    if pause==steps then
        -- Stop on the next instruction after the counter increments. Restore
        -- the private emulator ROM before issuing a real reset on endFrame.
        emu.write(checkpoint,0x80,ro)
        emu.write(checkpoint+1,0xfe,ro)
        stopped=true
    end
end)
hook(verify,function()
    if fault==-1 then
        emu.write(0x3fff,0xa5,sram)
        record("fault",steps)
    end
end)
emu.addMemoryCallback(function(a,v)
    count=count+1
    record("store",a,v)
end,emu.callbackType.write,0,32767,emu.cpuType.snes,sram)
emu.addMemoryCallback(function(a,v)
    if active() then lo=math.min(a,lo) end
end,emu.callbackType.write,0x1f00,0x1f7f,emu.cpuType.snes,emu.memType.snesWorkRam)
hook(0xc5f3c5,function() if active() then nmi=nmi+1 end end)
hook(0x004200,function(a,v) if active() then irq=irq|v end end,nil,emu.callbackType.write)
hook(0x00420b,function() if active() then dma=dma+1 end end,nil,emu.callbackType.write)
hook(0x002140,function() if active() then audio=audio+1 end end,0x002143,emu.callbackType.write)
hook(0x00ff00,function()
    if reset then record("reset",count) end
end)
"""
RESET = """
if stopped and not reset then
    reset=true
    record("halted",b(0x1e0f),count)
    emu.write(checkpoint,old0,ro)
    emu.write(checkpoint+1,old1,ro)
    emu.reset()
end"""
FINISH = 'record("metrics",lo,nmi,irq,dma,audio,count,b(0x1f9e))'


def trace(pause=0,fault=0,self_start=False):
    syms = symbols()
    params = (pause,fault,syms["Checkpoint"],syms["Step"],syms["InvalidationCheck"])
    seed = fixture()
    buttons = save_keys() | (pp.pulse({1540:"start",1610:"start"}) if pause else {})
    name,end = f"stage{pause}fault{fault}",1840 if pause else 1670
    if self_start:
        name = "self"+name
        t,buttons = route(7,0,0)
        end = t+920
    rows,out = run(name,end,buttons,
                   MONITOR.replace("PARAMS",",".join(map(str,params))),finish=FINISH,seed=seed,observe=RESET)
    def vals(tag):
        return [[int(v,16) for v in row[2:]] for row in rows if row[0]==tag]
    cuts = vals("cut")
    stores = [(a-0x314000,v) for a,v in vals("store")]
    stats, = vals("metrics")
    n = pause or (1 if fault==-1 else 8 if 1<=fault<=8 else 10 if fault else 11)
    require([r[:2] for r in cuts]==list(map(list,enumerate(list(STAGES.values())[:n],1))),
            f"Checkpoint sequence {cuts}")
    addrs = [0x3fff,*range(0x3000,0x4000)]
    expected = 1 if fault==-1 else list(STAGES.values())[n-1]
    require([a for a,v in stores]==addrs[:expected],f"Store order {len(stores)} {expected}")
    require((len(stores)<1 or stores[0][1]==0) and (len(stores)<4097 or stores[-1][1]==165),"Markers")
    model = bytearray(seed)
    for a,v in stores:
        model[a] = v
    if fault:
        require(len(vals("fault"))==1,"Missed fault")
        if fault==-1:
            model[0x3fff] = 165
        else:
            model[0x3050] ^= 1
    require(model==out and stats[6]==0xa7 and 0x1f00<=stats[0]<=0x1f7f,"Media or stack")
    if pause:
        require(vals("halted")==[[pause,expected]] and vals("reset")==[[expected]],"No real reset")
    else:
        result, = vals("returned")
        require(bool(result[1])==bool(fault) and bool(result[2])!=bool(fault),"False status")
        before,after = vals("cpu")
        require(before[5:]==after[5:],"Unrestored DBR, D or stack")
        if not fault:
            require(stats[1]>0 and stats[3]==3*stats[1],"Menu NMI or DMA scheduling")
    committed = n>=10 and not fault
    if committed:
        inspect(page(out,0,1),0,1,self_start)
    w = cold(out,7)
    require(w[0x1f93]==(2 if self_start and committed else 0),"Unexpected restart after reset")
    require(w[0x1f84]==(0x70 if committed else 0x60),"Wrong page recovered")
    require(w[0x1e30]==(2 if not committed and expected else 1) and not w[0x1e1a],"Wrong slot isolation")
    print("reset",pause,"fault",fault,"bytes",expected,"stats",stats,"last",cuts[-1][-1])
    return out


def main():
    with ThreadPoolExecutor(4) as pool:
        good = trace()
        jobs = [pool.submit(trace,p) for p in range(1,12)]
        jobs.extend(pool.submit(trace,0,f) for f in (-1,4,8,9,10))
        jobs.extend(pool.submit(trace,p,0,True) for p in (9,10))
        for j in jobs:
            j.result()
        for j in jobs[9:11]:
            # NPC timers in FB00+ can advance between independent cold boots.
            # The complete bus stream of each boot was compared above.
            a,b = page(good,0,1),page(j.result(),0,1)
            require(a[:58]==b[:58] and a[60:58+0x79b]==b[60:58+0x79b]
                    and a[0xae4:4090]==b[0xae4:4090],"Different carry state")


if __name__=="__main__":
    main()
