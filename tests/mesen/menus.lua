-- Restore only the matching image's own controller checkpoint.
frame=7800
local restored=false
hook(0x00FF00,function()
    assert(not restored)
    local f=assert(io.open(os.getenv("HOME").."/seed.mss","rb"))
    emu.loadSavestate(f:read("*all"))
    f:close()
    restored=true
    record("room",b(0xF000),b(0x76),w(0xD0A7),w(0xD9AA),w(0xD9AC),w(0xF31A))
end)
local shop=route=="sale" or route=="poor" or route=="limit" or route=="full"
local keys={[7860]="select"}
local shots={}
local function tap(start,interval,list)
    for key in list:gmatch("%S+") do
        keys[start]=key
        start=start+interval
    end
    return start
end
local last
if route=="navigation" then
    last=tap(7980,45,"down down down down down down down down up b")+105
    shots={[7960]="menu",[8130]="row4",[last-1]="field"}
elseif route=="inventory" then
    last=tap(7980,90,"a a a b b b down down down a down up right left b b")+120
    shots={[8050]="status",[8140]="gear",[8230]="picker",[8860]="inventory",[last-1]="field"}
elseif shop then
    last=tap(7980,120,"a a up b a a b down a down down a a b b")+180
    shots={[7950]="shop",[8070]="buy",[8190]="offer",[8670]="paid",[9150]="bag",[last-1]="field"}
else error("unknown case") end
local function snapshot(kind)
    record(kind,w(0x600),b(0x6D6),b(0x6DB),b(0x4F80),b(0x57B7),w(0xF31A),
           hex(0xF32A,64),hex(0xF047,8),w(0x606),w(0x608),w(0x60A),w(0x60C),w(0x60E),w(0x610))
end
local entered=false
hook(0xC53000,function()
    snapshot("service")
    if entered then return end
    entered=true
    if not shop then return end
    local function put(a,v) emu.write(a,v&255,emu.memType.snesWorkRam) end
    put(0x600,8) put(0x601,2)
    local cash=route=="poor" and 0 or 5000
    put(0xF31A,cash) put(0xF31B,cash>>8)
    local ids={0,17,106,147,167,172,194,64}
    if route=="limit" then ids[1]=9 end
    for i=0,31 do
        local item=ids[i+1] or (route=="full" and 200+i or 255)
        put(0xF32A+i*2,item) put(0xF32B+i*2,item==255 and 0 or (route=="limit" and 99 or i+3))
    end
    snapshot("fixture")
end)
for _,pc in ipairs({0xC5378F,0xC53AE1,0xC537DA,0xC53BE9,0xC549B7,0xC53D5C,0xC5579F,
    0xC57206,0xC57A42,0xC57CBC,0xC57F10,0xC5A643,0xC5A6A4,0xC5A6C3,0xC5D24B,
    0xC5D669,0xC5D768,0xC53854,0xC53891}) do
    hook(pc,function(a)
        local s=emu.getState()
        record("site",a,s["cpu.a"],s["cpu.x"],s["cpu.y"],s["cpu.sp"],s["cpu.d"],
               s["cpu.ps"],b(0x6D6),b(0x6DB),w(0xF31A))
    end)
end
-- Index each distinct executed start once. This is a first-context
-- observation, not a claim about all possible register widths.
local seen={}
hook(0xC50000,function(pc,op)
    if seen[pc] then return end
    seen[pc]=true
    local s=emu.getState()
    record("cpu",pc,op,s["cpu.ps"],s["cpu.dbr"],s["cpu.d"],s["cpu.a"],
           s["cpu.x"],s["cpu.y"],s["cpu.sp"])
end,0xC5FFFF)
local function menuScreen(label)
    local raw=emu.getScreenBuffer()
    record("pixels",#raw)
    if #raw==256*239 then return screen(label) end
    local t={}
    for i=1,#raw do t[i]=string.format("%06X",raw[i]&0xFFFFFF) end
    record("screen",label,table.concat(t))
end
local points={}
for f,_ in pairs(keys) do points[f]=true end
run(last,function(f)
    if f%15<4 then return keys[f-f%15] end
end,function(f)
    if points[f] then snapshot("button") end
    -- The small animated light in the room changes both pattern and palette.
    -- Sample both sides of VBlank without changing the input or end frame.
    if f>=last-37 and f<last then
        local function color(i)
            local mem=emu.memType.snesCgRam
            return emu.read(i*2,mem)+256*emu.read(i*2+1,mem)
        end
        local raw=emu.getScreenBuffer()
        assert(#raw==256*239)
        local tile={}
        for y=91,97 do
            for x=85,90 do
                tile[#tile+1]=string.format("%06X",raw[y*256+x+1]&0xFFFFFF)
            end
        end
        record("light",color(40),color(41),color(45),table.concat(tile))
    end
    if shots[f] then menuScreen(shots[f]) end
end,function()
    assert(restored and entered)
    snapshot("end")
end)
