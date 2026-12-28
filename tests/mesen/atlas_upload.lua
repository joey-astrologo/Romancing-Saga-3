-- Timed atlas, using the same room and action as extra_menus.lua.
frame=7800
local staged=false
hook(0x00ff00,function()
    local f=assert(io.open(os.getenv("HOME").."/seed.mss","rb"))
    emu.loadSavestate(f:read("*all"))
    f:close()
end)
hook(0xc0b013,function()
    if staged or frame<7805 or b(0xd6b9)~=0 or b(0xd6bd)~=255 then return end
    staged=true
    local function put(a,v) emu.write(a,v,emu.memType.snesWorkRam) end
    put(0xd6bd,0x17) put(0xd6be,0x64) put(0xd6bf,255) put(0xd6c0,0)
    put(0xd6bb,2) put(0xd6bc,0) put(0x1311,0) put(0x1318,0)
    put(0xef00,1) put(0xf4e8,(b(0xf4e8)&240)|4)
end)
local function capture(pc)
    assert(staged)
    local t={}
    for a=0xc000,0xd69f do
        t[#t+1]=string.format("%02X",emu.read(a,emu.memType.snesVideoRam))
    end
    record("tiles",pc,table.concat(t))
end
hook(0xc5046b,capture)
hook(0xc5046f,capture)
hook(0xc50475,capture)
run(8500,function() end)
