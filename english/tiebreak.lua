-- Fix only the three AI tiebreaks after the first assisted battle.
-- Return the original Japanese sample via the native accumulator load.
-- Keep the raw value and the pre-mix video state as evidence.
local ties={0xe8,0x43,0x3c}
local num=0
local ready=false
hook(0xc5c653,function(pc)
    record("mix",pc,w(0x73c),w(0x73e))
    ready=true
end)
hook(0xc5f697,function(pc)
    if ready then
        num=num+1
        record("nativeTie",pc,b(0x73a),w(0x73c),w(0x73e))
        put(0x73a,assert(ties[num]))
        ready=false
    end
end)
hook(0xc21df6,function(pc)
    record("consumed",pc,w(0x914))
end)
