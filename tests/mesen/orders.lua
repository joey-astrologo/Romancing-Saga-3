-- Training options. Use the idle field dispatcher to queue AAE directly.
frame=7800
local function put(a,v) emu.write(a,v&255,emu.memType.snesWorkRam) end
hook(0x00FF00,function()
    local f=assert(io.open(os.getenv("HOME").."/seed.mss","rb"))
    emu.loadSavestate(f:read("*all"))
    f:close()
end)
local seen={}
local function sample(pc,op)
    if seen[pc] then return end
    seen[pc]=true
    local s=emu.getState()
    record("cpu",pc,op,s["cpu.ps"],s["cpu.dbr"],s["cpu.d"],s["cpu.a"],
           s["cpu.x"],s["cpu.y"],s["cpu.sp"])
end
local started=false
local function state(pc)
 record("training",pc,w(0xd51b),ptr(0x78),b(0x76),w(0xd3c1),b(0xf4a3),b(0xfac9),w(0x600))
end
hook(0xc0b013,function(pc)
 if started or frame<7805 or b(0xd6b9)~=0 or b(0xd6bd)~=255 then return end
 started=true
 state(pc)
 put(0xd6bd,10) put(0xd6be,0xae) put(0xd6bf,255) put(0xd6c0,0) put(0xd6bb,2) put(0xd6bc,0)
end)
hook(0xc01b4c,function(pc) record("request",pc,w(0x8d)) end)
hook(0xc01b4c,function(pc,op) if started then sample(pc,op) end end,0xc03ad5)
hook(0xc0b92c,sample,0xc0ba9f)
hook(0xc30000,sample,0xc3008c)
hook(0xc3431b,sample,0xc34397)
hook(0xc50003,state)
hook(0xc30000,function(pc)
 state(pc)
 record("scenario",pc,b(0x130d),b(0x130e))
end)
local function control(f)
 if f<7980 or f%60>=4 then return end
 if route=="start" then return "a" end
 if f<8040 or f<8100 and route~="prep" or f<8160 and route=="standby" then return "down" end
 if f<=8163 or route=="guide" and f<8880 and b(0x76)~=0 then return "a" end
 if route=="prep" then return "b" end
end
run(9300,control,function(n) if n%60==0 then state(0) end end)
