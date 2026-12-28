-- Count actual reads, grouping by 16-byte line with a sample caller.
local function observe(first,last)
    local seen={}
    hook(first,function(address)
        local block=address&0xfffff0
        if seen[block] then return end
        seen[block]=true
        local cpu=emu.getState()
        record("read",block,cpu["cpu.k"]*65536+cpu["cpu.pc"])
    end,last,emu.callbackType.read)
end
observe(0xfd0000,0xfd027f)
observe(0xfef800,0xfefbff)
observe(0xfdf800,0xfdfd45)
observe(0xec0000,0xec7fff)
observe(0xfab204,0xfab24f)
-- Check every access, including unaligned high bytes at the boundary.
hook(0xfd0140,function(address)
    local cpu=emu.getState()
    record("second",address,cpu["cpu.k"]*65536+cpu["cpu.pc"],
           ptr(cpu["cpu.d"]+0x75)+cpu["cpu.y"],cpu["cpu.ps"])
end,0xfd027f,emu.callbackType.read)
