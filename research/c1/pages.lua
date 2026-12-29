-- Test runner has no frontend save service. Bridge only the temporary seed.
local function file(name,mode)
    return assert(io.open(os.getenv("HOME").."/"..name,mode))
end
local f=file("seed","rb")
local seed=f:read("*a")
f:close()
local s=emu.memType.snesSaveRam
assert(emu.getMemorySize(s)==#seed)
for i=1,#seed do emu.write(i-1,seed:byte(i),s) end
local function dump(name,t,n)
    local a={}
    for i=0,n-1 do a[i+1]=string.char(emu.read(i,t)) end
    local h=file(name,"wb")
    h:write(table.concat(a))
    h:close()
end
local frames=0
emu.addEventCallback(function()
    frames=frames+1
    if frames==60 or frames==120 then
        local name=frames==60 and "boot" or "reset"
        dump(name,emu.memType.snesWorkRam,131072)
        dump(name..".srm",s,#seed)
        if frames==60 then emu.reset() else emu.stop(0) end
    end
end,emu.eventType.endFrame)
