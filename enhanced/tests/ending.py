"""Real ending, staff roll and reset from a disposable Enhanced save."""
from concurrent.futures import ThreadPoolExecutor
from english import finale
from english.build import encoded, sha
from tools import routes, survey
from .media import TEST, fixture, require, route, start
from .probe import ROOT, image, lua

END = 65500


def credits(plus):
    seed = start(7,fixture(),0,0)[1] if plus else fixture()
    folder = TEST/("endingPlus" if plus else "ending")
    folder.mkdir(parents=True,exist_ok=True)
    probe = folder/"probe.lua"
    # Reuse the English FE setup, including its one controlled boss HP
    # adjustment. Substitute the Enhanced loader and record all SRAM stores.
    stock = (ROOT/"english/finale.lua").read_text()
    prefix = stock[:stock.index("hook(0x00ff00")]
    fight = stock[stock.index("hook(0xc0b013"):stock.index("run(LAST")]
    t,keys = route(7,0,1)
    keys = {f:k for f,k in keys.items() if f<t}
    probe.write_text((ROOT/"tests/mesen/routes.lua").read_text()+"\n"+prefix+"""
local mem=emu.memType.snesSaveRam
local f=assert(io.open(os.getenv("HOME").."/seed.mss","rb"))
local seed=f:read("*all") f:close()
assert(#seed==32768 and emu.getMemorySize(mem)==32768)
for i=1,#seed do emu.write(i-1,seed:byte(i),mem) end
local writes,boots=0,0
emu.addMemoryCallback(function() writes=writes+1 end,
    emu.callbackType.write,0,32767,emu.cpuType.snes,mem)
hook(0x00ff00,function() boots=boots+1 end)
local vbl=0
hook(0xeab2e3,function() vbl=vbl+1 end)
for _,a in ipairs({0xea9601,0xeaadcc,0xfcb029,0xfcb02b}) do
    hook(a,function(pc) record("movie",pc,vbl) end)
end
hook(0xc01bc6,function()
    if ptr(0x78)==0xfcb029 or ptr(0x78)==0xfcb02b then record("clock",ptr(0x78),vbl) end
end)
"""+fight+"""
local buttons="""+lua(keys)+"""
local reset=0
run("""+str(END)+""",function(n)
    if reset~=0 then return buttons[n-reset] end
    if n>=120 and n<300 and n%30<4 then return "start" end
    if n>=330 and n<334 or n>=470 and n<474 then return "a" end
    if started and not returned and n%30<4 then return "a" end
    if logo>0 and n>logo and n%30<4 then return n%60<4 and "start" or "a" end
end,function(n)
    if n==900 then record("mode",b(0x1f93)) end
    if n==logo then screen("end") end
    if logo~=0 and n==logo+240 then
        screen("hold")
        record("before",writes,boots)
        reset=n
        emu.reset()
    end
    if reset~=0 and n-reset==""" +str(t)+""" then
        record("arrival",b(0x1f9e),b(0x1f93),b(0x1f95),b(0xf000),w(0xd0a7),b(0x76))
    end
end,function()
    local changed=0
    for i=1,#seed do if emu.read(i-1,mem)~=seed:byte(i) then changed=changed+1 end end
    record("after",writes,boots,changed)
end)
""")
    trace = survey._capture(image(),probe,folder,fixture=True,scenario="win",seed=seed,timeout=580)
    rows,pics = routes.read(trace,"win",END)
    def get(key):
        row, = [r for r in rows if r[1]==key]
        return row[2:]
    before, = [r[0] for r in rows if r[1]=="before"]
    report = finale.validate([r for r in rows if r[0]<=before],"win","english")
    require(get("mode")==((2 if plus else 0),) and get("before")==(0,1) and
            get("after")==(0,2,0),"Ending changed save, mode or reset count")
    # The terminal logo is animated. Turbo can deliver slightly different
    # rendered frames. Require a bright central logo over moving artwork.
    for frame in pics.values():
        pixels = frame[256*60*3:256*180*3]
        require(sum(min(rgb)>=212 for rgb in zip(*[iter(pixels)]*3))>1000,"Missing logo")
    require(pics["end"]!=pics["hold"],"Stopped terminal animation")
    require(get("arrival")== (167,2,0,7,0x25f,0),"Failed NG+ after reset")
    # English 44b222d1… extended FE control. Hash only the event IDs,
    # selected lines, and relative movie clock.
    require(sha(encoded(report["order"]))=="67e74394ee0ea69e963469980cfb2a57c674ae6be7be6eaf1122036b7c89ac2e"
            and sha(encoded(report["credits"]))=="393506d0e9141f2878b1909e9cb769e2a6a8383e91fdaa476246537d41fedfcb"
            and report["clock"]["timing"]=="c5b8059be5e25cafe0f523111c4c861a9d60f02d22a40e2937f68a3d7ce7d0d3",
            "Different from the English ending")
    print("PASS credits",plus,report["logo"],report["clock"],get("after"))
    return report


def main():
    with ThreadPoolExecutor(2) as pool:
        a,b = pool.map(credits,[False,True])
    require(a["order"]==b["order"] and a["credits"]==b["credits"] and
            a["clock"]["timing"]==b["clock"]["timing"],"Different endings")


if __name__=="__main__":
    main()
