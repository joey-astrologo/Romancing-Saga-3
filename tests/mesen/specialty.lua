-- Julian begins at row zero. One Up wraps to the last specialty.
local function state(pc)
    record("preview",pc,b(0x3d86),b(0xf309),b(0xf030),b(0xf048),
           hex(0xf018,6),hex(0xf025,12),b(0xf052),b(0xf002))
end
for _,pc in ipairs({0xc5959f,0xc59645,0xc59664,0xc59667,0xc59693,0xc596de,0xc00156}) do
    hook(pc,state)
end
hook(0x7ef030,function(a,v)
    local s=emu.getState()
    if frame>=695 then record("store",s["cpu.k"] or 0,s["cpu.pc"],v) end
end,nil,emu.callbackType.write)
hook(0xc01b4c,function(pc) record("request",pc,w(0x8d)) end)
run(1620,function(f)
    if route=="wrap" and f>=705 and f<709 then return "up" end
    return opening(0,false)
end,nil,function() state(0) end)
