-- Controller route only. Include dispatched entries and cursor decisions.
local home=os.getenv("HOME")
local log=assert(io.open(home.."/survey.tsv","w"))
local control=dofile(home.."/julian.lua")
local frame=0
local function b(a) return emu.read(a,emu.memType.snesWorkRam) end
local function w(a) return b(a)+256*b(a+1) end
local function read(a) return emu.read(a,emu.memType.snesMemory) end
local function observe(pc)
    local s=emu.getState()
    -- Deferred actions survive a frame. At their dispatch the active
    -- operand is the indexed queue word. DP 8D is now shared scratch.
    local operand=w(0x8D)
    if pc==0xC0B05D or pc==0xC0B1C2 then operand=w(0xD6BD+s["cpu.y"]) end
    log:write(string.format("%d %06X %04X %04X %04X %04X %02X %04X %02X %02X %06X %04X %04X %02X %02X %04X\n",
        frame,pc,s["cpu.a"],s["cpu.x"],s["cpu.y"],s["cpu.sp"],s["cpu.ps"],w(0xD51B),
        b(0x76),b(0x77),w(0x78)+65536*b(0x7A),w(0x7B),operand,b(0xD3BF),b(0xD3C1),w(0xD6BB)))
end
local hooks={}
local function hook(a)
    if hooks[a] then return end
    hooks[a]=true
    emu.addMemoryCallback(observe,emu.callbackType.exec,a,a,emu.cpuType.snes,emu.memType.snesMemory)
end
for p=0xC03AD6,0xC03BF0,2 do hook(0xC00000+read(p)+256*read(p+1)) end
for _,p in ipairs({0x1B22,0x1B4C,0x1B93,0x1BC6,0x1BDA,0x1BDD,0x1C29,0x1C45,0x1C68,
    0x1C7A,0x1C7E,0x1C9C,0x2B6C,0x2E8C,0x2EC4,0x2F46,0x2F8C,0x2FA5,0x2FF0,
    0x3756,0x377B,0x3783,0xAF91,0xB05D,0xB1C2}) do hook(0xC00000+p) end
-- A pulse at 1290 can precede the first wait by one repeat sample.
-- Shift just this pulse four frames into the wait on both timings.
emu.addEventCallback(function()
    if frame>=1290 and frame<1298 then
        if frame>=1294 then emu.setInput({a=true},0) end
    else control(frame) end
end,emu.eventType.inputPolled)
emu.addEventCallback(function()
    frame=frame+1
    if frame==3400 then log:write("DONE ",frame,"\n") log:close() emu.stop(0) end
end,emu.eventType.endFrame)
