-- Mesen, on the verified Rev 1 image or private candidate. No ROM writes. The caller supplies
-- the button sequence and a case table. Numbers in record() are hex.
local function put(a,v) emu.write(a,v&255,emu.memType.snesWorkRam) end
local function word(a,v) put(a,v) put(a+1,v>>8) end
local function fill(a,t) for i,v in ipairs(t) do put(a+i-1,v) end end
local function site(p,f) hook(0xc20000+p,f) end
local function logcase(tag)
    local c=w(0x99e)
    record(tag,c,b(c+8),b(c+5),b(0x920),b(0x953),w(0x2294),w(0x2014),
           b(0x229a),b(0x229c),b(0x955),b(0x2285),b(0x2286),w(0x2314))
end
local started,finished,advance=false,false,nil
local function observe(n)
    if n==case.frames then record("last",w(0xd0a7),b(0xf319),b(0xf000),b(0xf080),b(0x76)) end
    if n==930 then
        assert(w(0xd0a7)==769 and b(0xf319)==6 and b(0xd6bd)==255)
        -- Native encounter event on the loaded map. Swap the leader
        -- and reserve. Battle setup selects Commander Mode normally.
        fill(0xf323,{5,1,2,3,4,0})
        put(0xf322,case.formation or 4)
        fill(0xf52a,{0,0,0,0,case.wall and 8 or 0x40})
        if case.locked then put(0xf52e,0) end
        if case.delta or case.wipe then
            put(0xf319,case.delta and 4 or 2)
            fill(0xf323,case.delta and {5,1,2,0,255,255} or {0,1,255,255,255,255})
            put(0xf322,case.delta and 0x1a or 0x18)
            fill(0xf52a,{case.delta==3 and 16 or 0,case.delta==9 and 64 or 0,0,0,0})
        end
        fill(0xd6bb,{2,0,0x19,case.group and 0x23 or 0x40,0xff,0})
        put(0xd6cd,0xff) put(0xd6ce,0) put(0xd0a4,0)
    end
    if case.photos and case.photos[n] then screen(tostring(n)) end
end
-- Before Commander builds the list, meet the spell prerequisites.
site(0x2283,function()
    if started then return end
    for p=0x2280,0x2480,128 do
        put(p+0x58,128) put(p+0x2a,24)
        if case.missing and p>=0x2380 then put(p+0x58,0) put(p+0x2a,0) end
        if case.wall then
            put(p+0x58,255)
            for j=0x2a,0x30 do put(p+j,40) end
        end
    end
    if case.wall then
        put(0xf543,0x20)
        put(0x2530,case.proficiency)
    end
    if case.fp then put(0x953,case.fp) end
end)
site(0x22dd,function() record("menu",hex(0x14ed,1+b(0x14ed)),b(0x953)) end)
site(0x29cb,function()
    logcase("accepted")
    -- Match the AI draw stream across runs despite the boot frame jitter.
    word(0x914,case.group and 180 or 20)
end)
site(0x45dc,function() logcase("prepared") end)
-- After the engine sorts the first round. Keep the actual prepared
-- formation command. Only the ordered actions under study are controlled.
site(0x6206,function()
    assert(not started)
    started=true
    record("ordered",hex(0x1588,15),hex(0x1611,18))
    if case.unarm then put(0x920,b(0x920)&0xfb) end
    local p=case.wall and 0x1588 or 0x1597
    -- Clear defenses and immunities so the incoming hit is observable.
    for a=0x2280,0x2480,128 do
        for i=0x5b,0x66 do put(a+i,0) end
        put(a+7,0)
    end
    if case.spark then
        -- Force a plain sword order, not a transformation. The sword
        -- is second. Only the remembered page differs between controls.
        p=0x153d
        fill(p,{0,255,255,255,255,128,255,0,1,255,0x13})
        fill(0x22c7,{255,0x13,255,255})
        fill(0x22ee,{255,0x13,255,255})
        fill(0xf50c,{255,255,0xf8}) -- skip earlier sword candidates
        put(0x140e,case.slot)
        put(0x2033,40)
        record("sword",b(p+8),b(p+10),b(0x140e))
    elseif case.player then
        p=0x153d
        fill(p,{0,255,255,255,255,0x80,255,case.kind or 0,case.player,255,case.item or 0x1a})
        put(0x22c7,case.item or 0x1a)
        fill(0x229a,{50,50,50,50})
        put(0x22ab,40)
        put(0x22ee,case.item or 0x1a)
        put(0x140e,case.slot or 0)
    elseif case.enemy and not case.group then
        put(p+5,0) put(p+8,case.enemy)
        if case.pair then
            record("pair",b(p),b(0x15a6))
            put(0x15a6+5,1) put(0x15a6+8,case.enemy)
        end
    end
    if case.group then
        p=case.group==1 and 0x15a6 or 0x1597
        record("group",b(0x1597),b(0x15a6),w(0x2014),w(0x2094),hex(0x1597,15),hex(0x15a6,15))
        -- The paired encounter also knows a shared formation attack,
        -- whose unused personal slots cannot be retargeted as spells.
        assert(b(p+7)==1 and b(p+8)==case.enemy)
        word(0x2014,10000) word(0x2094,10000)
        put(p+5,0)
    end
    if case.removed then put(0x2087,0x80) word(0x2094,0) end
    if case.level then put(0x2033,case.level) end
    if case.guard then fill(0x22e4,{case.guard,255,10}) end
    if case.wipe then
        -- End an empty round, allowing native poison to resolve both deaths.
        word(0x1611,0xffff)
        return
    end
    if not case.full then
        -- Run one scheduled command, preserving deferred processing.
        word(0x1611,p)
        if case.pair then word(0x1613,0x15a6) word(0x1615,0xffff)
        else word(0x1613,0xffff) end
    end
end)
for pc,tag in pairs({[0x6a47]="action",[0xb6c8]="charge",[0xb6ea]="paid",
        [0xa9db]="check",[0x89ec]="roll",[0x7074]="returnhit",[0x6286]="after",
        [0x62aa]="defer",[0x62a9]="endturn",[0x858d]="combo",[0x7a82]="delayed",
        [0x9a53]="damage",[0x9f34]="status",[0xa3a7]="guard",[0xaabb]="evasion",
        [0x7a4d]="schedule",[0x6316]="final",[0x62ea]="pending"}) do
    site(pc,function() if started and not finished then logcase(tag) end end)
