-- Redirect the opening request to the goblin battle. Change a single
-- count when the EF script checks combatants. The game derives the result.
local function put(a,v) emu.write(a,v&255,emu.memType.snesWorkRam) end
local function state(pc)
 record("event",pc,w(0xd51b),ptr(0x78),b(0x76),w(0xd0a7),w(0x1315),b(0xf4a3),
     w(0x130d),w(0x130f),w(0x354),ptr(0x358),w(0x16cd1),w(0x16cd3),w(0x16cf9),w(0x17c86),
     w(0x17f5e),b(0x3a8),b(0x3a9),hex(0xfaf8,8),b(0x16ceb),b(0x16cee),w(0x17f61))
end
local redirected=false
hook(0xc01b4c,function(pc)
 if w(0x8D)==0x846 and not redirected then
   local id=0x85b
   put(0x8D,id) put(0x8E,id>>8) redirected=true
 end
 record("request",pc,w(0x8d))
end)
local seen={}
local function sample(pc,op)
    if seen[pc] then return end
    seen[pc]=true
    local s=emu.getState()
    record("cpu",pc,op,s["cpu.ps"],s["cpu.dbr"],s["cpu.d"],s["cpu.a"],
           s["cpu.x"],s["cpu.y"],s["cpu.sp"])
end
hook(0xc0b92c,sample,0xc0b977)
local forced=false
hook(0xc30000,sample,0xc3008c)
hook(0xc3431b,sample,0xc34c72)
hook(0xc35769,sample,0xc362a6)
for _,addr in ipairs({0xc0b92c,0xc30000,0xc3431b,0xc3436a,0xc34395,0xc3441f,0xc34448,0xc35fa0,0xc35f9c,0xc3006f,0xc0b9ea}) do
  hook(addr,state)
end
hook(0xc35ebb,function(pc)
  if frame<2200 or forced then return end
  forced=true
  state(pc)
  if route=="army_win" then put(0x16cd3,b(0x16cee))
  else put(0x16cd1,b(0x16ceb)) end
  state(1)
end)
local visited={}
hook(0xc3577e,function(pc)
   local s=emu.getState()
   local at=ptr(0x358)+s["cpu.y"]-1
   if not visited[at] then
      visited[at]=true
      record("op",at,s["cpu.x"],s["cpu.a"]&255)
   end
end)
local tick=0
hook(0xc34398,function(pc)
 tick=tick+1
 if tick%60==1 then state(pc) end
end)
local function control(f)
 if f<820 then return opening(0,false) end
 if f%60<4 then return "a" end
end
run(4400,control,function(n)
 if n>=900 and n%300==0 then state(0) end
end)
