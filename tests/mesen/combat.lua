-- Observe a single encounter, from the controller checkpoint through the first
-- field handoff. C2 and FE share the actor and command overlays.
frame=9800
local function put(a,v) emu.write(a,v&255,emu.memType.snesWorkRam) end
local function party(tag,pc)
    record(tag,pc,b(0xF319),w(0xD0A7),w(0xD9AA),w(0xD9AC),b(0xF532),
           hex(0xF000,768),hex(0xF31A,80),b(0x76),w(0xD51B),b(0xD018),b(0xF4A2))
end
hook(0x00FF00,function()
    local f=assert(io.open(os.getenv("HOME").."/seed.mss","rb"))
    emu.loadSavestate(f:read("*all"))
    f:close()
    party("forest",0)
end)
local active,done,prev=false,false,0
local function snapshot(pc)
    record("phase",pc,b(0x927),b(0x91B),b(0x950),b(0x951),w(0x914),b(0x92D),
            hex(0x2000,1280),hex(0x153D,150),hex(0x1681,140))
end
hook(0xC20000,function(a)
    if done then return end
    active=true
    party("enter",a)
end)
hook(0xC0B013,function(a)
    if not active then return end
    party("field",a)
    active=false
    done=true
end)
local seen={}
local function sample(pc,op)
    if not active then return end
    prev=pc
    if seen[pc] then return end
    seen[pc]=true
    local s=emu.getState()
    record("cpu",pc,op,s["cpu.ps"],s["cpu.dbr"],s["cpu.d"],s["cpu.a"],
           s["cpu.x"],s["cpu.y"],s["cpu.sp"])
end
hook(0xC20000,sample,0xC2FFFF)
hook(0xFE9000,sample,0xFEFFFF)
hook(0x7E2000,function(a,v)
    if not active or frame<10480 or b(0x927)>6 then return end
    local offset=a&127
    if (offset>=4 and offset<=7) or (offset>=20 and offset<=29) then
        record("actor",prev,a&65535,b(a&65535),v,w(0x9B8),w(0x9BA),w(0x914))
    end
end,0x7E24FF,emu.callbackType.write)
for _,site in ipairs({0x1DF4,0x1E08,0x44EF,0x52BC,0x60CA,0xD1FF,0xDA2E,0xE280,0x0837}) do
    hook(0xC20000+site,function(pc)
        if not active then return end
        snapshot(pc)
    end)
end
for _,site in ipairs({0x0033,0x0BCF,0x37CB,0x380B,0x3BE1,0x3BEB,0x3BF9,0x3CD9,0xCC41,
                     0xCC78,0xD288,0xD464,0xD5A3,0xDB7C,0xDFEB,0xE088,0xE09C,0xE0BC,0xE0C1,0xE0C4}) do
    hook(0xC20000+site,function(pc)
        if not active then return end
        local s=emu.getState()
        record("battle",pc,s["cpu.a"],s["cpu.x"],s["cpu.y"],w(0x9B8),w(0x9BA),
               w(0x99E),b(0x91B),b(0x946),w(0x914),b(0x927))
    end)
end
hook(0xC2032E,function(pc)
    if active then
        local s=emu.getState()
        record("rand",pc,w(0x914),b(0x9BF),b(0x9C0),w(s["cpu.sp"]+1))
    end
end)
hook(0xC20378,function(pc)
    if active then record("rand",pc,w(0x914),b(0x9BF),b(0x9C0)) end
end)
local set=false
hook(0xC29A81,function()
    if route~="defeat" or set or w(0x9B6)<0x2280 or w(0x9E9)==0 then return end
    set=true
    snapshot(0)
    for n=0,4 do
        local p=0x2280+n*128
        put(p+20,p==w(0x9B6) and 1 or 0) put(p+21,0)
        if p~=w(0x9B6) then put(p+5,128) put(p+6,0) put(p+7,b(p+7)&0x84) end
    end
    snapshot(1)
end)
for _,site in ipairs({0xB74E,0x8F22,0x93E7,0x99D5,0x9A50,0x9A53,0x9A81,0x9AD3,0x9BBB,0x9A9B,
                     0x8AF6,0x8B8B,0x8C40,0xA377,0xA392,0xA2FF,0xA376,0xA44C}) do
    hook(0xC20000+site,function(pc)
        if not active then return end
        local s=emu.getState()
        local t=w(0x9B6)
        record("effect",pc,w(0x9B8),t,w(0x99E),w(0x9A0),w(0x9E9),w(0x9EB),b(0x91C),
               hex(t,36),hex(0x9D9,12),b(0x9F5),b(0x9F6),w(0x98A),b(0x9BF),
               s["cpu.a"]&255,s["cpu.y"],b(0x93B),hex(w(0x9A0),14),b(0x921),w(0x914))
    end)
end
for _,site in ipairs({0x6141,0x6206,0x6231,0x6286,0x5AE6,0x5B16,0xBC72,0xBCA0,0x5305}) do
    hook(0xC20000+site,function(pc)
        if not active then return end
        record("order",pc,w(0x9B8),w(0x99E),hex(0x153D,150),hex(0x162B,12),hex(0x1611,26),
               b(0x982),b(0x983),b(0x9BF),b(0x938),w(0x914),hex(w(0x9B8)+0x37,18))
    end)
end
local function control(f)
    if done then return end
    if route=="escape" and f>=10500 and f<10560 then
        if f<10504 then return "r" end
        return
    end
    if route=="victory" and f>=10560 and f<10620 then
        if f<10564 then return "r" end
        return
    end
    if route=="spell" and f>=10860 and f<10920 then
        if f<10864 then return "left" end
        if f>=10898 and f<10902 then return "a" end
        return
    end
    if route=="skill" and f>=10680 then
        if f<10684 then return "down" end
        if f>=10710 and f<10714 then return "a" end
        if f>=10730 and f<10734 then return "up" end
        if f>=10755 and (f-10755)%30<4 then return "a" end
        return
    end
    if f%30<4 then return "a" end
end
local last=({escape=10780,victory=12450,defeat=11680,skill=13190,spell=12810,normal=13320})[route]
run(last,control,nil,function() party("end",0) end)