end
site(0x7a4d,function()
    record("threshold",w(0x9ba),b(0x9e1),b(0x9da))
end)
site(0x62a9,function()
    if case.group then record("targets",w(0x2014),w(0x2094)) end
    advance=frame+2
end)
site(0x86c6,function() record("guardtest",w(0x9b6),w(0x914),hex(w(0x9b6)+0x64,3)) end)
site(0x6a47,function() if case.rng then word(0x914,case.rng) end end)
site(0xc705,function()
    if case.guard then word(0x914,149) end -- native 99 for the resistance control
    record("extra",w(0x914))
end)
site(0xc85f,function() record("allow",w(w(0x9a0)+1),emu.getState()["cpu.ps"]&2) end)
site(0xd464,function()
    if not (case.wipe or case.finish) then return end
    for a=0x2280,(case.finish and 0x2480 or 0x2300),128 do
        put(a+6,0x40) word(a+0x14,1) put(a+0x18,case.wipe or 2)
    end
    record("poison",b(0x92d),b(0x2280),b(0x2300),b(0x141a),b(0x1306))
end)
site(0x9cf5,function()
    local a=w(0x9b6)
    record("life",a,b(a+0x18),b(a+7))
end)
hook(0xfedd87,function() record("leader",w(0x9b6)) end)
site(0x0837,function() record("result",b(0x950),b(0x951),b(0x2298),b(0x2318)) end)
hook(0xfeed0c,function() record("restore",hex(0x22c7,4),hex(0x22ee,4)) end)
hook(0xfeed51,function() record("restored",hex(0x22c7,4)) end)
-- Diagnostic only. Reuse the armed byte for a single BIT test by
-- redirecting the long pointer at LDA [battleData],Y. Restore it
-- before the native roll, without changing any ROM record.
if not case.proto then
local saved
site(0xaa06,function()
    record("gate",ptr(0x9b0),b(0x920),b(w(0x9a2)+5),b(w(0x99e)+5))
    if case.bypass then
        assert(not saved and ptr(0x9b0)==0xfe29d0 and b(0x920)==4)
        saved=ptr(0x9b0)
        word(0x9b0,0x91a) put(0x9b2,0x7e)
    end
end)
site(0xaa0c,function()
    if saved then
        word(0x9b0,saved) put(0x9b2,saved>>16)
        saved=nil
        record("bypass",ptr(0x9b0))
    end
end)
site(0xaa13,function()
    local s=emu.getState()
    record("decision",ptr(0x9b0),s["cpu.ps"]&2,b(w(0x9a2)+5))
end)
end
site(0xb640,function() record("weapon",b(0x140e),b(0x9d9),hex(0x22c7,4)) end)
site(0xb678,function() record("replace",hex(0x22c7,4)) end)
local function spark()
    if case.spark and b(0x942)==0x25 then
        word(0x914,406)
        record("spark",b(0x942),b(0x943),b(0x944),b(0x9e4))
    end
end
site(0xc107,spark)
site(0xc15b,spark)
site(0xc0d5,function()
    if case.roll then word(0x914,case.roll) end
    record("difficulty",b(0x943),b(0x944),w(0x914))
end)
site(0xc106,function() record("learn",b(0x98a),b(0x9bf),emu.getState()["cpu.a"]&255) end)
hook(0xfee822,function()
    local a=w(0x9b8)
    record("installed",a,b(0x942),hex(a+0x37,8))
end)
hook(0xfed379,function()
    if started and not finished then
        record("reset",b(0x920),b(0x953),b(0x955),b(0x954))
        finished=true
    end
end)
run(case.frames,function(n)
    if advance and n>=advance and not finished and (n-advance)%20<3 then return "a" end
    return keys[n]
end,observe)
