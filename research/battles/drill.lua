-- Observer for the actual playtest images. Controller input only.
hook(0xc222dd,function() record("menu",hex(0x14ed,1+b(0x14ed)),b(0x953),b(0x926)) end)
hook(0xc229cb,function() record("select",b(0x1590),b(0x953)) end)
hook(0xc26218,function() record("turn",hex(0x1611,18),hex(0x1588,15),b(0x953)) end)
hook(0xc26a47,function()
    local p=w(0x99e)
    record("move",p,b(p+8),b(p+5),b(0x953),b(0x920),w(0x2014),w(0x2094),w(0x2294))
end)
hook(0xc27a82,function() record("magic",w(0x9b6)) end)
hook(0xfed379,function() record("fresh",b(0x920),b(0x953),b(0x955),b(0x954),b(0x1596)) end)
run(case.frames,function(n) return keys[n] end,function(n)
    if case.photos[n] then screen(tostring(n)) end
    if n==case.frames then record("last",w(0xd0a7),b(0xf323),b(0x926),b(0x920)) end
end)
