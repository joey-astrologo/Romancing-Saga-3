-- Start the regular stairs transition and substitute only the new map ID.
local staged=false
hook(0xc03c3d,function()
    if not staged then
        record("from",w(0xd0a7))
        emu.write(0xd0a7,0x75,emu.memType.snesWorkRam)
        emu.write(0xd0a8,0x01,emu.memType.snesWorkRam)
        staged=true
    end
end)
for _,pc in ipairs({0xc0439d,0xc04405,0xc04451,0xc04463,0xc04467,0xc0447e,0xc04807}) do
    hook(pc,function(a)
        record("cells",a,w(0xd0a7),w(0xd0d1),w(0xd0cd),ptr(0x8d),w(0x1c),ptr(0xb7))
    end)
end
hook(0xf4bdde,function(a) record("stream",a) end,0xf4be9b,emu.callbackType.read)
run(8550,controller)
