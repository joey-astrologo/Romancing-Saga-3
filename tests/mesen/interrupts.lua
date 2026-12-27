-- Controller-only opening. Log interrupt frames and transfer descriptors.
-- No DMA payload, screenshots, APU traffic or WRAM dumps.
local home = os.getenv("HOME")
local log = assert(io.open(home.."/survey.tsv", "w"))
local control = dofile(home.."/julian.lua")
local frame = 0
local function hook(kind, a, b, f, mem)
    emu.addMemoryCallback(f,kind,a,b,emu.cpuType.snes,mem or emu.memType.snesMemory)
end
local function wr(a) return emu.read(a,emu.memType.snesWorkRam) end
local function pointer(a) return wr(a) | (wr(a+1)<<8) | (wr(a+2)<<16) end
local function stamp(event, addr)
    local s = emu.getState()
    log:write(string.format("%s %d %d %d %d %06X %02X%04X ",event,frame,
        s["ppu.scanline"],s["memoryManager.hClock"],s.masterClock,addr,s["cpu.k"],s["cpu.pc"]))
    return s
end
for _,pc in ipairs({0xFF07,0xFF0A,0xFF00B1,0xFF030C,0xC5F3C5,0xC5F50F}) do
    hook(emu.callbackType.exec,pc,pc,function(a)
        local s=stamp("X",a)
        local sp=s["cpu.sp"]
        log:write(string.format("%02X %04X %04X %04X %04X %02X %04X %02X %06X %06X %06X\n",
            s["cpu.ps"],s["cpu.a"],s["cpu.x"],s["cpu.y"],sp,s["cpu.dbr"],s["cpu.d"],
            wr(sp+1),pointer(sp+2),pointer(0x1300),pointer(0x1303)))
    end)
end
local function write(addr,val)
    stamp("W",addr)
    log:write(string.format("%02X",val))
    if addr==0x420B or addr==0x420C then
        for c=0,7 do
            if (val & (1<<c))~=0 then
                log:write(" ")
                for i=0,7 do
                    log:write(string.format("%02X",emu.read(0x4300+16*c+i,emu.memType.snesMemory)))
                end
            end
        end
    end
    if addr==0x420C and val==4 then
        -- Direct, two-byte HDMA to WH2/WH3. Retain line counts only.
        local p=0x57A8
        for _=1,32 do
            local n=wr(p)
            log:write(string.format(" %02X",n))
            if n==0 then break end
            p=p+1+2*(n>128 and n-128 or 1)
        end
    end
    log:write("\n")
end
for _,pair in ipairs({{0x4200,0x4200},{0x420B,0x420C},{0x2115,0x2117},
                       {0x2102,0x2103},{0x2121,0x2121}}) do
    hook(emu.callbackType.write,pair[1],pair[2],write)
end
hook(emu.callbackType.write,0x1300,0x1305,write,emu.memType.snesWorkRam)
-- FF:00C6 reads with DBR=7E. C5:F3D9 uses explicit bank zero.
for _,addr in ipairs({0x4210,0x7E4210}) do
    hook(emu.callbackType.read,addr,addr,function(a)
        local s=emu.getState()
        if (s["cpu.k"]==0xFF and s["cpu.pc"]==0xC9)
                or (s["cpu.k"]==0xC5 and s["cpu.pc"]==0xF3DD) then
            stamp("R",a)
            log:write("-\n")
        end
    end)
end
-- A level transfer can finish one frame earlier on a cold run. Stop
-- at the same VM boundary so both captures include the same work.
local paused=false
hook(emu.callbackType.exec,0xC026C9,0xC026C9,function()
    if wr(0xD51B)==0x46 and wr(0xD51C)==8 then paused=true end
end)
emu.addEventCallback(function() control(frame) end,emu.eventType.inputPolled)
emu.addEventCallback(function()
    frame=frame+1
    if frame>=1600 then emu.stop(1) elseif paused then
        log:write("DONE ",frame,"\n")
        log:close()
        emu.stop(0)
    end
end,emu.eventType.endFrame)
