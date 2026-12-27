-- Based on the sibling bracket probe. Enter at the draw in event 5CC.
local function put(a,v) emu.write(a,v&255,emu.memType.snesWorkRam) end
local function state(pc)
 record("draw",pc,w(0xd51b),ptr(0x78),b(0x76),w(0xd0a7),b(0xf4a3),hex(0x700,12),w(0x70c),b(0x70e),
        w(0x1300),b(0x1302),b(0x141a),b(0x926),w(0x950),w(0x2014),w(0x2314),b(0xf319),w(0xf002),b(0xf4a2))
end
local warp,jump=false,false
hook(0xc01b4c,function(pc)
 if w(0x8D)==0x846 and not warp then
   put(0x8D,0xcc) put(0x8E,5) warp=true
 end
 record("request",pc,w(0x8d))
end)
hook(0xc01bc6,function(pc)
 if warp and not jump and w(0x78)==0x9756 then put(0x78,0xa7) jump=true state(pc) end
end)
local seen={}
local function sample(pc,op)
    if seen[pc] then return end
    seen[pc]=true
    local s=emu.getState()
    record("cpu",pc,op,s["cpu.ps"],s["cpu.dbr"],s["cpu.d"],s["cpu.a"],
           s["cpu.x"],s["cpu.y"],s["cpu.sp"])
end
hook(0xc5b500,sample,0xc5cbff)
hook(0xc20000,sample,0xc20fff)
hook(0xc2e280,sample,0xc2e6fa)
for _,addr in ipairs({0xc5ca21,0xc5c150,0xc5c1b7,0xc20000,0xc21df4,0xc2da2e,0xc2e280,0xc2004f}) do
 hook(addr,state)
end
-- Snapshot the actual random byte before each rejection or tie-break test.
for _,pc in ipairs({0xc5c2bf,0xc5c2e2,0xc5c337,0xc5c383,0xc5c656}) do
 hook(pc,function(addr)
    local s=emu.getState()
    record("roll",addr,s["cpu.a"]&255,s["cpu.x"],s["cpu.y"])
 end)
end
hook(0xc5f669,sample,0xc5f69b)
hook(0xc5c5e3,state)
hook(0xc5c0d2,function(pc)
 -- Exercise the native fill-to-final path from a valid round-zero draw.
 if route=="simulate" and b(0x70e)==1 then
    state(pc) put(0xf4a3,0) state(2)
 end
end)
hook(0xc5c601,function(pc)
 record("pairs",pc,b(0x70e),w(0x70c),b(0xf4a3),hex(0x70f,8))
end)
hook(0xc5c665,function(pc)
 record("match",pc,b(0x70e),b(0x644),b(0x645),b(0x646),b(0x647),hex(0x70f,8))
end)
hook(0xc5ca65,function(pc)
 local s=emu.getState()
 record("team",pc,s["cpu.x"],b(0x606),w(0x60a),s["cpu.d"],s["cpu.dbr"])
end)
local opened=false
hook(0xc5c197,function(pc)
 if opened then return end
 state(pc)
 opened=true
 if route=="final" or route=="win" then
   put(0x70e,4)
   if route=="win" then put(0x70c,0) put(0x70d,0x40) put(0xf4a3,1) end
   state(1)
 end
end)
hook(0xc21df4,function(pc)
 if (route=="advance" or route=="simulate") and b(0x70e)==0 then
   record("sides",pc,hex(0x2000,24),hex(0x2300,24),hex(0x2380,24))
   put(0x2014,0) put(0x2015,0)
   record("empty",pc,hex(0x2000,24))
 end
end)
local function menuScreen(label)
    local raw=emu.getScreenBuffer()
    record("pixels",#raw)
    if #raw==256*239 then return screen(label) end
    local t={}
    for i=1,#raw do t[i]=string.format("%06X",raw[i]&0xFFFFFF) end
    record("screen",label,table.concat(t))
end
local function control(f)
 if f<820 then return opening(0,false) end
 if f>=1650 and f<1654 or f>=2340 and f<2344 then return "a" end
 if f>=2590 and f<2594 then return "start" end
 if f>=3320 and f<3324 then return "b" end
 if f>=3700 and f%60<4 then
   if b(0x141a)==255 and f%180==0 then return "start" end
   if b(0x141a)==255 and f%180==60 then return "b" end
   return "a"
 end
end
run(({draw=5400,advance=9900,simulate=7000})[route] or 3000,control,function(n)
 if n==1510 then menuScreen("bracket") end
 if n>=900 and n%300==0 then state(0) end
end)
