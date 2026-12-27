-- Paired Japanese dialogue probes. Paths and input windows adapted from
-- the translation project's opening test. Only blocked-* alter RAM.
local name=(route=="fixed" or route=="renamed")
local blocked=(route=="blocked-actor" or route=="blocked-story")
local last=assert(({fixed=1750,renamed=2240,wait=9800,prepare=9460,
    ["blocked-actor"]=9240,["blocked-story"]=9240})[route])
local function controller(f)
    if name then
        local pulse=route=="fixed" and 1290 or 1620
        if f>=pulse and f<pulse+8 then
            if f>=pulse+4 then return "a" end
            return
        end
    end
    if name or f<7800 then
        return opening(name and (route=="fixed" and 0 or 4) or 7,route=="renamed")
    end
    if f<7824 then return "down" end
    if f<7930 then return "left" end
    if f<8100 then return "down" end
    if f<8224 then return "left" end
    if f<8300 then return "down" end
    if f>=9000 and f<9040 then return "up" end
    if blocked and f>=9040 then return end
    if f>=9200 and f<9260 then
        if route=="prepare" and f>=9220 and f<9224 then return "down" end
        return
    end
    if f%30<4 then return "a" end
end
local target=name and 0x846 or 0x401
local function active() return w(0xD51B)==target end
hook(0xC01B4C,function() record("event",w(0x8D),ptr(0x78),b(0x77)) end)
hook(0xC01BC6,function()
    if not active() then return end
    local p=ptr(0x78)
    if blocked and p==0xFB08B6 and frame>9000 then
        local actor=route=="blocked-actor"
        local addr=actor and 0xF485 or 0xF4AA
        local was=b(addr)
        emu.write(addr,(was&0xF0)+(actor and 10 or 3),emu.memType.snesWorkRam)
        record("fixture",addr,was,b(addr))
    end
    record("fetch",p,w(0x7B),b(0x77),b(0xD3BF),b(0xD3C1),b(0xF4AA)&15,b(0xF485)&15)
end)
for _,pc in ipairs({0xC01F9E,0xC02E73,0xC02F5F,0xC02779,0xC026CF,0xC0274F,0xC01EA7,
                    0xC00DA9,0xC00EFA,0xC02189,0xC03196,0xC031CB,0xC0327E,0xC03756}) do
    hook(pc,function(a)
        if not active() then return end
        local slot=w(0xD5A5)
        record("site",a,ptr(0x78),b(0x77),slot,b(0xD3BF),b(0xD3C1),w(0xD5C2+slot))
    end)
end
if name then
    hook(0xC03188,function() record("name",ptr(0x78),b(0xF000),hex(0xF300,8)) end)
    hook(0xC0327E,function()
        if active() then
            local n=w(0x7B)-w(0x78)
            assert(n>0 and n<=8)
            record("buffer",n,hex(w(0x78),n),ptr(0xD522))
        end
    end)
end
-- Font address, slot dimensions, column and row are sampled before
-- drawing. The glyph handler has already advanced the script cursor.
local drawing=false
hook(0xFF1F7C,function()
    drawing=active()
    if not drawing then return end
    local s=w(0xD5A5)
    record("draw",ptr(0x78),w(0x8D),s,b(0xD5C0+s),b(0xD5C1+s),b(0xD5C2+s),
           b(0xD5C3+s),w(0xD5BA+s),b(0xD5B1+s))
end)
hook(0xFF1FF7,function()
    if drawing then record("font",w(0x8D),w(0x90)) end
end)
hook(0xFF1FE4,function()
    if drawing then record("phase",emu.getState()["cpu.x"]) end
end)
hook(0xFF1F7F,function()
    if drawing then
        local s=w(0xD5A5)
        record("advance",s,b(0xD5C2+s),b(0xD5C3+s),w(0xD5BA+s),b(0xD5B1+s))
        drawing=false
    end
end)
local shots
if name then shots={[route=="renamed" and 1918 or 1586]="spoken"}
elseif blocked then shots={[9220]="returned"}
else shots={[9170]="prompt",[9260]="options",[route=="wait" and 9770 or 9420]="outcome"} end
run(last,controller,function(f)
    if shots[f] then screen(shots[f]) end
end,function()
    record("end",b(0xF4AA)&15,b(0x76),w(0xD51B),w(0xD5A5),b(0xD5A7),b(0xD5E7),
           b(0xD627),b(0xD667),b(0x77))
end)
