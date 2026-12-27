-- Restore the idle room and stage an action 16. The low region
-- link is point three on page zero. Reveal it with flag 03.
frame=7800
local function put(a,v) emu.write(a,v&255,emu.memType.snesWorkRam) end
hook(0x00FF00,function()
    local f=assert(io.open(os.getenv("HOME").."/seed.mss","rb"))
    emu.loadSavestate(f:read("*all"))
    f:close()
end)
local started,seen=false,{}
local function state(pc)
    record("region",pc,b(0x130d),b(0x130e),w(0x130f),b(0x3a4),b(0x3a5),b(0x3a6),
           b(0x3a7),b(0x3ae),b(0x3af),b(0x3a2),b(0x3a0),b(0x1317),w(0xd0a7),
           w(0xd51b),b(0x76),b(0xf46a))
end
hook(0xc0b013,function(pc)
    if started or frame<7805 or b(0xd6b9)~=0 or b(0xd6bd)~=255 then return end
    state(pc)
    started=true
    put(0xf46a,b(0xf46a)|16)
    put(0x1317,0)
    put(0xd6bd,0x16) put(0xd6be,3) put(0xd6bf,255) put(0xd6c0,0) put(0xd6bb,2) put(0xd6bc,0)
end)
hook(0xc30000,function(pc,op)
    if seen[pc] then return end
    seen[pc]=true
    local s=emu.getState()
    record("cpu",pc,op,s["cpu.ps"],s["cpu.dbr"],s["cpu.d"],s["cpu.a"],s["cpu.x"],s["cpu.y"],s["cpu.sp"])
end,0xc3ffff)
for _,addr in ipairs({0xc0b9b5,0xc30000,0xc3337d,0xc339e7,0xc333cc,0xc334f1,0xc33571,0xc33ce6,0xc3006f,0xc0be47}) do
    hook(addr,function(pc)
        state(pc)
        if pc==0xc339e7 then
            record("points",b(0x3a6),b(0x3ae),hex(0x16a65,11*b(0x3ae)),hex(0xf46a,32))
        end
    end)
end
run(9300,function(f)
    if f>=8100 and f<8103 and route=="link" then return "up" end
    if f>=8400 and f<8416 then return "right" end
    if f>=8200 and f<8204 and route=="link" then return "a" end
    if f>=8500 and f%120<4 then return "b" end
end,function(n) if n%100==0 then state(1) end end,function() state(0) end)
