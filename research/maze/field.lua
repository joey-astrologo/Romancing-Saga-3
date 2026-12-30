-- Read-only field probe, appended to tests/mesen/routes.lua by probe.run.
local function reg(a) return emu.read(a,emu.memType.snesMemory,false) end
local function stamp(tag,...)
    local s=emu.getState()
    record(tag,s["ppu.scanline"],s["memoryManager.hClock"],s.masterClock,...)
end
local function sample(kind,first,count)
    local buf={}
    for i=1,count do buf[i]=string.format("%02X",emu.read(first+i-1,kind)) end
    return table.concat(buf)
end
local last,top,low=0,0,65536
local displayValue
hook(0xc03c3d,function()
    last=w(0xd0a7)
    stamp("load",last)
end)
hook(0xc04838,function()
    stamp("begin",last)
end)
hook(0xc04a01,function()
    stamp("decoded",last,w(0xd2d9),w(0xd2db),w(0xd2dd))
end)
hook(0x7f0000,function(a)
    local i=a & 65535
    if atlasScratch and atlasScratch[last] and i>=atlasScratch[last] then
        if displayValue and displayValue & 128 == 0 then record("activeScratch",a,last) end
        return
    end
    if i>top then top=i end
    if i<low then low=i end
end,0x7fffff,emu.callbackType.write)
-- Windows are individual byte ranges from the disposable placement ledger.
-- Watch every read and execution, including before Continue and on return.
local function audit(row)
    local count,lo,hi=0,row[2],row[1]
    hook(row[1],function(a)
        count=count+1
        if last~=row[3] and last~=row[4] then
            local valid=false
            for i=5,#row do if row[i]==last then valid=true end end
            if not valid then record("alias",a,last) end
        end
        if a<lo then lo=a end
        if a>hi then hi=a end
    end,row[2]-1,emu.callbackType.read)
    hook(row[1],function(a) record("exec",a) end,row[2]-1)
    return function() record("span",row[1],count,lo,hi) end
end
local checks={}
for i,row in ipairs(windows) do checks[i]=audit(row) end
local function finishField()
    for _,check in ipairs(checks) do check() end
end
local start,display,ports,cg=0,128,0,0
local ox,oy=0,0
hook(0x210d,function(a,v)
    if a==0x210d then ox=(ox>>8)+(v<<8) else oy=(oy>>8)+(v<<8) end
end,0x210e,emu.callbackType.write)
hook(0xff1229,function() stamp("page",last,display) end)
for _,pc in ipairs({0xff12f2,0xff130d}) do
    hook(pc,function()
        ports=ports+1
        if display&128==0 then record("visiblePage",pc) end
    end)
end
hook(0xff12ee,function()
    stamp("uploaded",last,ports,display)
    ports=0
end)
-- The PC immediately after STA shares its timestamp with the store.
-- Wait through that opcode (STZ, BRA or RTS) for a post-stall upper bound.
local pending=0
local after={[0xff0139]=0xff0137,[0xff0140]=0xff0198,
             [0xff01b0]=0xff01ce,[0xff012f]=0xff032d}
for pc in pairs(after) do
    hook(pc,function(a)
        if pending==after[a] then stamp("resume",pending) pending=0 end
    end)
end
local function dma(a,v)
    if v==0 or frame<450 then return end
    local s=emu.getState()
    local pc=s["cpu.k"]*65536+s["cpu.pc"]
    pending=pc
    for ch=0,7 do
        if v&(1<<ch)~=0 then
            local p=0x4300+16*ch
            local size=reg(p+5)+256*reg(p+6)
            local src=reg(p+2)+reg(p+3)*256+reg(p+4)*65536
            if size==0 then size=65536 end
            for _,row in ipairs(windows) do
                if src<row[2] and src+size>row[1] then record("aliasDma",src,size) end
            end
            record("dma",s["ppu.scanline"],s["memoryManager.hClock"],s.masterClock,
                   pc,ch,reg(p+1),size,src,reg(p),display)
        end
    end
end
for _,base in ipairs({0,0x800000}) do
    hook(base+0x2100,function(a,v) display=v displayValue=v end,nil,emu.callbackType.write)
    hook(base+0x420b,dma,nil,emu.callbackType.write)
    hook(base+0x2122,function() cg=cg+1 end,nil,emu.callbackType.write)
    hook(base+0x420c,function(a,v)
        if v~=0 and frame>=450 then record("hdma",v) end
    end,nil,emu.callbackType.write)
end
hook(0xff00b1,function()
    start=emu.getState().masterClock
end)
hook(0xff030c,function()
    if frame>=450 then
        stamp("rti",start,display,b(0xd900),b(0xd909),w(0xd93f),w(0xd941))
    end
end)
local function observeField(n)
    if n<450 then return end
    local s=emu.getState()
    record("state",s.masterClock,ptr(0x1300),w(0xd0a7),w(0xd9aa),w(0xd9ac),
           b(0xd900),b(0xd909),w(0xd93f),w(0xd941),low,top,display,cg,ox,oy)
    cg=0
    top,low=0,65536
    -- The host can present a recently finished frame. Retain the short
    -- history of poses and matching register pairs for exact comparisons.
    for i=0,5 do
        if screens[n+i] and ptr(0x1300)==0xff00b1 then
            record("pose",sample(emu.memType.snesSpriteRam,0,544),
                   sample(emu.memType.snesVideoRam,0xc000,0x700),
                   sample(emu.memType.snesCgRam,0x100,32))
            break
        end
    end
    if screens[n] then
        record("view",hex(0xd0c9,12),hex(0xd2d9,21))
    end
    if full[n] then
        local stop=w(0xd2dd)
        record("planes",hex(0x10000,stop))
        record("chars",sample(emu.memType.snesVideoRam,0,20480))
        record("pal",sample(emu.memType.snesCgRam,32,224))
    end
end
