-- No writes. Follow grid input through the first chapter fork.
local slot=assert(({julian=0,thomas=1,mikhail=2,khalid=3,sarah=4,ellen=5,monika=6,katarina=7})[route])
-- FC1943 can arrive on either side of 9800. Preserve the scene there
-- and continue through FC1950 into the middle of the following wait.
local last=({mikhail=6400,katarina=7800,monika=9825})[route] or 9800
local function state(pc)
 record("scene",pc,w(0xd51b),ptr(0x78),b(0x76),w(0xd0a7),b(0xf319),
        b(0xf000),w(0xd9aa),w(0xd9ac),hex(0xf000,24),hex(0xf4a0,16))
end
local seen={}
local function sample(pc,op)
 if seen[pc] then return end
 seen[pc]=true
 local s=emu.getState()
 record("cpu",pc,op,s["cpu.ps"],s["cpu.dbr"],s["cpu.d"],s["cpu.a"],s["cpu.x"],s["cpu.y"],s["cpu.sp"])
end
hook(0xc50000,sample,0xc5ffff)
hook(0xff5b57,sample,0xff70ff)
hook(0xc00079,sample,0xc0017c)
hook(0xc01b4c,function(pc) record("request",pc,w(0x8d),b(0xf000),w(0xd0a7),ptr(0x78)) end)
hook(0xc01bc6,function(pc)
 local p=ptr(0x78)
 local function bus(a) return emu.read(a,emu.memType.snesMemory,false) end
 record("step",p,bus(p),bus(p+1),w(0xd51b),w(0xd0a7),b(0xf319))
end)
for _,at in ipairs({0xff5b57,0xc50003,0xc00156,0xc20000,0xc30000}) do hook(at,state) end
local prev
run(last,function() return opening(slot,false) end,function(n)
 local current=w(0xd0a7)*65536+b(0x76)*256+b(0xf319)
 if n>=900 and prev~=current then state(1) prev=current end
 if slot==6 and n==9800 then state(2) end
 if n==1620 then screen("opening") end
end,function() state(0) end)
