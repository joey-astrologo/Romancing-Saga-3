-- Append to the shared Mesen route helpers. No writes to cartridge or gameplay state.
local ranges={{0x402000,0x408000},{0x440000,0x445f00},{0x4d0000,0x4d5800}}
local function watched(bank) return bank==0x40 or bank==0x44 or bank==0x4d end
local function note(op)
    return function(a)
        local s=emu.getState()
        record("auditHit",op,a,s["cpu.k"],s["cpu.pc"],s["cpu.dbr"])
    end
end
for _,r in ipairs(ranges) do
    hook(r[1],note(1),r[2]-1,emu.callbackType.read)
    hook(r[1],note(2),r[2]-1)
end
local nmi,launch,bytes,hdma,stamp=0,0,0,0,0
local function update(v) stamp=(stamp*33+v)&0xffffffff end
local function reg(a) return emu.read(a,emu.memType.snesMemory,false) end
hook(0x00ff07,function() nmi=nmi+1 end)
local function transfer(a,v)
    if v==0 then return end
    local enable=(a&65535)==0x420c
    update(a) update(v)
    for c=0,7 do
        if (v&(1<<c))~=0 then
            local p=0x4300+c*16
            local ctl=reg(p)
            local bank,lo=reg(p+4),reg(p+2)+256*reg(p+3)
            update(ctl) update(reg(p+1)) update(bank) update(lo)
            if enable then
                hdma=hdma+1
                local src=reg(p+7)
                if watched(bank) or (ctl&64~=0 and watched(src)) then
                    record("auditChannel",1,c,ctl,bank,lo,src)
                end
            else
                local size=reg(p+5)+256*reg(p+6)
                if size==0 then size=65536 end
                launch=launch+1 bytes=bytes+size update(size)
                if watched(bank) then record("auditChannel",0,c,ctl,bank,lo,size) end
            end
        end
    end
end
for _,a in ipairs({0x420b,0x80420b}) do hook(a,transfer,a+1,emu.callbackType.write) end
local function sample(t,n)
    local result={}
    for i=0,n-1 do result[i+1]=string.format("%02X",emu.read(i,t)) end
    return table.concat(result)
end
local function auditFinish()
    -- Read the file backing directly, outside CPU bus callbacks.
    for _,r in ipairs(ranges)do
        local p=r[1]+0x20
        record("auditBacking",p,emu.read(p,emu.memType.snesPrgRom))
    end
    record("auditTiming",nmi,launch,bytes,hdma,stamp)
    record("auditCgram",sample(emu.memType.snesCgRam,512))
    record("auditOam",sample(emu.memType.snesSpriteRam,544))
end
