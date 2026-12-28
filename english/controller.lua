-- English keyboard. Erase both native glyphs, fill eight positions, then
-- attempt an additional insertion. Replay from cold boot using input only.
local function english_name(f)
    if f < 540 then return opening(4,false) end
    -- Acknowledge after the first page is ready on both Mesen
    -- startup phases. A pulse at 1920 can miss by one frame.
    if f>=1920 and f<1950 then
        if f>=1926 and f<1930 then return "a" end
        return
    end
    if f%30 >= 4 then return end
    if f>=1320 then return "a" end
    local keys = {[540]="a",[570]="down",[600]="b",[630]="b",[660]="a",
        [690]="up",[720]="right",[750]="down",[780]="right",[810]="a",
        [840]="right",[870]="a",[900]="right",[930]="a",[960]="right",[990]="a",
        [1020]="down",[1050]="right",[1080]="a",[1110]="right",[1140]="a",
        [1170]="right",[1200]="a",[1230]="a",[1260]="start",[1290]="start"}
    return keys[f-f%30]
end
