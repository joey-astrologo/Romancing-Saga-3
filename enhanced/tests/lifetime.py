"""Capture caller ABI, NMI interleaving and candidate WRAM lifetimes."""
from tools.review.platforms import buttons
from .probe import run
from .boundary import identity

WATCH = """
local wram=emu.memType.snesWorkRam
for _,range in ipairs({{0x1d00,0x1eff},{0xfe10,0xffff},{0x1f80,0x1fff}}) do
    for _,kind in ipairs({"read","write"}) do
        local who={}
        emu.addMemoryCallback(function(a,v)
            if frame<6 then return end
            local t=emu.getState()
            local pc=t["cpu.k"]*65536+t["cpu.pc"]
            if not who[pc] then record("access",kind,a,pc,t["cpu.sp"]) who[pc]=true end
        end,emu.callbackType[kind],range[1],range[2],emu.cpuType.snes,wram)
    end
end
for _,p in ipairs({0xc0ede4,0xc0ee4e,0xc0ee52,0xc0eec0,0xc5ed2a,0xc5ed7e,0xc5ee1a,
    0xc5ee57,0xc5ecf6,0xc58153,0xc57f10,0xc58383,0xff5dac,0xff6a33,0xc0d51f,0xc0d543}) do
    hook(p,function(p)
        cpu(p)
        record("actor",hex(0xf000,80),hex(0xf300,45),hex(0xf50a,42))
    end)
end
"""

if __name__=="__main__":
    records,data=run("lifetime",10180,buttons(7,8100,10180),WATCH,raw=identity())
    for row in records:
        if row[0]!="actor":
            print(*row)
    print(data[:8].hex())
