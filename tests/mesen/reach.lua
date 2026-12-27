-- Additional native ranges for the integration survey. Prepend to a
-- measured route, preserving its controls and timing. Deduplicate by PC.
do
    local hit, indirect = {}, {}
    local function first(pc,op)
        if op==0xFC or op==0x7C then
            local s=emu.getState()
            local x=s["cpu.x"]
            if not indirect[pc] then indirect[pc]={} end
            if not indirect[pc][x] then
                indirect[pc][x]=true
                record("index",pc,x)
            end
        end
        if hit[pc] then return end
        hit[pc]=true
        local s=emu.getState()
        record("reach",pc,op,s["cpu.ps"],s["cpu.dbr"],s["cpu.d"],s["cpu.a"],
               s["cpu.x"],s["cpu.y"],s["cpu.sp"])
    end
    hook(0x7E0000,first,0x7FFFFF)
    hook(0x000000,first,0x001FFF)
    hook(0x800000,first,0x801FFF)
    if route=="army_win" or route=="pair" then hook(0xC30000,first,0xC3FFFF) end
    if route=="normal" or route=="pair" then hook(0xC10000,first,0xC1FFFF) end
    if route=="normal" then
        hook(0xC60000,first,0xC6FFFF)
        hook(0xFF0000,first,0xFFFFFF)
    end
end
