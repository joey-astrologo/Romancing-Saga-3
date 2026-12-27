-- A save-menu run begins at the verified room checkpoint. Each load has a
-- fresh emulator. Only the SRAM window is seeded before the first opcode.
local writer=route=="write"
local ram=emu.memType.snesMemory
local function snapshot(n)
    local t={}
    for i=0,8191 do t[i+1]=string.format("%02X",emu.read(0x306000+i,ram)) end
    record("sram",n,table.concat(t))
end
local function state(n)
    record("slot",n,w(0x600),b(0x6DC),b(0x6DB),b(0xF000),w(0xF014),w(0xD0A7),
           w(0xD9AA),w(0xD9AC),b(0xF485),b(0xF4AA),b(0x76),hex(0xF300,8))
end
if writer then frame=7800 end
hook(0x00FF00,function()
    local f=assert(io.open(os.getenv("HOME")..(writer and "/seed.mss" or "/seed.srm"),"rb"))
    local data=f:read("*all")
    f:close()
    if writer then emu.loadSavestate(data) else assert(#data==8192) end
    for i=0,8191 do emu.write(0x306000+i,writer and 255 or data:byte(i+1),ram) end
    snapshot(0)
    state(0)
end)
local seen={}
local function sample(pc,op)
    if seen[pc] then return end
    seen[pc]=true
    local s=emu.getState()
    record("cpu",pc,op,s["cpu.ps"],s["cpu.dbr"],s["cpu.d"],s["cpu.a"],
           s["cpu.x"],s["cpu.y"],s["cpu.sp"])
end
hook(0xC50000,sample,0xC5FFFF)
for _,site in ipairs({0x7F23,0x8397,0x8092,0x814B,0x8153,0x81AA,0x8236,0x84DF,
    0x84F2,0x84FF,0x851C,0xECCA,0xECF1,0xECF6,0xED74,0xEE17,0xEE1A,0xEE57,0xEF0A,0xEE50}) do
    hook(0xC50000+site,function(pc)
        local s=emu.getState()
        record("service",pc,s["cpu.a"],s["cpu.y"],b(0x606),b(0x607),b(0x6DC),
               b(0x648),w(0x638),w(0x63A),hex(0x43DE,18))
        if site==0xECF6 or site==0xEE50 then record("work",pc,hex(0xF000,3584),hex(0x43DE+0xAA5,5)) end
        if site==0xEE57 or site==0xEF0A then record("buffer",pc,hex(0x43DE,2730)) end
    end)
end
-- Adapted from the translation workspace's slot_session controller.
local keys={[7860]="select",[7990]="up",[8040]="a",[8160]="a"}
for _,p in ipairs({9840,9900,9980,10220,10320,10410,10550,10650,10820,10930,11020,11190,11300,11400}) do
    keys[p-1610]="a"
end
keys[10100-1610]="right"
keys[10750-1610]="down"
keys[11120-1610]="down"
local marks={[9850]=true,[10285]=true,[10500]=true,[10890]=true,[11260]=true}
local function control(f)
    if writer then
        if f%10<4 then return keys[f-f%10] end
    else
        if f>=120 and f<300 and f%30<4 then return "start" end
        if f>=330 and f<334 then return "a" end
    end
end
run(writer and 9880 or 750,control,function(n)
    if writer and marks[n+1610] then snapshot(n) end
    if n%30==0 then state(n) end
end,function() snapshot(1) end)
