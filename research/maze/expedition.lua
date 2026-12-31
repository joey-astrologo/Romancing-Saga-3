-- Only the initial disposable battery is injected. Movement follows the
-- source navigation grid. Dialogues and battles advance on A pulses.
local mem=emu.memType.snesSaveRam
assert(emu.getMemorySize(mem)==32768)
local f=assert(io.open(os.getenv("HOME").."/seed.mss","rb"))
local initial=f:read("*a")
f:close()
assert(#initial==32768)
for i=1,#initial do emu.write(i-1,initial:byte(i),mem) end
local function finish(tag)
    local a={}
    for i=0,32767 do a[#a+1]=string.format("%02X",emu.read(i,mem)) end
    record("save",table.concat(a))
    record("result",tag)
    record("DONE",route)
    log:close()
    emu.stop(0)
end
local prev,nextstep,move,last,stuck,writing,retired="",0,0,"",0,nil,false
local wait17=nil
local function decide(n)
    if n<(fourth and 1460 or 2230) then return approach[n] end
    if writing then return menu[n-writing] end
    local area=w(0xd0a7)
    local x,y=w(0xd9aa),w(0xd9ac)
    local flags=b(0xf505)
    local fragment=b(0xf507)>>4
    local field=ptr(0x1300)==0xff00b1
    local active=field and b(0x76)==0
    local state=table.concat({area,x,y,flags,fragment,field and 1 or 0,b(0x76),w(0xd51b)},".")
    if second then
        state=state.."."..b(0xf506).."."..b(0xf501)
    end
    if third then state=state.."."..b(0xf4fd).."."..b(0xf503) end
    if fourth then state=state.."."..b(0xf4f5).."."..b(0xf501).."."..b(0xf4eb) end
    if state~=prev then
        if fourth then record("wood",b(0xf4f5),b(0xf501),b(0xf4eb)) end
        if third then record("memory",b(0xf4fd),b(0xf503),b(0xf4b0),b(0xf491)) end
        prev=state
        if second then record("progress",b(0xf506),b(0xf501),b(0xf4b0),b(0xf4da)) end
        record("step",area,x,y,flags,fragment,ptr(0x1300),b(0x76),w(0xd51b),w(0x2000),w(0x2014),b(0x1306))
    end
    if not active then
        if n%7<3 then return "a" end
        return
    end
    if fourth and area==913 then
        -- Allow the two dragons to pass before entering the corridor.
        wait17=wait17 or n+pause
        if n<wait17 then return end
    end
    if area==896 and flags&32~=0 then
        writing=n+120
        return
    end
    if n<nextstep then
        if n<move then return last end
        return
    end
    if x%8~=0 or y%8~=0 then return end
    local lookup=(flags&16~=0 and area==901) and 1901 or area
    if second and area==906 and b(0xf506)&128~=0 then lookup=1906 end
    if third and area==911 and b(0xf4fd)&64~=0 then lookup=1911 end
    if fourth and area==916 and b(0xf501)&4~=0 then lookup=1916 end
    local row=paths[lookup]
    local k=row and row[x//8+128*(y//8)]
    if area==896 then k=flags&2==0 and "a" or "up" end
    if not k then
        record("outside",area,x,y,flags)
        return
    end
    if n-stuck>480 then log:flush() stuck=n end
    move=n+3
    nextstep=n+12
    last=k
    return k
end
local key=nil
local function output(n)
    if n>=2230 and n%500==0 then
        record("pulse",w(0xd0a7),ptr(0x1300),b(0x76),w(0xd51b),w(0x2000),w(0x2014),
            w(0x2294),b(0xf505),b(0xf507),w(0xd9aa),w(0xd9ac))
        log:flush()
    end
    if writing and n==writing+720 then return "hub" end
    if n>2600 and w(0xd0a7)==0 then return "loss" end
    if n>=(fourth and 90000 or 240000) then return "timeout" end
end
emu.addEventCallback(function() if not retired then press(key) end end,emu.eventType.inputPolled)
key=approach[0]
emu.addEventCallback(function()
    if retired then return end
    frame=frame+1
    local tag=output(frame)
    if tag then retired=true finish(tag) return end
    local nextkey=decide(frame)
    if key~=nextkey then record("pad",nextkey or "-") end
    key=nextkey
end,emu.eventType.endFrame)
