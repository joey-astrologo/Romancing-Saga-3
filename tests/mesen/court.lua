-- Queue the government menu in an idle room. Suppress the separate D8 warning.
frame=7800
local function put(a,v) emu.write(a,v&255,emu.memType.snesWorkRam) end
hook(0x00FF00,function()
    local f=assert(io.open(os.getenv("HOME").."/seed.mss","rb"))
    emu.loadSavestate(f:read("*all"))
    f:close()
end)
local function state(pc)
 record("throne",pc,w(0xd51b),ptr(0x78),b(0x76),b(0xf4e6),b(0xf4e7),w(0xf31c),w(0xf31e),w(0xd3c1),b(0xd3c0),hex(0xef00,32))
end
local started=false
hook(0xc0b013,function(pc)
 if started or frame<7805 or b(0xd6b9)~=0 or b(0xd6bd)~=255 then return end
 started=true
 state(pc)
 put(0xf4e6,route=="poor" and 0 or 100) put(0xf4e7,80)
 put(0xf4d6,0x50|(b(0xf4d6)&15))
 put(0xd6bd,9) put(0xd6be,0x10) put(0xd6bf,255) put(0xd6c0,0) put(0xd6bb,2) put(0xd6bc,0)
 state(1)
end)
hook(0xc01b4c,function(pc) record("request",pc,w(0x8d)) end)
local last=nil
hook(0xc01bc6,function(pc)
 if b(0x7a)==0xfc and w(0x78)~=last then
  last=w(0x78)
  if last>=0x5900 and last<=0x5b01 then state(pc) end
 end
end)
local seen={}
hook(0xc01b4c,function(pc,op)
 if not started or seen[pc] then return end
 seen[pc]=true
 local s=emu.getState()
 record("cpu",pc,op,s["cpu.ps"],s["cpu.dbr"],s["cpu.d"],s["cpu.a"],
        s["cpu.x"],s["cpu.y"],s["cpu.sp"])
end,0xc033ff)
local keys={[7980]="down",[8025]="down",[8070]="down",[8115]="a",[8325]="a",[8535]="b",[8730]="b"}
if route=="average" then keys[8235]="down" end
if route=="heavy" then keys[8235]="down" keys[8280]="down" end
local decline=false
local function control(f)
 if f>=8900 and f%90<4 then
   if ptr(0x78)==0xfc6e36 then
      if route=="average" and not decline then
        if f%90==3 then decline=true end
        return "down"
      end
      return "a"
   end
   if ptr(0x78)==0xfc595e then return "b" end
   return "a"
 end
 if route=="quit" and f>=7980 then if f<7984 then return "b" end return end
 for k,v in pairs(keys) do if f>=k and f<k+4 then return v end end
end
run(10500,control,function(n) if n%90==0 then state(0) end end)
