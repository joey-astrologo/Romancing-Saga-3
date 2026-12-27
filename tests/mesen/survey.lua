-- Bounded cold-boot survey. Aggregate in memory, never stream a full trace.
local log = assert(io.open(os.getenv("HOME").."/survey.tsv", "w"))
local opening = os.getenv("RS3_SURVEY_ROUTE") == "julian"
local paused = false
local frame, prev, mode, dirty = 0, nil, nil, true
local pcs, links, records = {}, {}, {}
local changes = {}
-- PLP, RTI, PLD, TCD, PLB, REP, SEP, XCE, MVP and MVN.
for _,v in ipairs({0x28,0x40,0x2B,0x5B,0xAB,0xC2,0xE2,0xFB,0x44,0x54}) do
    changes[v] = true
end
local function exec(pc, opcode)
    local s
    if opening and pc == 0xC026C9 and emu.read(0xD51B, emu.memType.snesWorkRam) == 0x46
            and emu.read(0xD51C, emu.memType.snesWorkRam) == 8 then
        paused = true
    end
    if dirty then
        s = emu.getState()
        mode = ((s["cpu.emulationMode"] and 1 or 0) << 32) |
               ((s["cpu.ps"] & 0x30) << 24) | (s["cpu.dbr"] << 16) | s["cpu.d"]
    end
    dirty = changes[opcode] and (opcode ~= 0x44 and opcode ~= 0x54 or pc ~= prev)
    local contexts = pcs[pc]
    if not contexts then
        contexts = {}
        pcs[pc] = contexts
    end
    local row = contexts[mode]
    if not row then
        s = s or emu.getState()
        row = {string.format("X %06X %02X %d %02X %02X %04X %04X %04X %04X %04X %d",
               pc,opcode,s["cpu.emulationMode"] and 1 or 0,s["cpu.ps"],s["cpu.dbr"],
               s["cpu.d"],s["cpu.a"],s["cpu.x"],s["cpu.y"],s["cpu.sp"],frame),0}
        records[#records+1] = row
        contexts[mode] = row
    end
    row[2] = row[2]+1
    row[3] = frame
    if prev then
        local key = (prev << 24) | pc
        links[key] = (links[key] or 0)+1
    end
    prev = pc
end
emu.addMemoryCallback(exec, emu.callbackType.exec, 0, 0xFFFFFF,
                      emu.cpuType.snes, emu.memType.snesMemory)
-- Correlate bus writes to the executing instruction rather than the
-- post-operand PC exposed during the store. Omit APU payloads.
local function access(kind)
    return function(addr, value)
        if prev and ((prev >= 0xC00B98 and prev < 0xC00C0A)
           or (prev >= 0xC00025 and prev < 0xC00079)) then
            log:write(string.format("IO %s %06X %06X %02X\n",kind,prev,addr,value))
        end
    end
end
for _,bounds in ipairs({{0,0x420D},{0x7E1C00,0x7E1C01},{0x7ED51A,0x7EF546}}) do
    emu.addMemoryCallback(access("write"),emu.callbackType.write,bounds[1],bounds[2],
                          emu.cpuType.snes, emu.memType.snesMemory)
end
emu.addMemoryCallback(access("read"),emu.callbackType.read,0x213F,0x213F,
                      emu.cpuType.snes, emu.memType.snesMemory)
if opening then
    local control = dofile(os.getenv("HOME").."/julian.lua")
    emu.addEventCallback(function() control(frame) end, emu.eventType.inputPolled)
end
emu.addEventCallback(function()
    frame = frame+1
    if opening and frame >= 1600 then
        emu.stop(1)
    elseif paused or (not opening and frame == 65) then
        for _,r in ipairs(records) do log:write(r[1]," ",r[2]," ",r[3],"\n") end
        local keys = {}
        for k in pairs(links) do keys[#keys+1] = k end
        table.sort(keys)
        for _,k in ipairs(keys) do
            log:write(string.format("E %06X %06X %d\n",k >> 24,k & 0xFFFFFF,links[k]))
        end
        log:write("DONE ",frame,"\n")
        log:close()
        emu.stop(0)
    end
end,emu.eventType.endFrame)
