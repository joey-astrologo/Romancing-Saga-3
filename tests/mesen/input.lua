-- Real controller samples. Switch to a held-button experiment after
-- the opening has selected Julian. Never change controller WRAM directly.
local home=os.getenv("HOME")
local control=dofile(home.."/julian.lua")
local log=assert(io.open(home.."/survey.tsv","w"))
local frame,shift=0,nil
local function byte(a) return emu.read(a,emu.memType.snesWorkRam) end
local function word(a) return byte(a)+256*byte(a+1) end
local function on(pc)
    -- Synchronize to the first pad sample after the transition. Store
    -- physical frames in the trace so the checker can verify the anchor.
    if not shift and pc==0xFF0376 and frame>853 then
        assert(frame==1034 or frame==1035)
        shift=frame-1034
    end
    local s=emu.getState()
    log:write(string.format("%d %06X %04X %04X %02X %04X %04X %04X %04X %04X %04X\n",
        frame,pc,s["cpu.sp"],word(1),byte(0xD001),word(0xD002),word(0xD004),
        word(0xD51B),word(0x78),s["cpu.a"],word(0x14)))
end
for _,pc in ipairs({0xFF0376,0xC0088B,0xC008A2,0xC008B8,0xC008C5,
                      0xC00092,0xC000DA,0xC00176,0xC006AA,0xC006D6,0xC006EB}) do
    emu.addMemoryCallback(on,emu.callbackType.exec,pc,pc,emu.cpuType.snes,emu.memType.snesMemory)
end
emu.addEventCallback(function()
    local tick=frame-(shift or 0)
    if tick<1040 then control(frame)
    else emu.setInput({a=tick>=1090 and tick<1155,b=tick>=1150 and tick<1160},0) end
end,emu.eventType.inputPolled)
emu.addEventCallback(function()
    frame=frame+1
    if frame==1190+(shift or 0) then
        log:write("DONE ",frame,"\n")
        log:close()
        emu.stop(0)
    end
end,emu.eventType.endFrame)
