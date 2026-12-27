-- Isolated WRAM fixtures at TickEventVm. No ROM writes, no save or input
-- beyond Julian's opening. One real instruction per case, with the result
-- sampled before the caller resumes. Forced indices are not gameplay routes.
local home=os.getenv("HOME")
local log=assert(io.open(home.."/survey.tsv","w"))
local control=dofile(home.."/julian.lua")
local frame,index,busy=0,0,false
local ram=emu.memType.snesWorkRam
local function b(a) return emu.read(a,ram) end
local function w(a) return b(a)+256*b(a+1) end
local function put(a,v) emu.write(a,v%256,ram) end
local function word(a,v) put(a,v) put(a+1,v//256) end
local function ptr(a,v) word(a,v) put(a+2,v//65536) end
-- ID, cursor, end, selection, rows, argument
local cases={
    {0x074,0xFA289E,0x289E}, -- empty, return into suspended 800
    {0x033,0xFA14C5,0x14D2,0,3},
    {0x033,0xFA14C5,0x14D2,255,3},
    {0x5F8,0xFBA60C,0xA624,1,3},
    {0xA77,0xFC9D5B,0x9D83,5,6},
    {0xA77,0xFC9D5B,0x9D83,6,7},
    {0xA8F,0xFCA19F,0xA1C7,6,7},
    {0x528,0xFB640D,0x6453,0,2},
    {0x528,0xFB640D,0x6453,255,2},
    {0x414,0xFB0F3C,0x0F4B,0,0,0},
    {0x414,0xFB0F3C,0x0F4B,0,0,1},
    {0x414,0xFB0F3C,0x0F4B,0,0,99},
    {0x800,0xFC0806,0x08EF,0,0,0xAB},
    {0x800,0xFC0806,0x08EF,0,0,0xBA},
    {0x800,0xFC0812,0x08EF,0,0,0xBA},
    {0x800,0xFC0812,0x08EF,0,0,0xAB}
}
local function setup()
    if frame<772 or busy or index>=#cases then return end
    index=index+1
    busy=true
    local t=cases[index]
    put(0x76,1) put(0x77,1) put(0xD516,0)
    word(0xD51B,t[1]) ptr(0x78,t[2]) word(0x7B,t[3])
    ptr(0xD51D,0xFC0806) word(0xD520,0x08EF)
    put(0xD3BF,t[4] or 0) put(0xD3C1,t[5] or 0)
    if t[1]==0x414 then
        put(0xEF01,0x35)
        for i=0,31 do word(0xF32A+i*2,0x0101) end
        if t[6]~=1 then word(0xF32A,256*t[6]+0x35) end
    elseif t[1]==0x800 then put(0xF482,t[6]) end
end
local function result()
    if not busy then return end
    busy=false
    log:write(string.format("%d %04X %06X %04X %02X %04X %04X %04X\n",index,w(0xD51B),
        b(0x7A)*65536+w(0x78),w(0x7B),b(0x77),w(0xD6BB),w(0xD6BD),w(0xF32A)))
    word(0xD6BB,0) put(0xD6BD,255)
    if index==#cases then log:write("DONE ",index,"\n") log:close() emu.stop(0) end
end
local function hook(pc,fn)
    emu.addMemoryCallback(fn,emu.callbackType.exec,pc,pc,emu.cpuType.snes,emu.memType.snesMemory)
end
hook(0xC01B93,setup)
hook(0xC006B6,result)
emu.addEventCallback(function() control(frame) end,emu.eventType.inputPolled)
emu.addEventCallback(function()
    frame=frame+1
    if frame>950 then emu.stop(1) end
end,emu.eventType.endFrame)
