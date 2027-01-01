-- Snapshot both available costs of every party member, and all five HP.
local function snapshot(tag)
    local costs,life={},{}
    for a=0x2280,0x2480,128 do
        costs[#costs+1]=hex(a+0x1a,4)
        life[#life+1]=hex(a+0x14,2)
    end
    record(tag,table.concat(costs),table.concat(life),b(0x953),b(0x920),b(0x1596),b(0x955),b(0x954))
end
hook(0xc229cb,function() snapshot("initial") end)
hook(0xc2620b,function()
    snapshot("armed")
    record("queue",hex(0x1611,18))
end)
hook(0xc264db,function()
    if w(0x99e)==0x1588 then snapshot("reply") end
end)
hook(0xc26286,function()
    if w(0x99e)==0x1588 then snapshot("returned") end
end)
hook(0xc262a9,function() snapshot("done") end)
hook(0xfed379,function() snapshot("clean") end)
-- Diagnostic removals occur after the incoming animation, before reply.
if case.defeated then
    hook(0xc2a9e3,function()
        emu.write(0x2007,0x80,emu.memType.snesWorkRam)
        emu.write(0x2014,0,emu.memType.snesWorkRam)
        emu.write(0x2015,0,emu.memType.snesWorkRam)
        record("fallen",b(0x1596),b(0x2007),w(0x2014))
    end)
end
-- Exercise existing charge exceptions after ordinary menu admission.
if case.waiver then
    hook(0xc245d6,function()
        if case.waiver==1 then
            emu.write(0x920,b(0x920)|2,emu.memType.snesWorkRam)
        else
            emu.write(0x158e,128,emu.memType.snesWorkRam)
            emu.write(0xf52e,0,emu.memType.snesWorkRam)
        end
    end)
    hook(0xc245dc,function() record("learned",b(0xf52e),b(0x920),b(0x953)) end)
end
