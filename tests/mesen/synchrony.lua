-- Cold NTSC only. Count handshakes and writes, without saving sound data.
local blank,outer,nmi,words,handshakes=nil,nil,0,0,0
local dma,hdma,last=0,0,0
hook(0x00ff00,function() blank=b(0xd941) end)
hook(0x00ff07,function() nmi=nmi+1 end)
hook(0x00420b,function(_,v) if v>0 then dma=dma+1 last=v end end,nil,emu.callbackType.write)
hook(0x00420c,function(_,v) hdma=v end,nil,emu.callbackType.write)
hook(0xc609a7,function()
    local s=emu.getState()
    assert(not outer)
    outer={s["cpu.ps"],s["cpu.a"]&255}
    words=words+1
end)
hook(0xc609b6,function()
    local s=emu.getState()
    assert(outer and outer[1]==s["cpu.ps"] and s["cpu.a"]&255==(outer[2]+1)&127)
    handshakes=handshakes+1
    outer=nil
end)
local function video()
    for page=0,3 do
        local t={}
        for i=0,16383 do t[#t+1]=string.format("%02X",emu.read(i+page*16384,emu.memType.snesVideoRam)) end
        record("vram",page,table.concat(t))
    end
end
run(1310,function() end,function(f)
    local coast=f>=477 and f<=483
    local wave=f>=1270 and f<=1306 and f%2==0
    if coast or wave or f==1 or f==10 or f==60 or f==180 then
        record("sync",blank or 256,nmi,dma,last,hdma,words,handshakes,ptr(0x1300),ptr(0x78),
               w(0xd941),w(0xd949),b(0xd77c),b(0xd77d),b(0xd780),w(0xd781),hex(0x1c00,4))
        if coast or wave then screen("at"..f) end
        if f==1 or f==480 or f==1280 or f==1300 then video() end
    end
end)
