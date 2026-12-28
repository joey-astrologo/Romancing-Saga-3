-- Extensions of the existing assisted scenarios. The shared log still uses
-- the new scenario name. Pass the original fixture selector to the base body.
local task=route
local modes={
    below={"tax",10500},threshold={"tax",10500},drill={"start",13800},
    market={"cancel",13600},duel={"draw",12400},machine={"zweig",5800},
    trio={"pair",47000}
}
local mode=assert(modes[task])
local route=mode[1]
local function put(p,n) emu.write(p,n&255,emu.memType.snesWorkRam) end
local function note(pc)
    record("check",pc,w(0xd51b),ptr(0x78),b(0x76),w(0xd0a7),b(0xf319),w(0xf31c),w(0xf31e),
        b(0xf4a3),w(0x130d),b(0x141a),b(0x70e),w(0x70c),ptr(0x1300),b(0x16cd1),b(0x16cd3),
        b(0xa4a),w(0xa43),w(0xf54e),b(0xf483),w(0x17f61))
end
for _,pc in ipairs({0xc20000,0xc2004f,0xc2e280,0xc3431b,0xc3441f,0xc34448,0xc3006f,
        0xc35f9c,0xc471ef,0xc471e0,0xc4c5be,0xc4c466,0xc0ba19,0xc0b9ea,0xc5c0d2}) do
    hook(pc,note)
end
if task=="threshold" or task=="below" then
    hook(0xc01b4c,function()
        if w(0x8d)==0x910 and frame<7900 then
            note(1)
            local base=task=="threshold" and 20640 or 20639
            put(0xf31c,base) put(0xf31d,base>>8)
            note(2)
        end
    end)
elseif task=="trio" then
    local done=false
    hook(0xc01bc6,function()
        if not done and w(0xd51b)==0xae4 and b(0xf319)==2 then
            done=true
            note(1)
            put(0xf319,3)
            note(2)
        end
    end)
elseif task=="drill" then
    local seen={}
    hook(0xc34398,function(pc,op)
        if seen[pc] then return end
        seen[pc]=true
        local s=emu.getState()
        record("cpu",pc,op,s["cpu.ps"],s["cpu.dbr"],s["cpu.d"],s["cpu.a"],s["cpu.x"],s["cpu.y"],s["cpu.sp"])
    end,0xc37fff)
end
local play=run
local function run(last,controller,observe,finish)
    local function input(f)
        if task=="market" then
            local n=f-6973
            if n%60>=4 then return end
            n=n-n%60
            if n==1200 or n==1380 or n==1500 then return "right" end
            if n==1260 or n==1620 or n==1740 then return "a" end
            if n>=1860 and n<=2220 then return ({"a","down","down","a","a","right","up"})[1+(n-1860)//60] end
            if n>=2280 then return n>=5400 and "b" or "a" end
        else
            return controller(f)
        end
    end
    local function monitor(n)
        if observe then observe(n) end
        if n%300==0 then note(0) end
    end
    play(mode[2],input,monitor,function()
        if finish then finish() end
        note(3)
    end)
end
