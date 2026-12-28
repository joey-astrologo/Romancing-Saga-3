-- Cold controller route through Katarina's first and second 401, then
-- continue through the 40D arrest. Observe windows and post-scene effects.
local function keys(f)
    if f<start then return opening(7,false) end
    local t=f-start
    if t<24 then return "down" end
    if t<130 then return "left" end
    if t<300 then return "down" end
    if t<424 then return "left" end
    if t<500 then return "down" end
    if t>=1200 and t<1240 then return "up" end
    if t>=1400 and t<1460 then return end
    if f%30<4 then return "a" end
end
hook(0xC01B4C,function() record("event",w(0x8D),ptr(0x78)) end)
hook(0xC01BC6,function()
    if w(0xD51B)==0x40D then record("fetch",ptr(0x78),w(0xD5A5),b(0xD5A7),b(0xD5E7)) end
end)
local function status()
    record("status",b(0x76),w(0xD51B),w(0xD0A7),w(0xD9AA),w(0xD9AC),b(0xF4AA),
           w(0xD5A5),b(0xD5A7),b(0xD5E7),b(0xD627),b(0xD667),b(0x77))
end
run(13200,keys,function(f)
    if f>=start+1900 and f%30==0 then status() end
    if f==start+2000 then status() screen("interim") end
end,function()
    record("party",hex(0xF300,8),hex(0xF30E,28),hex(0xF32A,64))
    record("flags",hex(0xF46A,246))
    status()
end)
