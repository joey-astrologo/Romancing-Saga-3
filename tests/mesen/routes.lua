-- Shared cold-route helpers. Combined with a probe in the private build
-- directory so the capture key covers both the controller and the observer.
local route=assert(os.getenv("RS3_SURVEY_ROUTE"))
local log=assert(io.open(os.getenv("HOME").."/survey.tsv","w"))
local frame=0
local function b(a) return emu.read(a,emu.memType.snesWorkRam) end
local function w(a) return b(a)+256*b(a+1) end
local function ptr(a) return w(a)+65536*b(a+2) end
local function hex(a,n)
    local t={}
    for i=0,n-1 do t[#t+1]=string.format("%02X",b(a+i)) end
    return table.concat(t)
end
local function record(kind,...)
    log:write(kind," ",frame)
    for i=1,select("#",...) do
        local v=select(i,...)
        log:write(" ",type(v)=="number" and string.format("%X",v) or v)
    end
    log:write("\n")
end
local function hook(a,fn,last,kind)
    emu.addMemoryCallback(fn,kind or emu.callbackType.exec,a,last or a,
                          emu.cpuType.snes,emu.memType.snesMemory)
end
local function screen(label)
    local raw=emu.getScreenBuffer()
    assert(#raw==256*239)
    local rows={}
    for y=0,238 do
        local t={}
        for x=1,256 do t[x]=string.format("%06X",raw[y*256+x]&0xFFFFFF) end
        rows[y+1]=table.concat(t)
    end
    record("screen",label,table.concat(rows))
end
local function press(key) if key then emu.setInput({[key]=true},0) end end
-- Character grid and name entry from the sibling project's Japanese routes.
local function opening(slot,rename)
    local pulse=frame%30<4
    if frame>=120 and frame<300 and pulse then return "start" end
    if frame>=300 and frame<304 and slot>=4 then return "down" end
    if frame>=330 and frame<334 then return "a" end
    if frame>=375 and frame<375+(slot%4)*30 and (frame-375)%30<4 then return "down" end
    if not pulse or frame<540 then return end
    if rename and frame>=570 then
        if frame<600 then return "right" end
        if frame<630 then return "down" end
        if frame<960 then
            if frame%60<4 then return "right" end
            return "a"
        end
        if frame<1020 then return "start" end
        return "a"
    end
    return frame>=600 and frame<690 and "start" or "a"
end
local function run(last,controller,observe,finish)
    emu.addEventCallback(function() press(controller(frame)) end,emu.eventType.inputPolled)
    emu.addEventCallback(function()
        frame=frame+1
        if observe then observe(frame) end
        if frame>=last then
            if finish then finish() end
            record("DONE",route)
            log:close()
            emu.stop(0)
        end
    end,emu.eventType.endFrame)
end
