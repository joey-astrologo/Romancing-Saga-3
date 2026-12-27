-- Trace the indirect transfers and the input/output contract of C0:7132.
local pending
hook(0xC05210,function() assert(not pending) end)
hook(0xC0536A,function()
    local s=emu.getState()
    pending={0x7022,s["cpu.x"],s["cpu.y"]}
end)
for _,site in ipairs({0xC053CB,0xC053FF}) do
    hook(site,function()
        local s=emu.getState()
        pending={0x70AA,s["cpu.x"],s["cpu.y"]}
    end)
end
hook(0xC05E1F,function(pc)
    if pending then
        record("task",pending[1],pending[2],pending[3],b(0xD9B9+pending[3]),pc)
        pending=nil
    end
end,0xC07021)
for _,site in ipairs({0xC07132,0xC0719B}) do
    hook(site,function(pc)
        local y=emu.getState()["cpu.y"]
        record("step",pc,y,w(0xD9AA+y),w(0xD9AC+y),w(0xD9BD+y),w(0xD9BF+y),
               b(0xD9C1+y),b(0xD9C2+y),w(0xD0C9),w(0xD0CB),w(0x16))
    end)
end
run(9800,controller)
