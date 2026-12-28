-- A:X is the memory offset and Y the size. Only the WLA test shim calls these.
local file=assert(io.open(os.getenv("HOME").."/snapshot.bin","wb"))
local pc=tonumber(os.getenv("PROBE_BANK"))*65536+tonumber(os.getenv("PROBE_WINDOW"))+0x3ff0
emu.addMemoryCallback(function()
    local s=emu.getState()
    local start=s["cpu.a"]*65536+s["cpu.x"]
    local n=s["cpu.y"]
    local memory,base,limit=emu.memType.snesWorkRam,0,0x20000
    if start>=0x30000 then
        memory,base,limit=emu.memType.snesCgRam,0x30000,0x30200
    elseif start>=0x20000 then
        memory,base,limit=emu.memType.snesVideoRam,0x20000,0x30000
    end
    assert(memory and start+n<=limit and n>0)
    local row={}
    for i=start,start+n-1 do
        row[#row+1]=string.char(emu.read(i-base,memory))
    end
    file:write(table.concat(row))
end, emu.callbackType.exec,pc,pc,emu.cpuType.snes,emu.memType.snesMemory)
emu.addMemoryCallback(function()
    file:close()
    emu.stop(0)
end, emu.callbackType.exec,pc+1,pc+1,emu.cpuType.snes,emu.memType.snesMemory)
