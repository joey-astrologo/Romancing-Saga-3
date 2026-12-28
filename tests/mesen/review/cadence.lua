-- Replace only the observation schedule around the moving frame. The
-- controls and the event redirect are supplied by the normal pair fixture.
local route="pair"
local drive=run
local function run(_,controller)
    drive(9512,controller,function(n)
        if n>=9488 then
            -- The same 3-frame readout as the main scene comparison.
            if (n-9488)%3==0 and n<=9509 then screen("frame"..n) end
        end
    end)
end
