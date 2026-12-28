-- Trace the first 256 table reads and each pre-loop seed write.
local draws=0
hook(0x362,function(_,v)
    if draws>0 then return end
    local s=emu.getState()
    record("seed",s["cpu.k"],s["cpu.pc"],v,w(0x10),b(0xf53c))
end,nil,emu.callbackType.write)
hook(0xc32303,function(pc)
    if draws<256 then
        draws=draws+1
        record("rng",b(0x362),emu.getState()["cpu.x"],b(0x361))
    end
end)
for _,pc in ipairs({0xc35c4a,0xc35c54,0xc35c58,0xc35c5c}) do
    hook(pc,function(a)
        local s=emu.getState()
        record("scaled",a,ptr(0x358)+s["cpu.y"],s["cpu.a"]&255,b(0x362),b(0x361),b(0x363))
    end)
end
