-- Julian's first active field. Adapted from the sibling tank_scene and fusion
-- probes. Preserve VM bank/limit contracts and operate menus by controller.
local tank=route=="zweig" or route=="forest"
local warp,stage,battle=false,0,nil
local function put(a,v) emu.write(a,v&255,emu.memType.snesWorkRam) end
local function state(pc)
 record("lesson",pc,w(0xd51b),ptr(0x78),b(0x76),w(0xd0a7),b(0xf4cb),
      w(0xf52e),w(0xf530),b(0xf4ac),b(0xf4a3),b(0x1306),b(0xd3bf),b(0xd3c1))
end
local seen={}
local function sample(pc,op)
    if seen[pc] then return end
    seen[pc]=true
    local s=emu.getState()
    record("cpu",pc,op,s["cpu.ps"],s["cpu.dbr"],s["cpu.d"],s["cpu.a"],
           s["cpu.x"],s["cpu.y"],s["cpu.sp"])
end
hook(0xc01b4c,function(pc) if warp then record("request",pc,w(0x8d)) end end)
local keys={}
local function tap(n,k) for i=n,n+2 do keys[i]=k end end
hook(0xc01bc6,function(pc)
 if not warp and (ptr(0x78)==0xfce0f5 or ptr(0x78)==0xfc142e) then
   local id,first,last=0x984,0xfc73c3,0x7414
   if tank then
     if route=="zweig" then id,first,last=0x5b4,0xfb8f38,0x8f55
     else id,first,last=0x5b5,0xfb8f55,0x8f70 end
     put(0xf4ac,0x13)
   else
     put(0xf4c8,b(0xf4c8)|0x40)
     put(0xf4cb,(b(0xf4cb)&0xf0)|(route=="none" and 0 or route=="missing" and 2 or 15))
   end
   put(0x78,first) put(0x79,first>>8) put(0x7a,first>>16)
   put(0x7b,last) put(0x7c,last>>8) put(0xd51b,id) put(0xd51c,id>>8)
   warp=true
   state(1)
 end
 if not warp then return end
 local op=emu.read(ptr(0x78),emu.memType.snesMemory,false)
 if op==0x19 then battle=frame state(pc)
 elseif op==0x11 then state(pc)
 elseif not tank then
   if op==0x27 or op==0x31 then
     stage=stage+1
     local target=stage==1 and 3 or ({galaxy=0,flare=1,wall=2,tempest=3})[route] or 0
     for i=1,target do tap(frame+22*i,"down") end
     tap(frame+22*target+30,"a")
   elseif op==0x2f then state(pc)
   elseif op==0x2c then tap(frame+40,"a")
   elseif op==0x17 then state(pc) end
 end
end)
for _,addr in ipairs({0xc20000,0xc2004f,0xc0cddc,0xc0cdc5,0xc01ad7,0xc01b19}) do hook(addr,state) end
hook(0xc01ad7,function(pc,op) if warp then sample(pc,op) end end,0xc03ad5)
hook(0xc0b013,function(pc,op) if warp then sample(pc,op) end end,0xc0dfff)
local function control(f)
 if not warp then return opening(0,false) end
 if (route=="none" or route=="missing") and f>=1830 and f%60<4 and b(0x76)~=0 then return "a" end
 if battle and f-battle>=360 and f%45<3 then return "a" end
 return keys[f]
end
run(tank and 2400 or 2200,control,nil,function() state(0) end)
