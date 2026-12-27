-- Save at an actual NMI entry, after the room story and before movement.
local saved=false
hook(0x00FF07,function()
    if frame==7800 and not saved then
        saved=true
        record("room",b(0xF000),b(0x76),w(0xD0A7),w(0xD9AA),w(0xD9AC),w(0xF31A))
        local state=assert(io.open(os.getenv("HOME").."/state.mss","wb"))
        state:write(emu.createSavestate())
        state:close()
    end
end)
run(7801,function() if frame<7800 then return opening(7,false) end end)
