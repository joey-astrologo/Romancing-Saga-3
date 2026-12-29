-- As in tests/mesen/matched_phase.lua, retain three consecutive publications.
local play,pending=run,{}
local function draw(label)
    local raw=emu.getScreenBuffer()
    local t={}
    for i=1,#raw do t[i]=string.format("%06X",raw[i]&0xffffff) end
    record("screen",label,table.concat(t))
end
local function run(lastFrame,controller,observe,finish)
    play(lastFrame,controller,function(n)
        observe(n)
        if pending[n] then draw(pending[n]) end
    end,finish)
end
local function screen(label)
    record("work",hex(0,131072))
    record("video",sample(emu.memType.snesVideoRam,65536))
    record("palette",sample(emu.memType.snesCgRam,512))
    record("objects",sample(emu.memType.snesSpriteRam,544))
    draw(label)
    pending[frame+1]=label..".1"
    pending[frame+2]=label..".2"
end
