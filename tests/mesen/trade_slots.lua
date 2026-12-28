-- Append only to the extended commerce route. Verify first use of each
-- indexed slot against the immediately following C4 execution callback.
do
    local pending, indices, clauses = nil, {}, {}
    hook(0xc40000,function(pc,op)
        if pending then
            record("trade_arrival",pending.pc,pending.x,pc)
            pending=nil
        end
        if op~=0xfc and op~=0x7c then return end
        local x=emu.getState()["cpu.x"]
        local key=pc*65536+x
        if not indices[key] then
            indices[key]=true
            record("index",pc,x)
            pending={pc=pc,x=x}
        end
        if pc==0xc40704 then
            local off=w(0xa01)-1
            if not clauses[off] then
                record("predicate",off,x,w(0xa04),b(0xa03))
                clauses[off]=true
            end
        end
    end,0xc4ffff)
end
