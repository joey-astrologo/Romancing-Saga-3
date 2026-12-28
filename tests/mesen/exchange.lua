-- Fresh process, cartridge SRAM only. "late" is a deliberate fault injection
-- after validation but before the second copy. All other cases use input only.
local ram=emu.memType.snesMemory
hook(0x00ff00,function()
    local f=assert(io.open(os.getenv("HOME").."/seed.srm","rb"))
    local data=f:read("*all")
    f:close()
    assert(#data==8192)
    for i=0,8191 do emu.write(0x306000+i,data:byte(i+1),ram) end
end)
local function note(pc)
    local s=emu.getState()
    record("status",pc,s["cpu.a"],s["cpu.ps"],b(0x607),b(0x6dc),w(0x638),w(0x63a))
end
hook(0xc5ee1a,function(pc)
    note(pc)
    if route=="late" then
        local p=0x307fff
        emu.write(p,emu.read(p,ram)~1,ram)
    end
end)
for _,pc in ipairs({0xc584f2,0xc5ee17,0xc5ee1d,0xc5ee1f,0xc5579f}) do hook(pc,note) end
hook(0xc5ee50,function(pc)
    record("unpack",pc,hex(0xf000,3584),hex(0x43de,2730))
end)
local function view(n)
    record("field",n,w(0xd0a7),w(0xd9aa),w(0xd9ac),ptr(0x1300),b(0x76),
        b(0x6d7),hex(0xf000,3584))
end
local keys={[330]="a",[780]="right",[840]="select",[960]="a",[1050]="down",[1140]="a"}
-- Before a roaming forest enemy can interrupt entry to the menu.
local lead=route=="fromforest" and 180 or 0
run(1320,function(f)
    if f>=120 and f<300 and f%30<4 then return "start" end
    if f%30<4 then return keys[f-f%30+(f>400 and lead or 0)] end
end,function(frameNumber)
    local n=frameNumber+lead
    if n==720 or n==810 or n==1260 then
        view(n)
        local raw=emu.getScreenBuffer()
        local t={}
        for i=1,#raw do t[i]=string.format("%06X",raw[i]&0xffffff) end
        record("screen","at"..n,table.concat(t))
    end
end,function()
    local t={}
    for i=0,8191 do t[i+1]=string.format("%02X",emu.read(0x306000+i,ram)) end
    record("sram",1,table.concat(t))
end)
