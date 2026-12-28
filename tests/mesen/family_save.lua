-- Controller input from reset. Seed only the temporary cartridge's 8 KiB.
local cfg=assert(({forest={0,9500},court={2,17600},residue={7,7800}})[route])
local slot,time=cfg[1],cfg[2]
local ram=emu.memType.snesMemory
hook(0x00ff00,function()
    for i=0,8191 do emu.write(0x306000+i,255,ram) end
end)
hook(0xc5ecf6,function(pc)
    record("work",pc,hex(0xf000,3584),hex(0x4e83,5),b(0x607))
    if route=="residue" then
        for i=0,4 do emu.write(0x4e83+i,0x34+i,emu.memType.snesWorkRam) end
    end
end)
hook(0xc5ee57,function(pc)
    record("packed",pc,hex(0x43de,2730),emu.getState()["cpu.y"])
end)
local keys={[60]="select",[190]="up",[240]="a",[360]="a",[620]="a",[680]="a",[760]="a"}
run(time+790,function(f)
    if f<time then return opening(slot,false) end
    if f%10<4 then return keys[f-f%10-time] end
end,function(n)
    if n==time then record("area",w(0xd0a7),w(0xd9aa),w(0xd9ac),b(0xf000),b(0xf319),b(0x76)) end
end,function()
    local t={}
    for i=0,8191 do t[i+1]=string.format("%02X",emu.read(0x306000+i,ram)) end
    record("sram",1,table.concat(t))
end)
