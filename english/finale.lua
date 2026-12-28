-- Cold boot from an actual controller-written copy. Queue a final encounter
-- on the initialized map and enter at the verified battle command.
local function put(p,n) emu.write(p,n&255,emu.memType.snesWorkRam) end
local function bus(p) return emu.read(p,emu.memType.snesMemory,false) end
local target=route=="alternate" and 0xa24 or 0xa22
local queued,started,returned,credits=false,false,false,false
local logo=0
local function state(pc)
    record("field",pc,w(0xd51b),ptr(0x78),w(0xd0a7),b(0x76),b(0xf000),b(0xf319),
            b(0x1306),b(0xd3bf),w(0x950),b(0x149c),b(0x149d),ptr(0x1300))
end
hook(0x00ff00,function()
    local file=assert(io.open(os.getenv("HOME").."/seed.srm","rb"))
    local seed=file:read("*all") file:close() assert(#seed==8192)
    for i=1,8192 do emu.write(0x305fff+i,seed:byte(i),emu.memType.snesMemory) end
end)
hook(0xc0b013,function()
    if queued or frame<720 or b(0xd6b9)~=0 or b(0xd6bd)~=255 then return end
    queued=true state(1)
    put(0xd6bd,10) put(0xd6be,target) put(0xd6bf,255) put(0xd6c0,0) put(0xd6bb,2) put(0xd6bc,0)
end)
hook(0xc01b4c,function(pc) record("request",pc,w(0x8d)) end)
hook(0xc01bc6,function(pc)
    if not started and w(0xd51b)==target then
        local p=w(0x7b)-9
        for i,v in ipairs({0x19,0xfe,0x33,0x72,0x12,0x0a,0x25,0x0a,0xe4}) do
            assert(bus(b(0x7a)*65536+p+i-1)==v)
        end
        put(0x78,p) put(0x79,p>>8)
        started=true state(2)
    end
    if started then record("step",ptr(0x78),bus(ptr(0x78)),w(0xd51b)) end
end)
local round=0
hook(0xc21df4,function(pc)
    if started and not returned then
        round=round+1
        record("round",round,w(0x914),hex(0x2000,1280))
        if route~="loss" and round>=1 then
            for p=0x2014,0x2214,128 do put(p,0) put(p+1,0) end
            record("adjust",round,hex(0x2000,1280))
        end
    end
end)
hook(0xc20000,state)
hook(0xc2004f,function(pc) if started then state(pc) returned=true end end)
hook(0xc2fe61,function(pc) credits=true state(pc) end)
hook(0xebed47,function()record("line",b(0x149d),b(0x965),b(0x97e),b(0x97f))end)
hook(0xc2ff05,function(pc) if logo==0 then logo=frame+60 state(pc) end end)
run(LAST,function(f)
    if f>=120 and f<300 and f%30<4 then return "start" end
    if f>=330 and f<334 then return "a" end
    if started and not returned and f%30<4 then return "a" end
end,function(n)
    if n%300==0 then state(0) end
    if n==logo or (n<5000 and n%300==0) then screen("f"..n) end
end)
