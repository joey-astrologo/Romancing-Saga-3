-- A common early state for animated comparisons, before the first input.
local captured=false
hook(0x00ff07,function()
    if frame==60 and not captured then
        captured=true
        record("boot",ptr(0x1300),b(0xf30d),b(0x76))
        local f=assert(io.open(os.getenv("HOME").."/state.mss","wb"))
        f:write(emu.createSavestate())
        f:close()
    end
end)
run(61,function() end)
