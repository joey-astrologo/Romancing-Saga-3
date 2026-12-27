-- Capture the tile lookup and bit-plane intersection before either
-- operation overwrites its inputs. The two routes also exercise NPCs.
local function read(a) return emu.read(a,emu.memType.snesMemory,false) end
local function cpu() return emu.getState() end
hook(0xC0593E,function()
    record("try",w(0xD9AA),w(0xD9AC),b(0xD9BA),b(0xD8E7),b(0xD8E8))
end)
hook(0xC05BE1,function()
    local idx=cpu()["cpu.y"]
    local a=ptr(0x1C)+idx
    record("cell",b(0x99),b(0x9C),b(0xD0D1),idx,a,read(a))
end)
hook(0xC05BFA,function()
    record("tile",cpu()["cpu.a"],w(0xD8FC),w(0xD8FE))
end)
hook(0xC0792E,function()
    local s=cpu()
    local a=ptr(0x25)+s["cpu.y"]
    record("mask",s["cpu.a"],a,read(a)+256*read(a+1),s["cpu.x"],b(0x9C))
end)
hook(0xC07932,function() record("hit",cpu()["cpu.a"]) end)
for _,pc in ipairs({0xC07FD6,0xC08114,0xC08237,0xC08046,0xC07AFD,0xC07E0B,0xC05AAB,
    0xC05AE2,0xC05AE8,0xC05AEE,0xC05AF4,0xC0A829}) do
    hook(pc,function(a)
        local s=cpu()
        record("result",a,w(0xD9AA),w(0xD9AC),b(0xD9BA),b(0xD8E7),s["cpu.y"],b(0xD9B9))
    end)
end
run(assert(({wall=8140,north=8180,stairs=9800})[route]),controller)
