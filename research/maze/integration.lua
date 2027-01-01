-- Native field cue requests and interrupt service, without hooks that write state.
local entry=nil
local function eligible()
    return frame>=900 and ptr(0x1300)==0xff00b1
end
hook(0xc0e9fb,function()
    if eligible() then record("cue",w(0xd0a7),w(0xd51b),emu.getState()["cpu.a"]&255) end
end)
hook(0xff00b1,function()
    if eligible() then entry=emu.getState().masterClock end
end)
hook(0xff030c,function()
    if not entry then return end
    local s=emu.getState()
    record("irq",w(0xd0a7),s.masterClock-entry,s["ppu.scanline"],b(0x84))
    entry=nil
end)
local rangeFrames,timeFrames,observed=0,0,0
local function monitor(n)
    if n<900 then return end
    local s=emu.getState()
    assert(s["ppu.rangeOver"]~=nil and s["ppu.timeOver"]~=nil)
    observed=observed+1
    if s["ppu.rangeOver"] or s["ppu.timeOver"] then
        record("limit",w(0xd0a7),ptr(0x1300),s["ppu.rangeOver"] and 1 or 0,s["ppu.timeOver"] and 1 or 0)
    end
    if s["ppu.rangeOver"] then rangeFrames=rangeFrames+1 end
    if s["ppu.timeOver"] then timeFrames=timeFrames+1 end
end
local function report()
    record("totals",observed,rangeFrames,timeFrames,w(0xd0a7),b(0xf4f3),b(0x76))
end
