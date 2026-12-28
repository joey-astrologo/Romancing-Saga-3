-- The combat probe already records C2 and FE starts for the active encounter.
-- Collect distinct dispatch indices without duplicating CPU records.
do
    local seen,active={},false
    hook(0xc20000,function() active=true end)
    hook(0xc0b013,function() active=false end)
    local function indexed(pc,op)
        if not active or (op~=0xfc and op~=0x7c) then return end
        local x=emu.getState()["cpu.x"]
        if not seen[pc] then seen[pc]={} end
        if seen[pc][x] then return end
        seen[pc][x]=true
        record("index",pc,x)
    end
    hook(0xc20000,indexed,0xc2ffff)
    hook(0xfe9000,indexed,0xfeffff)
    local ink={}
    hook(0xfeb011,function(pc)
        if not active then return end
        local phase=w(0x96c)
        if ink[phase] then return end
        ink[phase]=true
        record("ink",pc,phase,b(0x972),b(0x91d),w(0x966),w(0x96a))
    end)
end
