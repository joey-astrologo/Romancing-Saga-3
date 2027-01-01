-- Read-only. The equipment and help windows use the high-resolution mode.
local function snapshot(n)
    local raw=emu.getScreenBuffer()
    assert(#raw==512*478 or #raw==256*239)
    local data={}
    for i=1,#raw do data[i]=string.format("%06X",raw[i]&0xFFFFFF) end
    record("screen",tostring(n),table.concat(data))
end
local function video(start,count,step)
    local s={}
    for i=0,count-1 do
        s[#s+1]=string.format("%02X",emu.read(start+i*step,emu.memType.snesVideoRam))
    end
    return table.concat(s)
end
run(case.frames,function(n) return keys[n] end,function(n)
    if case.photos[n] then
        snapshot(n)
        if case.help then
            record("help",video(0x7760,832,2))
        else
            record("gear",video(0xad90,10,1),video(0xae10,10,1),
                   hex(0x3d42,3),hex(0xf04b,4),video(0x78c0,64,1))
        end
    end
    if n==case.frames then record("field",w(0xd0a7),b(0xf323),b(0x1f80)) end
end)
