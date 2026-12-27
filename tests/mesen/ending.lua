-- Redirect the first initialized Julian field event to AE4, including
-- its full introductory scene. The optional roster matches ending_ship.
local direct=route=="staff"
local target=direct and 0xaf1 or 0xae4
local warp,stage,holds=false,false,0
local function put(a,v) emu.write(a,v&255,emu.memType.snesWorkRam) end
local function bus(a) return emu.read(a,emu.memType.snesMemory,false) end
local function state(pc)
 record("end",pc,w(0xd51b),ptr(0x78),w(0xd0a7),w(0xef10),b(0xf319),b(0xf322),b(0xf000),
        w(0x130e),w(0x13a6),ptr(0x1300),b(0x149c),b(0x149d),w(0x149f),w(0x14a1))
end
local seen={}
local function sample(pc,op)
 if seen[pc] or not warp then return end
 seen[pc]=true
 local s=emu.getState()
 record("cpu",pc,op,s["cpu.ps"],s["cpu.dbr"],s["cpu.d"],s["cpu.a"],s["cpu.x"],s["cpu.y"],s["cpu.sp"])
end
hook(0xc01b4c,function(pc)
 if direct and w(0x8d)==0x846 and not warp then
    put(0x8d,target) put(0x8e,target>>8)
    warp=true
 end
 if warp then record("request",pc,w(0x8d),w(0xd0a7),ptr(0x78)) end
end)
local panel,page,show,done
hook(0xc01bc6,function(pc)
 if not warp and ptr(0x78)==0xfc142e then
    state(3)
    put(0x78,0x1a) put(0x79,0xb0) put(0x7a,0xfc)
    put(0x7b,0xfe) put(0x7c,0xb0) put(0xd51b,0xe4) put(0xd51c,0xa)
    warp=true
 end
 if not warp then return end
 if not stage and w(0xd51b)==target then
    state(1)
    if direct then
        local pos=w(0x7b)-8
        assert(b(0x7a)==0xfc and bus(0xfc0000+pos+7)==0x1b)
        put(0x78,pos) put(0x79,pos>>8)
    elseif route=="pair" then
        put(0xf319,2)
        put(0xf483,(b(0xf483)&15)|0xc0)
    else
        assert(route=="convoy")
        put(0xf319,6)
        for i,id in ipairs({17,30,14,34,24}) do
            local p=0xf000+i*128
            put(p,id) put(p+1,id==34 and 18 or id)
            put(p+0x16,80+i) put(p+0x17,0) put(p+0x1b,20+i)
        end
    end
    record("cast",b(0xf319),b(0xf483),b(0xf000),b(0xf080),b(0xf100),b(0xf180),b(0xf200),b(0xf280))
    stage=true
    state(2)
 end
 local p=ptr(0x78)
 local code=bus(p)
 record("step",p,code,bus(p+1),w(0xd51b),w(0xd0a7),w(0xef10),b(0xf483),b(0xf4c0))
 if code==0x2b and bus(p+1)==255 then
    holds=holds+1
    panel=frame+25
 end
end)
for _,at in ipairs({0xc2fd6f,0xc2fdb8,0xc2fe61,0xc2feda,0xc2fe09,0xc2fe04,0xc2fee5,0xc2ff0b,0xc3fc03,0xea8000,0xc0bb7c,0xc067ae}) do
 hook(at,function(pc) if warp then state(pc) end end)
end
hook(0xebed47,function(pc)
    record("line",b(0x149d),b(0x965),b(0x97e),b(0x97f),ptr(0x9b0),b(0x149c))
end)
hook(0xc2fed2,function(pc)
 page=b(0x149c)+1 show=frame+70 state(pc)
end)
hook(0xc2ff05,function(pc) if not done then done=frame+60 state(pc) end end)
hook(0xc2fd6f,sample,0xc2ffff)
hook(0xebea00,sample,0xebffff)
hook(0xc3fc03,sample,0xc3ffff)
hook(0xc0ba49,sample,0xc0bc53)
hook(0xea8000,sample,0xeaffff)
hook(0xc0be47,sample,0xc0bfa7)
hook(0xc3b6e9,sample,0xc3b9ff)
hook(0xc3fc59,function(pc) record("caption",pc,b(0x3a6),w(0x130e),emu.getState()["cpu.a"]&255) end)
local length=direct and 15500 or 47000
run(length,function(f)
 if direct and f<820 or not direct and not warp then return opening(0,false) end
end,function(n)
 if n==panel then screen("panel"..holds) end
 if n==show and (direct or page==1) then screen("page"..page) end
 if n==done then screen("end") end
 if n%1000==0 then state(0) end
 if not direct and (n==3500 or n==6500 or n==9500) then screen("movie"..n) end
end)
