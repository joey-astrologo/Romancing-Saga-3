-- Cold boot, no controller, memory edits or savestate. Distinguish the
-- original bus address from the WRAM offset used to register write hooks.
local log = assert(io.open(os.getenv("HOME") .. "/boot.tsv", "w"))
local frame = 0

local function record(kind, address, value)
    local s = emu.getState()
    log:write(string.format("%s\t%d\t%06X\t%02X\t%02X%04X\t%02X\t%d\t%02X\t%04X\n",
        kind, frame, address, value, s["cpu.k"], s["cpu.pc"], s["cpu.ps"],
        s["cpu.emulationMode"] and 1 or 0, s["cpu.dbr"], s["cpu.d"]))
end

local function pointer(base)
    local function read(i) return emu.read(i, emu.memType.snesWorkRam) end
    return read(base) + 256 * read(base+1) + 65536 * read(base+2)
end

emu.addMemoryCallback(function(address, value)
    record("write", address, value)
end, emu.callbackType.write, 0x1300, 0x1305, emu.cpuType.snes, emu.memType.snesWorkRam)

for _, pc in ipairs({0x00FF00, 0x00FF01, 0x00FF02, 0x00FF03, 0xC00000,
                     0x00FF07, 0x00FF0A, 0xC0FF00, 0xFF00B1}) do
    emu.addMemoryCallback(function(address, opcode)
        record("exec", address, opcode)
        if address == 0x00FF07 or address == 0x00FF0A then
            log:write(string.format("slots\t%06X\t%06X\n", pointer(0x1300), pointer(0x1303)))
        end
    end, emu.callbackType.exec, pc, pc, emu.cpuType.snes, emu.memType.snesMemory)
end

emu.addEventCallback(function()
    frame = frame + 1
    if frame == 180 then
        log:write("done\t180\n")
        log:close()
        emu.stop(0)
    end
end, emu.eventType.endFrame)
