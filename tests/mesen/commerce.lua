-- Pidona business fixture on an initialized field. Queue ACB and set DC.
-- Input sequence adapted from trade_panels.lua in the translation project.
local offset=6973
frame=7800
local function put(a,v) emu.write(a,v&255,emu.memType.snesWorkRam) end
hook(0x00FF00,function()
    local f=assert(io.open(os.getenv("HOME").."/seed.mss","rb"))
    emu.loadSavestate(f:read("*all"))
    f:close()
end)
local function trade(pc)
 record("trade",pc,w(0xd51b),ptr(0x78),b(0x76),w(0x1315),b(0xa4a),b(0xb00),b(0xb01),b(0xb02),
      w(0xaaa2),w(0xaaa4),w(0xaa47),b(0xb859),b(0xcdd0),b(0xcdca),w(0xf54e),hex(0xfa49,96),w(0xd0a7))
end
local started=false
hook(0xc0b013,function(pc)
 if started or frame<7805 or b(0xd6b9)~=0 or b(0xd6bd)~=255 then return end
 started=true
 put(0xf4d8,0x10+(b(0xf4d8)&15))
 put(0xd6bd,10) put(0xd6be,0xcb) put(0xd6bf,255) put(0xd6c0,0) put(0xd6bb,2) put(0xd6bc,0)
end)
hook(0xc01b4c,function(pc) record("request",pc,w(0x8d)) end)
local seen={}
local function sample(pc,op)
    if seen[pc] then return end
    seen[pc]=true
    local s=emu.getState()
    record("cpu",pc,op,s["cpu.ps"],s["cpu.dbr"],s["cpu.d"],s["cpu.a"],
           s["cpu.x"],s["cpu.y"],s["cpu.sp"])
end

hook(0xc0bc29,sample,0xc0bc53)
local forced=false
hook(0xc0be47,sample,0xc0bfa7)
hook(0xc428eb,function(pc)
   local n=w(0xa24)//8
   record("rank",pc,n,b(0xcdd0),hex(0xcdd2,6),hex(0xb000,math.min(n,256)*8),b(0xcdcd))
end)
hook(0xc40000,sample,0xc4ffff)
for _,addr in ipairs({0xc0bc29,0xc0bc53,0xc0ba49,0xc40000,0xc4bf50,0xc47745,0xc47769,0xc4c5be,0xc42293,0xc4c04e,0xc4c42f,0xc4c466,0xc474a0,0xc4758d,0xc47533,0xc4762b,0xc4761f,0xc468a0}) do
  hook(addr,trade)
end
local stepped=false
hook(0xc471d6,function(pc)
   if frame<offset+2530 or forced or route=="cancel" then return end
   forced=true
   record("gauge",pc,w(0xa41),w(0xa43),b(0xa4a))
   local up=route=="buy"
   put(0xa41,up and 2 or 254) put(0xa42,up and 0 or 255)
   put(0xa43,up and 254 or 1) put(0xa44,up and 255 or 0)
   record("gauge",1,w(0xa41),w(0xa43),b(0xa4a))
end)
for _,site in ipairs({0xc471e0,0xc471ef,0xc471f8}) do
 hook(site,function(pc)
  if forced and not stepped then
     if pc==0xc471f8 then stepped=true end
     record("gauge",pc,w(0xa41),w(0xa43),b(0xa4a),emu.getState()["cpu.a"])
  end
 end)
end
local keys={[1200]="right",[1260]="a",[1380]="right",[1500]="right",[1620]="a",[1740]="a"}
local seq="addaaruaaa....a.a.a.a.a.a.a"
for i=1,#seq do keys[1860+60*(i-1)]=({a="a",u="up",r="right",d="down"})[seq:sub(i,i)] end
-- In the dedicated probe, leave the bid list with B instead of confirming
-- the first firm. Stop after the return to the negotiation.
if route=="bid_back" then keys[2100]="b" end
local function control(f)
 f=f-offset
 if f%60>=4 then return end
 if route=="cancel" then
    if f==1200 then return "b" end
 else
    return keys[f-f%60] or (f>=3600 and f<3720 and "b" or nil)
 end
end
run(offset+(route=="bid_back" and 2280 or route=="cancel" and 1800 or 4200),control,function(n)
 if (n-offset)%150==0 then trade(0) end
end)
