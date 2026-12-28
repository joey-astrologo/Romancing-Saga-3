-- The normal fight runs to award entry. Change only one action category
-- and the initial index, before computing probabilities or drawing.
local function put(a,v) emu.write(a,v&255,emu.memType.snesWorkRam) end
local function mark(step)
    record("fixture",step,w(0x9b8),w(0x22b4),w(0x914),w(0x229c),b(0x22aa))
end
hook(0xc2db8a,function()
    mark(1)
    put(0x22b4,0) put(0x22b5,4)
    local index=route=="school" and 407 or 405
    put(0x914,index) put(0x915,index>>8)
    mark(2)
end)
for _,pc in ipairs({0xc2dd35,0xc2dd3b,0xc2dd48,0xc2ddb1,0xc2ddcd}) do
    hook(pc,function(a) mark(a) end)
end
