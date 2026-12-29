-- Match the phase 7 cinematic cadence reader on the long ending route.
local ticks=0
hook(0xeab2e3,function() ticks=ticks+1 end)
for _,a in ipairs({0xea9601,0xeaadcc,0xfcb029,0xfcb02b}) do
    hook(a,function(pc) record("movie",pc,ticks) end)
end
hook(0xc01bc6,function()
    local p=ptr(0x78)
    if p==0xfcb029 or p==0xfcb02b then record("clock",p,ticks) end
end)
