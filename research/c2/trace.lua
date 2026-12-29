-- Prefix provides symbol addresses, pause/fault configuration and disposable I/O.
local log=file("trace","w")
local function note(...)
    log:write(table.concat({...}," "),"\n")
end
local w=emu.memType.snesWorkRam
local cpu=emu.cpuType.snes
local function hook(addr,f)
    emu.addMemoryCallback(f,emu.callbackType.exec,addr,addr,cpu,emu.memType.snesMemory)
end
local boot,active,finished,low,high=1,false,false,8192,-1
local function state(kind)
    local t=emu.getState()
    note(kind,t.masterClock,t["cpu.cycleCount"],t.clockRate,t["cpu.a"],t["cpu.x"],
         t["cpu.y"],t["cpu.sp"],t["cpu.ps"],t["cpu.dbr"],t["cpu.d"],t["cpu.k"])
end
hook(BeginProof,function()
    active=true
    state("begin")
end)
hook(EndProof,function()
    state("end")
    active=false
    finished=true
end)
local function fault(at)
    if boot==1 and inject==at then
        local byte=emu.read(position,s)
        emu.write(position,byte~mask,s)
        note("inject",at,position,byte,emu.read(position,s))
    end
end
hook(InvalidationCheck,function() fault(-1) end)
hook(StepHit,function()
    local stage=emu.read(15,w)
    note("stage",stage,emu.getState().masterClock)
    fault(stage)
    if pause==stage then finished=true end
end)
emu.addMemoryCallback(function(a,v)
    note("store",a,v)
end,emu.callbackType.write,0,32767,cpu,s)
emu.addMemoryCallback(function(a,v)
    if active then
        if a<=201 then high=math.max(high,a)
        elseif a>=0x1f00 and a<0x2000 then low=math.min(low,a)
        else note("unexpected",a,v) end
    end
end,emu.callbackType.write,0,131071,cpu,w)
emu.addEventCallback(function()
    if not finished then return end
    local name=boot==1 and "boot" or "reset"
    dump(name,w,8194)
    dump(name..".srm",s,#seed)
    note(name,high,low)
    log:flush()
    if boot==2 then
        log:close()
        emu.stop(0)
    else
        -- Only change the request in the private harness ROM. Reselect from
        -- persistent bytes on an actual reset, with no second transaction.
        emu.write(0x4d4300,0,emu.memType.snesPrgRom)
        boot,active,finished,low,high=2,false,false,8192,-1
        emu.reset()
    end
end,emu.eventType.endFrame)
