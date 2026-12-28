-- Observe dispatch only after C1 has resolved the script opcode and any
-- flags that suppress execution. Verify the JMP target on the next C1 hook.
do
    local pending,seen=nil,{}
    local function jump(pc)
        local s=emu.getState()
        local x,y=s["cpu.x"],s["cpu.y"]
        local target=w(0x11b0)
        local key=pc*65536+x
        if seen[key] then return end
        seen[key]=true
        record("presentation",pc,x,y,target,w(0x11b2),w(0x11b4),w(0xad9e+y),b(0xada0+y),b(0xadb5+y))
        pending=0xc10000+target
    end
    hook(0xc13a00,function(pc)
        if pending then
            record("arrived",pc,pending)
            pending=nil
        end
        if pc==0xc13ade or pc==0xc165ac then jump(pc) end
    end,0xc1b6ca)
end
