-- Same controller opening as the survey. Save before Julian's first battle.
local saved=false
hook(0x00FF07,function()
    if frame==9800 and not saved then
        saved=true
        record("forest",b(0xF000),b(0x76),w(0xD0A7),w(0xD9AA),w(0xD9AC),b(0xF319),w(0xF014))
        local state=assert(io.open(os.getenv("HOME").."/state.mss","wb"))
        state:write(emu.createSavestate())
        state:close()
    end
end)
run(9801,function() return opening(0,false) end)
