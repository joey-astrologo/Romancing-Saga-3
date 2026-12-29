-- Disposable training room, native service 06. No edits after the entry point.
frame=7800
hook(0x00FF00,function()
    local f=assert(io.open(os.getenv("HOME").."/seed.mss","rb"))
    emu.loadSavestate(f:read("*all"))
    f:close()
    record("room",b(0xf000),b(0x76),w(0xd0a7),w(0xf31a))
end)
local function put(p,n) emu.write(p,n&255,emu.memType.snesWorkRam) end
local function state(pc)
    record("shop",pc,w(0xf31a),w(0xf01c),hex(0xf02a,6),hex(0xf03f,8),hex(0x3d87,8),
           b(0x3d84),hex(0x4f04,8),ptr(0x1300))
end
local entry=false
hook(0xc53000,function()
    assert(not entry)
    entry=true
    local cash=route=="short" and 299 or 300
    put(0x600,6) put(0x601,0)
    put(0xf31a,cash) put(0xf31b,cash>>8)
    local opposing=route=="conflict" or route=="decline"
    for i=0,5 do put(0xf02a+i,0) end
    for i=0,7 do put(0xf03f+i,255) end
    put(0xf01c,0) put(0xf01d,0)
    if opposing then
        put(0xf02b,2) put(0xf03f,178) put(0xf040,179)
        put(0xf01c,6) put(0xf01d,6)
    elseif route=="full" then
        put(0xf02a,2) put(0xf02e,3)
        for i,n in ipairs({172,173,174,175,199,200,201,202}) do put(0xf03e+i,n) end
        put(0xf01c,10) put(0xf01d,10)
    end
    state(1)
end)
for _,pc in ipairs({0xc5497d,0xc54cf8,0xc54d85,0xc54da1,0xc54de9,0xc54f1e,
                     0xc54f97,0xc54fb0,0xc55039,0xc55055,0xc53854}) do hook(pc,state) end
local seen={}
hook(0xc5497d,function(pc,op)
    if seen[pc] then return end
    seen[pc]=true
    local s=emu.getState()
    record("cpu",pc,op,s["cpu.ps"],s["cpu.dbr"],s["cpu.d"],s["cpu.a"],s["cpu.x"],s["cpu.y"],s["cpu.sp"])
end,0xc5579e)
-- Take a synchronous pre-render sample for the offer. At turbo speed
-- Mesen can otherwise publish the previous portrait frame at endFrame.
-- Keep the original frame number, controls and full RGB assertion.
emu.addEventCallback(function()
    if frame+1~=8350 then return end
    local v={}
    for i=0,65535 do
        v[i+1]=string.format("%02X",emu.read(i,emu.memType.snesVideoRam))
    end
    -- Bound each field for host readers that also render decimal traces.
    local raw=hex(0,131072)..table.concat(v)
    for i=1,#raw,1024 do record("offerStart",i,raw:sub(i,i+1023)) end
end,emu.eventType.startFrame)
local keys={[7860]="select",[8040]="a",[8160]="a",[8400]="b",[8520]="b",[8640]="b"}
if route=="conflict" then keys[8280]="a" end
run(8800,function(f)
    if f%60<4 then return keys[f-f%60] end
end,function(n)
    if keys[n] then state(2) end
    if n==8350 then
        local raw=emu.getScreenBuffer()
        local t={}
        for i=1,#raw do t[i]=string.format("%06X",raw[i]&0xffffff) end
        record("screen","offers",table.concat(t))
    end
end,function() state(0) end)
