-- Forest checkpoint and Commander activation from the sibling commander probe.
frame=9800
local function put(a,v) emu.write(a,v&255,emu.memType.snesWorkRam) end
hook(0x00FF00,function()
    local f=assert(io.open(os.getenv("HOME").."/seed.mss","rb"))
    emu.loadSavestate(f:read("*all"))
    f:close()
end)
local active,done=false,false
local seen={}
local function sample(pc,op)
    if not active or seen[pc] then return end
    seen[pc]=true
    local s=emu.getState()
    record("cpu",pc,op,s["cpu.ps"],s["cpu.dbr"],s["cpu.d"],s["cpu.a"],
           s["cpu.x"],s["cpu.y"],s["cpu.sp"])
end
hook(0xc21e08,sample,0xc23fff)
local function state(pc)
 record("orders",pc,b(0xf329),b(0x926),b(0x927),w(0x950),b(0xf4a2),w(0x2014),w(0x2314),hex(0x153d,15),b(0x94b),w(0x929),w(0x938),hex(0x1588,15),w(0x9a2),b(0x14f8))
end
hook(0xc20bcf,function(pc)
 if done then return end
 active=true
 state(pc) put(0xf329,0) state(1)
end)
for _,addr in ipairs({0xc21e08,0xc21e3b,0xc2271d,0xc2289a,0xc2326c,0xc234bb,0xc228f8,0xc229eb,0xc22c6f,0xc22cd9,0xc22b64,0xc22bb3,0xc22bda,0xc234e3,0xc260ca,0xc2da2e,0xc2004f}) do
 hook(addr,function(pc)
  if active then state(pc) end
 end)
end
hook(0xc0b013,function(pc)
 if active then
   state(pc)
   record("field",pc,b(0xf329),w(0xd0a7),w(0xf002),b(0xf4a2))
   active=false done=true
 end
end)
local function control(f)
 if done then return end
 if f>=10560 and f<10564 and route~="command" then
    return ({back="b",escape="r",items="right"})[route]
 end
 if f<10500 and f%30<4 or f>=10560 and f%60<4 then return "a" end
end
run(12700,control,function(n)
 if n%300==0 then state(0) end
end)
