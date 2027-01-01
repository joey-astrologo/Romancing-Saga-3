-- Extend round.lua with inputs only at the first enemy command.
hook(0xc26a47,function()
    local function set(a,v) emu.write(a,v,emu.memType.snesWorkRam) end
    set(0x143c,case.count)
    if case.gate=="held" then set(0x22bb,248) end
    if case.gate=="packed" then
        for i=0,3 do set(0x22bb+i,32+i) end
    end
    if case.gate=="mastered" then set(0xf529,b(0xf529)|128) end
end)
hook(0xc2aad6,function()
    record("judge",w(0x98a),b(0x9bf),emu.getState()["cpu.a"]&255,b(0x143c),w(0x914))
end)
hook(0xc262a9,function() record("counter",b(0x143c)) end)
-- Change the eligibility inputs only after targeting. Observe the original
-- gates, including the secondary blindness bit which SFC does not test.
hook(0xc2aa14,function()
    if case.gate=="blind" then emu.write(0x2286,0x80,emu.memType.snesWorkRam)
    elseif case.gate=="sleep" then emu.write(0x2285,0x10,emu.memType.snesWorkRam)
    elseif case.gate=="low" then emu.write(0x2286,1,emu.memType.snesWorkRam)
    elseif case.gate=="guest" then emu.write(0x143d,0,emu.memType.snesWorkRam)
    else return end
    record("status",b(0x2285),b(0x2286),b(0x143d))
end)
