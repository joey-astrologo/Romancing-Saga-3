-- Observe turn order and HP changes before the existing enemy HP fixture.
local cursor=0
local aligned={DRAWS}
hook(0xc21df4,function(pc)
    cursor=cursor+1
    local k=aligned[cursor]
    record("toss",pc,w(0x914),w(0xf014),hex(0x2000,1280))
    if k then put(0x914,k) put(0x915,k>>8) end
end)
hook(0x7e0950,function(a,v)
    if frame>=3700 then
        record("result",a,v,w(0x914),hex(0x2000,1280))
    end
end,nil,emu.callbackType.write)
