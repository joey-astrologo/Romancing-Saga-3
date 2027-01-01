-- Cold Continue, then a queued native battle. Capture the first five
-- headers untouched. From then on back up one turn and reselect. Change
-- only the name index of the last battle actor before the native lookup.
local function put(a,v) emu.write(a,v,emu.memType.snesWorkRam) end
local index,pending,shot = 1,nil,0
hook(0xc237a2,function()
    local actor=w(0x9b8)
    if frame>=2260 and actor==0x2480 and index<=40 then
        put(actor,index)
        index=index+1
    end
    if frame<2260 or actor==0x2480 then pending=b(actor) end
end)
hook(0xc237cf,function()
    if not pending then return end
    local n=b(0x980)*32
    assert(n>=32 and n<=256)
    record("header",pending,ptr(0x9aa),hex(0x8440,n),hex(0x8640,n))
    shot = frame+22
end)
local function observe(n)
    if n==930 then
        assert(w(0xd0a7)==769 and b(0xf319)==5 and b(0xf200)==16 and b(0xd6bd)==255)
        put(0xd6bb,2) put(0xd6bc,0) put(0xd6bd,0x19) put(0xd6be,0x40)
        put(0xd6bf,0xff) put(0xd6c0,0) put(0xd6cd,0xff) put(0xd6ce,0) put(0xd0a4,0)
    end
    if n==shot then
        screen(tostring(pending))
        pending=nil
    end
end
run(7900,function(n) return keys[n] end,observe,function() assert(index==41) end)
