-- Hundreds of separate Mesen callbacks are expensive on every CPU access.
-- Index the same monitored intervals in 256-byte buckets inside two callbacks.
local originalHook=hook
local watched={}
for _,kind in ipairs({emu.callbackType.read,emu.callbackType.exec}) do
    local pages={}
    watched[kind]=pages
    originalHook(0x400000,function(a)
        local items=pages[a>>8]
        if items then
            for _,row in ipairs(items) do
                if a>=row[1] and a<=row[2] then row[3](a) end
            end
        end
    end,0x6fffff,kind)
end
local function hook(a,fn,z,kind)
    kind=kind or emu.callbackType.exec
    z=z or a
    if not watched[kind] or a<0x400000 or z>=0x700000 then
        return originalHook(a,fn,z,kind)
    end
    local pages=watched[kind]
    for p=a>>8,z>>8 do
        pages[p]=pages[p] or {}
        table.insert(pages[p],{a,z,fn})
    end
end
