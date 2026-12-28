-- Controller-only chapter to multi-member equipment and formation screens.
local slot=assert(({julian=0,thomas=1,mikhail=2,khalid=3,sarah=4,ellen=5,monika=6,katarina=7})[route])
local idle=({khalid=8150,mikhail=17600,monika=14900,katarina=7800})[route] or 9800
local keys={[60]="select"}
local nextKey=180
for key in ("a down a b b up up up a down up right left a b b b b"):gmatch("%S+") do
    keys[nextKey]=key
    nextKey=nextKey+90
end
local function state(pc)
    record("party",pc,b(0xf000),w(0xd0a7),b(0x76),b(0xf319),b(0x6d6),b(0x6d7),b(0x4f7f),
        b(0xf4a2),b(0xf322),b(0xf329),ptr(0x1300),b(0x938),w(0x600))
end
local function party()
    for i=0,b(0xf319)-1 do record("actor",i,hex(0xf000+i*128,128)) end
    record("bag",w(0xf31a),hex(0xf32a,64),hex(0xf322,8))
end
local last,seen,branches=nil,{},{}
local function sample(pc,op)
    if frame<idle then return end
    if last and not branches[last*0x1000000+pc] then
        record("edge",last,pc)
        branches[last*0x1000000+pc]=true
    end
    last=((op&31)==16) and pc or nil
    if seen[pc] then return end
    seen[pc]=true
    local s=emu.getState()
    record("cpu",pc,op,s["cpu.ps"],s["cpu.dbr"],s["cpu.d"],s["cpu.a"],s["cpu.x"],s["cpu.y"],s["cpu.sp"])
end
hook(0xc2e441,sample,0xc2fbff)
hook(0xc5378f,sample,0xc53cc6)
hook(0xc58543,sample,0xc585c9)
hook(0xc01b4c,function(pc) record("request",pc,w(0x8d)) end)
for _,pc in ipairs({0xc53000,0xc537da,0xc53be9,0xc5579f,0xc53854,0xc58543,0xc20000,0xc2e441,
                     0xc2e5dd,0xc2e85d,0xc2e942,0xc2e9a1,0xc2e9c5,0xc2e9e9,0xc2e9fd,0xc585a8}) do
    hook(pc,function(p) if frame>=idle then state(p) end end)
end
local shots={[400]="gear",[1050]="formation"}
local function capture(label)
    local raw=emu.getScreenBuffer()
    local t={}
    for i=1,#raw do t[i]=string.format("%06X",raw[i]&0xffffff) end
    record("screen",label,table.concat(t))
end
run(idle+1740,function(f)
    if f<idle then return opening(slot,false) end
    for i=0,3 do if keys[f-idle-i] then return keys[f-idle-i] end end
end,function(f)
    local d=f-idle
    if d==0 then party() end
    if keys[d] then state(1) end
    if shots[d] then capture(shots[d]) end
end,function() state(0) party() end)
