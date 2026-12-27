local seen={}
hook(0xC00000,function(pc,op)
    if seen[pc] then return end
    seen[pc]=true
    local s=emu.getState()
    record("cpu",pc,op,s["cpu.ps"],s["cpu.dbr"],s["cpu.d"],s["cpu.a"],
           s["cpu.x"],s["cpu.y"],s["cpu.sp"])
end,0xC0FFFF)
hook(0xC01B4C,function() record("event",w(0x8D),ptr(0x78),b(0x77),b(0xD519),w(0xD0A7)) end)
local function snap()
    record("field",w(0xD0A7),w(0xD9AA),w(0xD9AC),w(0xD93F),w(0xD941),b(0x76),
           w(1),w(0xD002),hex(0xD99A,64),hex(0xD0A6,16),hex(0xD93F,16),
           hex(0xFE00,5),hex(0xD8E6,16),b(0xD519),b(0xD519+1),w(0xD51B))
end
local last=assert(({stairs=9800,wall=8140,north=8180})[route])
run(last,controller,function(f) snap() end)
