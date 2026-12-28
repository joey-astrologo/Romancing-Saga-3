-- Cold title loop and early exit. Timing landmarks from the sibling's
-- prologue and attract probes. Do not write to the cartridge or WRAM.
local id,at,count=0,0,0
local seen={}
local function sample(pc,op)
 if seen[pc] then return end
 seen[pc]=true
 local s=emu.getState()
 record("cpu",pc,op,s["cpu.ps"],s["cpu.dbr"],s["cpu.d"],s["cpu.a"],s["cpu.x"],s["cpu.y"],s["cpu.sp"])
end
hook(0xff3423,sample,0xff70ff)
hook(0xc00079,sample,0xc0017c)
hook(0xc01b4c,function(pc)
 id,at=w(0x8d),frame
 if id==0x805 then count=count+1 end
 record("request",pc,id,w(0xd0a7),ptr(0x78))
end)
hook(0xc01bc6,function(pc)
 local p=ptr(0x78)
 local function bus(a) return emu.read(a,emu.memType.snesMemory,false) end
 record("step",p,bus(p),bus(p+1),w(0xd51b),w(0xd0a7),b(0xf319))
end)
for _,at in ipairs({0xc000c4,0xc000da,0xff3423,0xff3935,0xff3970,0xc20000,0xc30000,0xff5b57}) do
 hook(at,function(pc) record("show",pc,id,ptr(0x78),w(0x7b),w(0xd0a7),w(0x1306)) end)
end
local skip=route=="skip"
run(skip and 3200 or 18000,function(f) if skip and f>=2500 and f<2504 then return "start" end end,
 function(n)
 if id==0x805 and (n==at+480 or n==at+500) then
  -- Two visits to the same moving panel can render the identical frame.
  -- Keep the historical +480 checkpoint and sample a second phase on each visit.
  record("wave",count,n-at,b(0xd77c),b(0xd77d),b(0xd780),w(0xd781),w(0xd949))
  screen(string.format("805-%d%s",count,n==at+480 and "" or "-late"))
 elseif id>=0x806 and id<=0x808 and n==at+480 then
  screen(string.format("%03X-%d",id,count))
 end
 if n>=477 and n<=483 then
  record("scroll",w(0xd941))
  screen("shore"..n)
 end
end)
