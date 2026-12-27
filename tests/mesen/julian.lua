-- Controller-only opening inputs shared by focused and aggregate observers.
return function(frame)
    if frame%30 >= 4 then return end
    if frame >= 120 and frame < 300 or frame >= 600 and frame < 690 then
        emu.setInput({start=true},0)
    elseif frame >= 330 and frame < 334 or frame >= 540 then
        emu.setInput({a=true},0)
    end
end
