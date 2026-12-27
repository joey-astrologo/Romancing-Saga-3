-- Adapt the controller-only Japanese equipment sequence.
frame=7800
hook(0x00FF00,function()
    local f=assert(io.open(os.getenv("HOME").."/seed.mss","rb"))
    emu.loadSavestate(f:read("*all"))
    f:close()
    record("room",b(0xF000),b(0x76),w(0xD0A7),w(0xD9AA),w(0xD9AC),w(0xF31A))
end)
local keys={[7860]="select",[7980]="a",[8070]="a",[8190]="down",[8250]="down",
            [8310]="down",[8370]="down",[8490]="a",[8580]="up",[8670]="a",
            [8790]="b",[8910]="b"}
if route=="wear" then keys[8580]=nil end
if route=="cancel" then keys[8670]="b" end
if route=="limit" then
    hook(0xC50003,function()
        for i=0,31 do
            emu.write(0xF32A+i*2,0x20+i,emu.memType.snesWorkRam)
            emu.write(0xF32B+i*2,1,emu.memType.snesWorkRam)
        end
    end)
end
local seen={}
hook(0xC50000,function(pc,op)
    if seen[pc] then return end
    seen[pc]=true
    local s=emu.getState()
    record("cpu",pc,op,s["cpu.ps"],s["cpu.dbr"],s["cpu.d"],s["cpu.a"],
           s["cpu.x"],s["cpu.y"],s["cpu.sp"])
end,0xC5FFFF)
-- Sample each provisional substitution, restoration, and attempted commit separately.
for _,pc in ipairs({0xC55B64,0xC55B94,0xC55BB1,0xC55BC7,0xC55BD4,0xC55B3E,0xC55C10,
                    0xC5654D,0xC56641,0xC56714,0xC567FE,0xC56873,0xC56977}) do
    hook(pc,function(a)
        record("detail",a,b(0x6DA),b(0x3D84),b(0x3D85),hex(0xF047,8),hex(0x3D42,3),
               hex(0xF32A,64),b(0x65A),b(0x65B),hex(0x4F04,9))
    end)
end
local function snap()
    record("gear",b(0x6D6),b(0x6D7),hex(0x3D40,10),hex(0xF000,128),hex(0xF32A,64),hex(0x4F81,7))
end
run(9000,function(f) return keys[f] or keys[f-1] end,function(f) if f%30==0 then snap() end end)
