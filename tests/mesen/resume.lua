-- FE interrupts replace the stacked PC, then return through a WRAM vector.
-- Observe the next opcode in the cartridge as well as both stack frames.
do
    local pending=false
    hook(0xc00000,function(pc,op)
        if pending then
            pending=false
            local s=emu.getState()
            record("land",pc,op,s["cpu.sp"],s["cpu.ps"],s["cpu.a"],s["cpu.x"],s["cpu.y"],
                   s["cpu.dbr"],s["cpu.d"])
        end
        if pc==0xfeb884 then pending=true end
    end,0xffffff)
    for _,address in ipairs({0xfea032,0xfea0b1,0xfeb859,0xfeb884}) do
        hook(address,function(pc)
            local s=emu.getState()
            local sp=s["cpu.sp"]
            record("resume",pc,sp,b(sp+1),ptr(sp+2),ptr(0x9fa),s["cpu.ps"],s["cpu.a"],
                   s["cpu.x"],s["cpu.y"],s["cpu.dbr"],s["cpu.d"])
        end)
    end
end
