-- Pair each asynchronous screenshot request with synchronous video memory.
return function(root,hook,entry,read,word,fail,tick)
    local capture=emu.takeScreenshot
    local count=0
    emu.takeScreenshot=function(...)
        local png=capture(...)
        count=count+1
        local file=assert(io.open(root..'ppu'..count..'.bin','wb'))
        local function dump(kind,n)
            local t={}
            for i=0,n-1 do t[i+1]=string.char(emu.read(i,kind)) end
            file:write(table.concat(t))
        end
        dump(emu.memType.snesVideoRam,65536)
        dump(emu.memType.snesCgRam,512)
        dump(emu.memType.snesSpriteRam,544)
        file:close()
        return png
    end
    return dofile(assert(os.getenv('RS_OBSERVE')))(root,hook,entry,read,word,fail,tick)
end
