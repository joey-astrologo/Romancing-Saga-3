-- One line per queue mutation or dispatch, sampled before the instruction.
local home=os.getenv("HOME")
local log=assert(io.open(home.."/survey.tsv","w"))
local control=dofile(home.."/julian.lua")
local frame,paused=0,false
local function b(a) return emu.read(a,emu.memType.snesWorkRam) end
local function w(a) return b(a)+256*b(a+1) end
local function observe(pc)
    local s=emu.getState()
    local x,y=s["cpu.x"],s["cpu.y"]
    local off=(pc==0xC0B05D or pc==0xC0B1C2) and y or 0
    log:write(string.format("%d %06X %04X %04X %04X %04X %02X %04X %04X %04X %02X %04X %02X %04X %04X\n",
        frame,pc,s["cpu.a"],x,y,s["cpu.sp"],s["cpu.ps"],w(0xD6BB),w(0xD6BD+off),
        w(0xD6CD+off),b(0x76),w(0xD51B),b(0x77),w(0x8D),w(0x78)))
    if pc==0xC026C9 and w(0xD51B)==0x846 then paused=true end
end
for _,pc in ipairs({0xC0AF91,0xC0B012,0xC0B05D,0xC0B1C2,0xC0B02F,0xC0B04C,
       0xC01B22,0xC01B4C,0xC026C9,0xC0B847,0xC0B1B6,0xC0C109}) do
    emu.addMemoryCallback(observe,emu.callbackType.exec,pc,pc,emu.cpuType.snes,emu.memType.snesMemory)
end
emu.addEventCallback(function() control(frame) end,emu.eventType.inputPolled)
emu.addEventCallback(function()
    frame=frame+1
    if frame>=1600 then emu.stop(1)
    elseif paused then log:write("DONE ",frame,"\n") log:close() emu.stop(0) end
end,emu.eventType.endFrame)
