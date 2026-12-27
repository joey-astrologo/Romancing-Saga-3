-- Room checkpoint from the corresponding cartridge. The map run supplies
-- field action 14. The warehouse run changes service and starts with one stack.
frame=7800
local atlas=route=="atlas" or route=="auto_atlas"
local function put(a,v) emu.write(a,v&255,emu.memType.snesWorkRam) end
local hit={}
local function snap(pc)
    record("panel",pc,b(0x600),b(0x601),b(0x6D6),b(0x3D7F),b(0x3D83),b(0x3D84),
           b(0x3D85),b(0xF544),b(0xF545),b(0xF32A),b(0xF32B),b(0xF37B),
           b(0x3D92),w(0xD0A7),b(0x76),ptr(0x1300),b(0x3D8A),b(0x3D8F),b(0x1311),w(0x1312),b(0x1318),b(0x2220),w(0x2b46),b(0xf4e8),w(0x6d2),w(0x6d4))
end
hook(0x00FF00,function()
    local f=assert(io.open(os.getenv("HOME").."/seed.mss","rb"))
    emu.loadSavestate(f:read("*all"))
    f:close()
    snap(1)
end)
local staged=false
hook(0xc0b013,function(pc)
    if not atlas or staged or frame<7805 or b(0xd6b9)~=0 or b(0xd6bd)~=255 then return end
    staged=true
    put(0xd6bd,0x14) put(0xd6be,0) put(0xd6bf,255) put(0xd6c0,0) put(0xd6bb,2) put(0xd6bc,0)
    put(0x1311,0) put(0x1318,0)
    if route=="auto_atlas" then
        put(0xd6bd,0x17) put(0xd6be,0x64) put(0xef00,1)
        put(0xf4e8,(b(0xf4e8)&240)|4)
    end
    snap(pc)
end)
hook(0xc53000,function(pc)
    if route=="vault" and not staged then
        staged=true
        put(0x600,7) put(0x601,0)
        for i=0,31 do put(0xF32A+2*i,255) put(0xF32B+2*i,0) end
        put(0xF32A,17) put(0xF32B,3)
        for i=0,254 do put(0xF36A+i,0) end
    end
    snap(pc)
end)
hook(0xC50000,function(pc,op)
    if hit[pc] then return end
    hit[pc]=true
    local s=emu.getState()
    record("cpu",pc,op,s["cpu.ps"],s["cpu.dbr"],s["cpu.d"],s["cpu.a"],
           s["cpu.x"],s["cpu.y"],s["cpu.sp"])
end,0xC5FFFF)
for _,pc in ipairs({0xc50000,0xc5078d,0xc50c64,0xc50c88,0xc50ca2,0xc0b8d7,0xc53d5c,0xc549b7,0xc57a42,0xc57b41,0xc57bb7,
    0xc57cbc,0xc57e65,0xc59de8,0xc5a06d,0xc5a195,0xc5a25a,0xc53854,0xc0b874}) do
    hook(pc,snap)
end
local keys={}
if not atlas then keys[7860]="select" end
local nextFrame=7980
local function sequence(list)
    for key in list:gmatch("%S+") do
        keys[nextFrame]=key
        nextFrame=nextFrame+90
    end
end
if route=="atlas" then sequence("up right b")
elseif route=="auto_atlas" then keys={}
elseif route=="vault" then sequence("a a a b down a a a b b")
elseif route=="options" then sequence("up up a right left down right left b b")
elseif route=="arts" then sequence("down a a down up b b down a a b b down down a down b b")
else error("unknown case") end
run(atlas and 8500 or 9600,function(f)
    if f%15<4 then return keys[f-f%15] end
end,function(f) if keys[f] then snap(2) end end,function() snap(0) end)
