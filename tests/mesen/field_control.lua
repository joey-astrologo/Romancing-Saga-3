-- No WRAM injection. Start at Katarina's first controllable room.
frame=7800
hook(0x00FF00,function()
    local f=assert(io.open(os.getenv("HOME").."/seed.mss","rb"))
    emu.loadSavestate(f:read("*all"))
    f:close()
    record("room",b(0xF000),b(0x76),w(0xD0A7),w(0xD9AA),w(0xD9AC),w(0xF31A))
end)
local function controller(f)
    if route=="stairs" then
        if f<7824 then return "down" end
        if f<7930 then return "left" end
        if f<8100 then return "down" end
        if f<8224 then return "left" end
        if f<8300 then return "down" end
        if f>=9000 and f<9040 then return "up" end
        if f>=9200 and f<9260 then return end
        if f%30<4 then return "a" end
    elseif route=="wall" then
        if f<7900 then return "right" end
        if f>=7920 and f<8000 then return "left" end
        if f>=8030 and f<8100 then return "up" end
    elseif route=="north" then
        if f<7840 then return "up" end
        if f==7860 or f==7861 or f==8030 or f==8031 then return "a" end
    end
end
