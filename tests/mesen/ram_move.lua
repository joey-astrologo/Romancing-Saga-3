-- C4 creates MVN destination,source and RTL in four bytes on the direct page.
-- Check every call and record the first full transfer from each source bank.
do
    local pending, first, total = nil, {}, 0
    hook(0xc43f2b,function(pc)
        assert(not pending)
        local s=emu.getState()
        local bank=b(0xa0c)
        local x,y=s["cpu.x"],s["cpu.y"]
        local data={}
        for i=0,31 do
            data[#data+1]=string.format("%02X",emu.read(bank*65536+x+i,emu.memType.snesMemory,false))
        end
        pending={bank=bank,x=x,y=y,visited=false,source=table.concat(data),code=hex(0xa0a,4)}
        assert(s["cpu.d"]==0xa00 and (s["cpu.ps"]&48)==0 and s["cpu.a"]==31)
        assert(pending.code==string.format("547E%02X6B",bank))
        total=total+1
    end)
    hook(0x7e0a0a,function(pc,op)
        assert(op==0x54 and pending)
        pending.visited=true
    end)
    hook(0x7e0a0d,function(pc,op)
        assert(op==0x6b and pending.visited)
        pending.returning=true
    end)
    hook(0xc43f2f,function(pc)
        local s=emu.getState()
        local p=assert(pending)
        assert(p.returning and s["cpu.a"]==65535 and s["cpu.dbr"]==0x7e)
        assert(s["cpu.x"]==p.x+32 and s["cpu.y"]==p.y+32 and hex(p.y,32)==p.source)
        if not first[p.bank] then
            record("move",p.bank,p.x,p.y,p.code,p.source)
            first[p.bank]=true
        end
        pending=nil
    end)
    hook(0xc4c466,function(pc)
        assert(not pending)
        record("moves",pc,total)
    end)
end
