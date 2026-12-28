-- ResetTradeWork has just copied the full play clock to the private RNG.
-- Record it and, only in the paired fixture, supply a recorded initial seed.
return function(root,hook,entry,read,word,fail,tick)
    local function rng()
        return string.format("%04X%04X",word(0xa8a),word(0xa88))
    end
    local seed=os.getenv("RS_SUPPLY")
    local nextseed=string.gmatch(seed or "", "%x+")
    hook(0xc432ee,function()
        entry("natural",rng())
        if seed then
            local n=tonumber(assert(nextseed()),16)
            for i=0,3 do emu.write(0xa88+i,(n>>(8*i))&255,emu.memType.snesWorkRam) end
        end
        entry("initialseed",rng())
    end)
    hook(0xc4044d,function() entry("random",rng()) end)
    return dofile(assert(os.getenv("RS_OBSERVE")))(root,hook,entry,read,word,fail,tick)
end
