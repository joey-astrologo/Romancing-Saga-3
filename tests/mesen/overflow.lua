-- One sale with cash over the carry threshold. Verify the reserve cascade.
frame=7800
hook(0x00FF00,function()
    local f=assert(io.open(os.getenv("HOME").."/seed.mss","rb"))
    emu.loadSavestate(f:read("*all"))
    f:close()
    record("room",b(0xF000),b(0x76),w(0xD0A7),w(0xD9AA),w(0xD9AC),w(0xF31A))
end)
local function snap(kind)
    record(kind,w(0xF31A),w(0xF31C),w(0xF31E),b(0xF32A),b(0xF32B))
end
hook(0xC53000,function()
    local function put(a,v) emu.write(a,v&255,emu.memType.snesWorkRam) end
    put(0x600,8) put(0x601,2)
    for i=0,5 do put(0xF31A+i,255) end
    put(0xF31A,9999) put(0xF31B,9999>>8)
    put(0xF31C,254)
    if route=="carry" then put(0xF31E,1) put(0xF31F,0) end
    put(0xF32A,106) put(0xF32B,1)
    snap("fixture")
end)
for _,pc in ipairs({0xC5AD43,0xC5AD63,0xC5AD6C,0xC53854}) do
    hook(pc,function(a) record("sale",a) snap("funds") end)
end
local keys={[7860]="select",[7980]="down",[8100]="a",[8220]="a",[8340]="a",[8580]="b",[8700]="b"}
run(8940,function(f)
    if f%15<4 then return keys[f-f%15] end
end,nil,function() snap("end") end)
