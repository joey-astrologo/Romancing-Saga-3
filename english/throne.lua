
local function put(a,v) emu.write(a,v,emu.memType.snesWorkRam)end
hook(0xc01b4c,function(pc)
 if w(0x8d)==0x909 then
    put(0xf000,5)
    for i=0,7 do put(0xf300+i,NAME)end
 end
 record("request",pc,w(0x8d))
end)
run(10480,function(n)
 return keys[n]
end,function(n)
 if n>=10100 and n%40==0 then
    record("info",w(0xd51b),ptr(0x78),hex(0xf300,8))
    screen("t"..n)
 end
end)
