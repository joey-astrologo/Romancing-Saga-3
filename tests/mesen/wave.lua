-- Attract sequence, no buttons, fixtures or WRAM changes.
local active=false
hook(0xc01bc6,function()
    local p=ptr(0x78)
    if p>=0xfc0cb9 and p<=0xfc0cc1 then
        active=p==0xfc0cbd
        record("request",p,b(0xf319),w(0xd0a7))
    end
end)
local function state(pc)
    if active then
        record("wave",pc,b(0x1306),b(0x141a),w(0x1436),hex(0x145d,14),w(0x153a),b(0x914),b(0xf319))
    end
end
for _,pc in ipairs({0xc20000,0xc209f4,0xc20afe,0xc20b2f,0xc25338,0xc253d5,0xc253db,0xc2f57f,0xc2f5b1}) do
    hook(pc,state)
end
hook(0xfe8bbf,function(addr)
    if active then record("source",addr) end
end,0xfe8be0,emu.callbackType.read)
run(13400,function() end)
