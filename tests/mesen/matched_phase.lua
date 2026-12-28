-- Reload before any input, then use precisely the ordinary controller and
-- scene fixture. Capture the transfer source and PPU storage with each image.
frame=60
hook(0x00ff00,function()
    local f=assert(io.open(os.getenv("HOME").."/seed.mss","rb"))
    emu.loadSavestate(f:read("*all"))
    f:close()
    record("boot",ptr(0x1300),b(0xf30d),b(0x76))
end)
local dma,mask,at,last=0,0,0,0
hook(0x00420b,function(_,value)
    if frame~=at then dma,mask,at=0,0,frame end
    dma=dma+1
    mask=mask|value
    last=value
end,nil,emu.callbackType.write)
-- Keep three consecutive publications. The frontend can return a
-- previous image even with identical CPU, DMA and PPU storage.
local draw,play,pending=screen,run,{}
local function run(lastFrame,controller,observe,finish)
    play(lastFrame,controller,function(n)
        observe(n)
        if pending[n] then draw(pending[n]) end
    end,finish)
end
local function screen(label)
    record("display",ptr(0x78),ptr(0x1300),w(0x1306),w(0x130e),w(0xd51b),w(0xd0a7),
        w(0xd77c),w(0xd941),b(0x149c),w(0x149f),frame-at,dma,mask,last)
    -- Four chunks keep even a whole VRAM image bounded in the log.
    for page=0,5 do
        local ram=page==5 and emu.memType.snesSpriteRam or page==4 and emu.memType.snesCgRam or emu.memType.snesVideoRam
        local data={}
        for i=0,(page==5 and 543 or page==4 and 511 or 16383) do
            data[#data+1]=string.format("%02X",emu.read((page%4)*16384+i,ram))
        end
        record("ppu",page,table.concat(data))
    end
    draw(label)
    if not label:match("^shore") and not label:match("^page") then
        pending[frame+1]=label..".1"
        pending[frame+2]=label..".2"
    end
end
