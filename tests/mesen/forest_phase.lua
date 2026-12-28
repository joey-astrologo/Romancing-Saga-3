-- Check pre-battle state before applying any commands to the saved route.
local home=os.getenv("HOME")
local function identify()
    local file=assert(io.open(home.."/seed.mss","rb"))
    emu.loadSavestate(file:read("*all"))
    file:close()
    local function b(a) return emu.read(a,emu.memType.snesWorkRam) end
    local function w(a) return b(a)+256*b(a+1) end
    local log=assert(io.open(home.."/survey.tsv","w"))
    log:write(string.format("%d %d %d %d %d\nDONE phase\n",
        b(0x14),b(0xF30D),w(0x0A),w(0xD9EA),w(0xD9EC)))
    log:close()
    emu.stop(0)
end
emu.addMemoryCallback(identify,emu.callbackType.exec,0x00FF00,0x00FF00,
                      emu.cpuType.snes,emu.memType.snesMemory)
