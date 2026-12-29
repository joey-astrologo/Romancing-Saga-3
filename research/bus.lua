-- English cartridge only. Observe physical expansion reads and execution,
-- and bank-zero writes to the MDMA enable register. No write callbacks mutate.
local function note(kind)
    local seen={}
    return function(addr)
        if not seen[addr] then
            seen[addr]=true
            record(kind,addr)
        end
    end
end
for _,mode in ipairs({"read","exec"}) do
    emu.addMemoryCallback(note(mode),emu.callbackType[mode],0x400000,0x7fffff,
        emu.cpuType.snes,emu.memType.snesPrgRom)
end
local function reg(a) return emu.read(a,emu.memType.snesMemory) end
hook(0x42265c,function()
    local s=emu.getState()
    record("edge",s["cpu.k"],s["cpu.pc"],s["cpu.ps"],ptr(0x78))
end,nil,emu.callbackType.read)
hook(0x420b,function(_,v)
    if v==0 then return end
    local s=emu.getState()
    for c=0,7 do
        if v & (1<<c) ~= 0 then
            local p=0x4300+16*c
            record("dma",s["ppu.scanline"],s["memoryManager.hClock"],c,reg(p),reg(p+1),
                reg(p+2)+256*reg(p+3)+65536*reg(p+4),reg(p+5)+256*reg(p+6))
        end
    end
end,nil,emu.callbackType.write)
local ctrl=assert(({room={7,8100},forest={0,9480},court={2,12000}})[route])
run(ctrl[2],function() return opening(ctrl[1],false) end,nil,function()
    record("end",b(0xf000),b(0xf319),w(0xd0a7),w(0xd9aa),w(0xd9ac),b(0x76))
end)
