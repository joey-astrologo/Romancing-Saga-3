-- Read-only battle observations. Distinguish proposals from commands that
-- survived ValidateEnemyAction. Neither observation proves a hit.
local function action(which)
    local d=emu.getState()["cpu.d"]
    local actor=w(d+0xb8)
    local command=w(d+0x9e)
    record(which,actor,w(actor),b(d+0x26),b(actor+11),w(actor+20),
           b(command+7),b(command+8),b(command+10),b(command+5))
end
hook(0xc256d9,function() action("choose") end)
hook(0xc256e9,function() action("proposal") end)
hook(0xc2572d,function() action("command") end)
hook(0xc2e13d,function()
    record("roll",b(0xa3a),b(0xa3b),emu.getState()["cpu.a"]&255)
end)
hook(0xc2ce72,function() record("prize",b(0x946)) end)
