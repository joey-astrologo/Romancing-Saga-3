-- Exercise original field commands in a disposable copy of the room.
frame=7800
local function put(a,v) emu.write(a,v,emu.memType.snesWorkRam) end
hook(0x00FF00,function()
    local f=assert(io.open(os.getenv("HOME").."/seed.mss","rb"))
    emu.loadSavestate(f:read("*all"))
    f:close()
    record("room",b(0xF000),b(0x76),w(0xD0A7),w(0xD9AA),w(0xD9AC),w(0xF31A))
end)
local cases={
    -- Restore the middle reserve first. The last row must fill its hole.
    relay={{0x26,1},{0x26,2},{0x26,3},{0x27,1},{0x27,2},{0x27,3},
           {0x26,2},{0x26,3},{0x26,1},{0x26,33},{0x27,33},{0x26,40}},
    packing={{0x23,28,1},{0x27,28},{0x26,28}},
    growth={{0x26,3},{0x27,3},{0x26,3},{0x27,3},{0x26,3}},
    allocation={{0x26,0x1C},{0x26,0x2E},{0x26,0x21},{0x27,0x12},{0x26,0x21}},
    reserve={{0x23,1,1},{0x27,1},{0x27,1}},
    party={{0x26,2},{0x26,3},{0x27,2},{0x26,2},{0x28,1},{0x29,2}},
    boundaries={{0x29,7},{0x27,7},{0x26,0x2F},{0x23,1,6},{0x27,7},{0x27,5},
              {0x23,2,5},{0x23,3,6},{0x23,4,6},{0x23,5,6},{0x26,6},{0x23,6,6},
              {0x2A,5},{0x29,2},{0x29,6},{0x2A,0}},
}
local actions=assert(cases[route])
local idx=0
local function snapshot(stage)
    record(stage,idx,b(0xF319),hex(0xF000,0x300),hex(0xF46A,48),hex(0xF31A,80),hex(0xF560,1249),b(0xF532),hex(0xF4D2,6))
end
hook(0xC0B013,function()
    if frame<7805 or b(0xD6B9)~=0 or b(0xD6BD)~=255 then return end
    local op=actions[idx+1]
    if not op then return end
    idx=idx+1
    if route=="packing" and idx==2 then
        -- Disjoint six-bit fields exercise both byte boundaries.
        for i,v in ipairs({36,43,21,58,33,0,0,39,0,0,17}) do put(0xF0A4+i,v) end
        put(0xF087,128)
        put(0xF080+0x31,17)
    end
    if route=="growth" then
        if idx==2 then
            put(0xF094,1) put(0xF095,0) put(0xF098,1)
        end
        if idx==3 then put(0xF532,32) end
        if idx==5 then put(0xF532,56) end
    end
    if route=="reserve" then
        if idx==2 then
            for i=0,24 do put(0xF561+i*48,0x18) end
            put(0xF560,25)
        end
        if idx==3 then put(0xF561+24*48,255) put(0xF560,24) end
    end
    snapshot("before")
    record("command",idx,op[1],op[2],op[3] or 0)
    put(0xEF00,op[2])
    put(0xEF01,op[3] or 0)
    put(0xD6BD,0x17)
    put(0xD6BE,op[1])
    put(0xD6BF,255)
    put(0xD6C0,0)
    put(0xD6BB,2)
    put(0xD6BC,0)
end)
hook(0xC0B02F,function() snapshot("after") end)
hook(0xC50003,function() record("service",idx,ptr(0x600),b(0xF319)) end)
local seen={}
local function sample(pc,op)
    if seen[pc] then return end
    seen[pc]=true
    local s=emu.getState()
    record("cpu",pc,op,s["cpu.ps"],s["cpu.dbr"],s["cpu.d"],s["cpu.a"],
           s["cpu.x"],s["cpu.y"],s["cpu.sp"])
end
hook(0xC0D49C,sample,0xC0DB4B)
hook(0xC0EEC3,sample,0xC0EF80)
hook(0xC50000,sample,0xC5FFFF)
hook(0xFF6900,sample,0xFF7200)
run(7910,function() end,nil,function() record("finish",idx,b(0xF319)) end)
