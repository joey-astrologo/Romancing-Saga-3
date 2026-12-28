-- Same AE4 entry as the pair fixture. No writes after the initial redirect.
local started,cast=false,false
hook(0xc01bc6,function()
    if not started and ptr(0x78)==0xfc142e then
        local function put(a,v) emu.write(a,v,emu.memType.snesWorkRam) end
        put(0x78,0x1a) put(0x79,0xb0) put(0x7a,0xfc)
        put(0x7b,0xfe) put(0x7c,0xb0) put(0xd51b,0xe4) put(0xd51c,0xa)
        started=true
        put(0xf319,2) put(0xf483,(b(0xf483)&15)|0xc0)
        cast=true
    end
end)
local stage=0
hook(0xea9ff8,function()
    assert(cast and stage==0)
    local s=emu.getState()
    record("before",s["cpu.a"],s["cpu.x"],s["cpu.y"],hex(0x52b6,0x3000))
    stage=1
end)
hook(0xea9ffc,function()
    assert(stage==1)
    record("after",hex(0x52b6,0x3000))
    stage=2
end)
hook(0xeaa005,function()
    assert(stage==2)
    local data={}
    for i=0x8000,0xafff do
        data[#data+1]=string.format("%02X",emu.read(i,emu.memType.snesVideoRam))
    end
    record("display",table.concat(data))
    stage=3
end)
run(7000,function() if not started then return opening(0,false) end end)
