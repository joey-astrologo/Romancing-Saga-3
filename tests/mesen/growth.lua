-- Controller-only forest fight. R on the first decision followed by A pulses.
frame=9800
hook(0x00FF00,function()
    local f=assert(io.open(os.getenv("HOME").."/seed.mss","rb"))
    emu.loadSavestate(f:read("*all"))
    f:close()
    record("party",hex(0xF000,768),b(0xF319),b(0xF532))
end)
local seen={}
local function sample(pc,op)
    if seen[pc] then return end
    seen[pc]=true
    local s=emu.getState()
    record("cpu",pc,op,s["cpu.ps"],s["cpu.dbr"],s["cpu.d"],s["cpu.a"],
           s["cpu.x"],s["cpu.y"],s["cpu.sp"])
end
hook(0xC2DB00,sample,0xC2E000)
hook(0xC202A3,sample,0xC20416)
hook(0xC2CD7A,sample,0xC2CE54)
local growing=false
for _,site in ipairs({0xDB8E,0xDBBC,0xDBE6,0xDC07,0xDC52,0xDC53,0xDC8A,0xDCB3,0xDCE8,0xDCED,
                     0xDD34,0xDD54,0xDD91,0xDDB1,0xDDCD,0xCD7A,0xCDB7,0xCDF7}) do
    hook(0xC20000+site,function(pc)
        if pc==0xC2DB8E then growing=false end
        if pc==0xC2DBE6 then growing=true end
        local p=w(0x9B8)
        local s=emu.getState()
        record("growth",pc,p,hex(p,128),hex(0x1489,17),w(0x914),b(0x922),ptr(0x9B0),
               s["cpu.a"],s["cpu.x"],s["cpu.y"],b(0x2032))
        if pc==0xC2DC52 then growing=false end
    end)
end
for _,pc in ipairs({0xC2032E,0xC20378}) do
    hook(pc,function(a)
        if growing then record("roll",a,w(0x914),b(0x9BF),b(0x9C0),w(0x98A)) end
    end)
end
local function control(f)
    if f>=10560 and f<10620 then
        if f<10564 then return "r" end
    elseif f%30<4 then return "a" end
end
run(12700,control,nil,function() record("party",hex(0xF000,768),b(0xF319),b(0xF532)) end)
