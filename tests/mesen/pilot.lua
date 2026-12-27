-- Cold Julian opening. Only controller input, no state, SRAM or memory edits.
local log = assert(io.open(os.getenv("HOME").."/pilot.tsv", "w"))
local frame, selected, at, pending = 0, 0, -1, false
local function emit(fmt, ...)
    log:write(string.format(fmt, ...), "\n")
end
local function byte(p) return emu.read(p, emu.memType.snesWorkRam) end
local function word(p) return byte(p) + 256 * byte(p+1) end
local function watch(kind, first, last, fn)
    emu.addMemoryCallback(fn, emu.callbackType[kind], first, last,
                          emu.cpuType.snes, emu.memType.snesMemory)
end
local function record(pc, op)
    local s = emu.getState()
    emit("X %d %06X %02X %02X %d %02X %04X %04X %04X %04X",
         frame, pc, op, s["cpu.ps"], s["cpu.emulationMode"] and 1 or 0,
         s["cpu.dbr"], s["cpu.d"], s["cpu.a"], s["cpu.x"], s["cpu.y"])
end

watch("exec", 0x00FF00, 0x00FF06, record)
local passes = 0
watch("exec", 0xC00000, 0xC00024, function(pc, op)
    if pc == 0xC00019 then passes = passes+1 end
    if passes <= 2 or passes == 32768 or pc >= 0xC00020 then record(pc, op) end
    if pc == 0xC00022 then emit("LOOP %d",passes) end
end)

-- The BRA to the selector and the JSL immediately preceding it.
for _,pc in ipairs({0xC01B46,0xC01B48}) do
    watch("exec",pc,pc,function(addr,value)
        emit("FROM %d %06X %02X %04X",frame,addr,value,word(0x8D))
    end)
end
watch("exec",0xC01B8F,0xC01BC5,function(addr,value)
    if selected == 0x846 and at == -1 then
        emit("GATE %d %06X %02X %02X %04X %04X",frame,addr,value,
             byte(0x76),word(0x78),word(0x7B))
    end
end)
watch("exec", 0xC01B4C, 0xC01B8E, function(pc,op)
    if pc == 0xC01B4C then
        emit("SELECT %d %04X",frame,word(0x8D))
        selected = word(0x8D)
        at = -1
    end
    if selected == 0x800 or selected == 0x846 then
        record(pc, op)
        if pc == 0xC01B8E then
            emit("RANGE %04X %02X %04X %04X %02X",word(0xD51B),byte(0x7A),
                 word(0x78),word(0x7B),byte(0x76))
        end
    end
end)
watch("exec", 0xC01BC6, 0xC01BDC, function(pc, op)
    if selected ~= 0x846 then return end
    if pc == 0xC01BDA then pending = true end
    if pc == 0xC01BC6 then
        at = word(0x78)
        emit("VM %d %04X %02X %04X",frame,word(0xD51B),byte(0x7A),at)
    end
    record(pc, op)
end)
for _,pc in ipairs({0xC01BDD,0xC01C29}) do
    watch("exec",pc,pc,function(a,v)
        if selected == 0x846 then record(a,v) end
    end)
end
-- Watch all distinct handlers, without counting registration as game reads.
local targets = {}
for p=0xC03AD6,0xC03B34,2 do
    local function rom(addr) return emu.read(addr,emu.memType.snesMemory,false) end
    targets[0xC00000 + rom(p) + 256 * rom(p+1)] = true
end
for pc in pairs(targets) do
    watch("exec",pc,pc,function(a,v)
        if pending then
            emit("HANDLER %d %06X %02X",frame,a,v)
            pending = false
        end
    end)
end
local function read(p,v)
    if selected == 0x800 or selected == 0x846 then emit("R %d %06X %02X", frame,p,v) end
end
watch("read",0xFC0000,0xFC0001,read)
watch("read",0xFC008A,0xFC008D,read)
watch("read",0xFC1399,0xFC1563,read)
watch("read",0xC03AD6,0xC03B35,function(p,v)
    if pending then read(p,v) end
end)
local control = dofile(os.getenv("HOME").."/julian.lua")
emu.addEventCallback(function() control(frame) end, emu.eventType.inputPolled)
emu.addEventCallback(function()
    frame = frame+1
    if selected == 0x846 and at == 0x1440 and not pending then
        local png = assert(io.open(os.getenv("HOME").."/dialogue.png", "wb"))
        png:write(emu.takeScreenshot())
        png:close()
        -- Mesen's 256x239 buffer includes the top overscan rows.
        -- Record just the bright ink of the completed first row, excluding the frame.
        local screen = emu.getScreenBuffer()
        assert(#screen == 256*239, "Unexpected SNES screen geometry")
        local mask = assert(io.open(os.getenv("HOME").."/dialogue.mask", "wb"))
        for y=144,159 do
            for x=96,239 do
                local pixel = screen[y*256+x+1] & 0xFFFFFF
                mask:write(pixel >= 0xF0F0F0 and "1" or "0")
            end
        end
        mask:close()
        emit("DONE %d",frame)
        log:close()
        emu.stop(0)
    elseif frame >= 1600 then
        log:close()
        emu.stop(1)
    end
end,emu.eventType.endFrame)
