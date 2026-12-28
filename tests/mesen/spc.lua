-- Inspect only program PCs and aggregate transfer results. Never log sample data.
local file=assert(io.open(os.getenv("HOME").."/visit","w"))
local seen,written,started,frame={},{},false,0
local function rom(p) return emu.read(0x60000+p,emu.memType.snesPrgRom) end
local function word(p) return rom(p)+rom(p+1)*256 end
local function upload()
    file:write("entry ",frame,"\n")
    for i=0,5 do
        local src,dst=word(0x10+i*2),word(0x1c+i*2)
        local n,diff=word(src),0
        for j=0,n-1 do
            if rom(src+2+j)~=emu.read(dst+j,emu.memType.spcRam) then diff=diff+1 end
        end
        file:write(string.format("block %04X %04X %04X %d\n",src,dst,n,diff))
    end
    file:flush()
end
emu.addMemoryCallback(function(pc,op)
    if pc==0x200 and not started then
        upload()
        started=true
    end
    if started and not seen[pc] then
        seen[pc]=true
        file:write(string.format("pc %04X %02X\n",pc,op))
    end
end,emu.callbackType.exec,0x200,0x1fef,emu.cpuType.spc,emu.memType.spcMemory)
emu.addMemoryCallback(function(pc,value)
    if started and pc==0x402 and written[pc]~=value then
        file:write(string.format("patch %02X\n",value))
        written[pc]=value
    end
    if started and not written[pc] and (pc<0x1e8c or pc>=0x1ee8) then
        written[pc]=true
        file:write(string.format("write %04X\n",pc))
    end
end,emu.callbackType.write,0x200,0x1fef,emu.cpuType.spc,emu.memType.spcMemory)
emu.addEventCallback(function()
    frame=frame+1
    if frame==3600 then
        file:write("end ",frame,"\n")
        file:close()
        emu.stop(0)
    end
end,emu.eventType.endFrame)
