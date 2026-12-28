"""Three-way event dialogue probes. Retain original Mesen timing and route evidence."""
from pathlib import Path
import sys
from tools import dialogue, routes, survey
from tools.cartridge import require, sha
from .audit.history import BB, REFERENCE
from .build import ROOT, OUT, shared

FOLDER=OUT/"pilot"


def reference():
    data=(REFERENCE/"build/latest-build/RS3-English-Blackberry-ExHiROM.sfc").read_bytes()
    require(sha(data)==BB,"Unexpected reference")
    return data


def record(image,label,case):
    src=ROOT/"tests/mesen"
    folder=FOLDER/case/label
    folder.mkdir(exist_ok=True,parents=True)
    script=folder/"probe.lua"
    probe=(src/"dialogue.lua").read_text()
    last=dialogue.CASES[case]
    if label!="jp":
        if case in ("fixed","renamed"):
            last=1950 if case=="fixed" else 2680
            probe=(ROOT/"english/controller.lua").read_text()+"\n"+probe
            probe=probe.replace("local function controller(f)","local function controller(f)\n    if route=='renamed' then return english_name(f) end")
            probe=probe.replace("1918 or 1586","2308 or 1678")
            # Water at the left edge cycles on a separate presentation
            # clock. Preserve the central image plus its neighbours.
            probe=probe.replace("if shots[f] then", """
    local t=route=="renamed" and 2308 or 1678
    if f>=t-3 and f<=t+3 then snapshot() end
    if f==t-1 then screen("early") elseif f==t+1 then screen("late") end
    if f>=t+4 and f<=t+6 then screen("hold"..(f-t)) end
    if shots[f] then""")
        else:
            # B48 starts 122 frames later on the combined English image.
            last+=120
            probe=probe.replace("local function controller(f)","local function controller(f)\n    f=f-120")
            probe=probe.replace("if shots[f] then screen(shots[f]) end","if shots[f-120] then screen(shots[f-120]) end")
        if case in ("wait","fixed","renamed"):
            # getScreenBuffer may expose the preceding presented frame.
            # Observe the entire transition and the VM cursor in tandem.
            probe="""
local function vtail()
    local t={}
    for i=0x7fe0,0x7fff do t[#t+1]=string.format("%02X",emu.read(i,emu.memType.snesVideoRam)) end
    return table.concat(t)
end
local previousTail
local function checkTail()
    local t=vtail()
    if previousTail~=t then record("vstart",t) previousTail=t end
end
checkTail()
emu.addEventCallback(checkTail,emu.eventType.endFrame)
local function snapshot()
        local function dump(kind,n)
            local t={}
            for i=0,n-1 do t[i+1]=string.format("%02X",emu.read(i,kind)) end
            return table.concat(t)
        end
        record("video",dump(emu.memType.snesVideoRam,65536),dump(emu.memType.snesCgRam,512),
               dump(emu.memType.snesSpriteRam,544))
end
""" + probe
        if case in ("fixed","renamed"):
            probe=probe.replace("    for i=0x7fe0", """
    for i=0x79c0,0x7a1f do t[#t+1]=string.format("%02X",emu.read(i,emu.memType.snesVideoRam)) end
    for i=0x7fe0""")
        if case=="wait":
            probe=probe.replace('if shots[f-120] then', """
    if f>=9887 and f<=9893 then record("reveal",ptr(0x78),w(0xd5a5),b(0xd5a7)) end
    if f>=9887 and f<=9893 then
        if f~=9890 then screen("phase"..f) end
        snapshot()
    end
    if shots[f-120] then""")
        probe=probe.replace("run(last,controller",f"run({last},controller")
        probe=probe.replace("p==0xFB08B6","p==0xFA5842")
    script.write_text((src/"routes.lua").read_text()+"\n"+probe)
    trace=survey._capture(image,script,folder,scenario=case,fixture=case.startswith("blocked"),timeout=240)
    events,pics=routes.read(trace,case,last)
    print(case,label,[hex(e[2]) for e in events if e[1]=="event"],events[-1],
          len([r for r in events if r[1]=="draw"]),flush=True)
    return events,pics


if __name__=="__main__":
    for case in sys.argv[2:] or dialogue.CASES:
        for label in sys.argv[1].split(","):
            cart={"jp":shared,"bb":reference}.get(label,lambda:(OUT/label/"rs3.sfc").read_bytes())()
            record(cart,label,case)
