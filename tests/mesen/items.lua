-- Disposable fixtures derived from the sibling item_help_use route.
frame=7800
hook(0x00FF00,function()
    local f=assert(io.open(os.getenv("HOME").."/seed.mss","rb"))
    emu.loadSavestate(f:read("*all"))
    f:close()
    record("room",b(0xF000),b(0x76),w(0xD0A7),w(0xD9AA),w(0xD9AC),w(0xF31A))
end)
local id=assert(({single=224,group=233,atcap=224,move=224})[route])
local keys={[7860]="select",[7980]="down",[8040]="down",[8100]="down",[8160]="a",
            [8280]="a",[8370]="a",[8460]="a",[8700]="b",[8820]="b"}
if route=="move" then
    keys[8370]="down" keys[8580]="a" keys[8670]="up" keys[8760]="a"
    keys[8700]=nil keys[8820]=nil keys[8940]="b" keys[9060]="b"
end
local function snap(kind)
    record(kind,b(0x6DB),b(0x3D7F),b(0xF319),hex(0xF018,6),hex(0xF32A,8),b(0xF36A+id),b(0xF36D))
end
hook(0xC53000,function()
    local function put(a,v) emu.write(a,v,emu.memType.snesWorkRam) end
    for i,v in ipairs({id,2,3,2,5,2}) do put(0xF329+i,v) end
    for i=0,2 do
        put(0xF018+2*i,route=="atcap" and 40 or 1+i)
        put(0xF019+2*i,40)
    end
    snap("fixture")
end)
for _,a in ipairs({0x7206,0x737D,0x73D6,0x7447,0x745F,0x74A5,0x74BC,0x7501,0x76DB,
    0x7726,0x7789,0x77BF,0x7833,0x78F4,0x79FE,0x3854}) do
    hook(0xC50000+a,function(pc) record("item",pc,b(0x6DB),hex(0xF018,6),hex(0xF32A,8)) end)
end
local seen={}
hook(0xC57206,function(pc,op)
    if seen[pc] then return end
    seen[pc]=true
    local s=emu.getState()
    record("cpu",pc,op,s["cpu.ps"],s["cpu.dbr"],s["cpu.d"],s["cpu.a"],
           s["cpu.x"],s["cpu.y"],s["cpu.sp"])
end,0xC57A41)
run(9240,function(f)
    if f%15<4 then return keys[f-f%15] end
end,function(f)
    if keys[f] then snap("button") end
end,function() snap("end") end)
