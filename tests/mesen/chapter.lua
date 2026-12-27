-- Controller-only follow-through on the two openings still in dialogue
-- at the main grid probe's cutoff. Sample field and army services.
local slot=assert(({mikhail=2,monika=6})[route])
local seen={}
local function sample(pc,op)
 if seen[pc] then return end
 seen[pc]=true
 local s=emu.getState()
 record("cpu",pc,op,s["cpu.ps"],s["cpu.dbr"],s["cpu.d"],s["cpu.a"],s["cpu.x"],s["cpu.y"],s["cpu.sp"])
end
hook(0xc30000,sample,0xc3ffff)
hook(0xc0b000,sample,0xc0ffff)
hook(0xc01b4c,function(pc) record("request",pc,w(0x8d),b(0xf000),w(0xd0a7),ptr(0x78)) end)
local function status(pc)
 record("chapter",pc,b(0xf000),w(0xd51b),ptr(0x78),w(0xd0a7),b(0x76),b(0xf319),w(0x130d),b(0xf4a3))
end
for _,at in ipairs({0xc30000,0xc3431b,0xc20000}) do hook(at,status) end
local function script(pc)
 local s=emu.getState()
 record("dispatch",pc,s["cpu.x"],s["cpu.y"],w(0x3c4))
end
for _,at in ipairs({0xc3bb38,0xc3bb3d,0xc3bbe9}) do hook(at,script) end
run(slot==2 and 17600 or 14900,function() return opening(slot,false) end,
 function(n) if n%200==0 then status(1) end end,function() status(0) end)
