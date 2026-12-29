"""Mesen ABI, scratch, DMA and interrupt evidence on a real rescue."""
from enhanced import ROOT
from .probe import run
from .media import ERASED, fixture, inspect, only, packet, page, play, replace, require, route
from .power import symbols
from .boards import save_keys

WATCH = """
local floor,apu,inputs,foreign=0x1f80,0,0,{}
local sampled,visits=0,0
local wram=emu.memType.snesWorkRam
for _,r in ipairs({{0x1e00,0x1eff},{0x1f80,0x1fff}}) do
    for _,kind in ipairs({"read","write"}) do
        emu.addMemoryCallback(function(a,v)
            if frame<12 then return end
            if frame~=sampled then visits=0 sampled=frame end
            visits=visits+1
            -- Dense private CRC loops use D on every byte. Bound the
            -- cost of full CPU state sampling while these are running.
            if visits>10 and visits%512~=0 and a&0xffff<0x1f80 then return end
            local s=emu.getState()
            if s["cpu.k"]==0x4d then return end
            local pc=s["cpu.k"]*65536+s["cpu.pc"]
            if not foreign[pc] then
                record("foreign",pc,kind,a,s["cpu.sp"])
                foreign[pc]=true
            end
        end,emu.callbackType[kind],r[1],r[2],emu.cpuType.snes,wram)
    end
end
emu.addMemoryCallback(function(a,v)
    if frame>11 then floor=math.min(floor,a&0xffff) end
end,emu.callbackType.write,0x1f00,0x1f7f,emu.cpuType.snes,wram)
for _,a in ipairs({0x2140,0x802140}) do
    hook(a,function() apu=apu+1 end,a+3,emu.callbackType.write)
end
emu.addEventCallback(function() inputs=inputs+1 end,emu.eventType.inputPolled)
for _,pc in ipairs({PCS}) do
    hook(pc,function(p)
        cpu(p)
        record("at",p,nmi,launch,apu,inputs,w(0xd002),b(0x1f93),b(0x1f9e),
               b(0x1fa4),b(0x1fa5),w(0xd0a7),b(0xf000),b(0xf319),b(0xef00))
    end)
end
"""
FINISH = """
record("summary",floor,nmi,launch,bytes,hdma,apu,inputs,b(0x1f93),b(0x1f9e))
"""


def capture(name,end,keys,seed,frames=()):
    syms = symbols()
    pcs = [0xff5d6f,0xc0ee43,0xc0ee47,0xc5ed20,0xc5ed24,0xc5eeb4,0xc5eeb8,0xc0d51f,0xc0d49c,
           0xc58095,0xc5ed2a,0xc5ed2e,0xc0d543]
    pcs.extend(syms[k] for k in ("OpenPanel","Project","ConfirmRun","TitleReady","TitleBoot",
                                  "StoreSnapshot","LoadSnapshot","BeginCarry","PermitRow"))
    monitor = (ROOT/"research/c1/monitor.lua").read_text()
    monitor = monitor[:monitor.index("local function note")] + monitor[monitor.index("local nmi,"):]
    body = monitor+WATCH.replace("PCS",",".join(map(str,pcs)))
    rows,out = run(name,end,keys,body,frames,FINISH,seed)
    for row in rows:
        print(*row)
    return rows,out


def check(rows, *, restart=2):
    summary, = [r for r in rows if r[0]=="summary"]
    floor,nmi,launch,size,hdma,apu,pad,session,sentinel = [int(v,16) for v in summary[2:]]
    require(0x1f00<floor<=0x1f79 and min(apu,nmi,launch)>0 and pad==int(summary[1])-1
            and (session,sentinel)==(restart,167),"Execution counters")
    unexpected = [r for r in rows if r[0]=="foreign" and r[2:5]!=["C5EE53","write","7E1F80"]]
    require(not unexpected,f"Unexpected WRAM owner {unexpected[:4]}")
    for row in rows:
        if row[0]=="auditChannel":
            enabled,ch,ctl,bank,lo,length = (int(v,16) for v in row[2:])
            require(not enabled and bank==0x4d and (lo,length) in
                    ((0x4800,2048),(symbols()["PanelColors"]&65535,128)),"Unexpected Enhanced DMA")
    for row in rows:
        if row[0]!="cpu":
            continue
        pc,a,x,y,ps,bank,d,sp = (int(v,16) for v in row[2:])
        expected = 0x1e00 if pc==symbols()["Project"] else 0x600 if pc>>16==0xc5 or pc in (
            symbols()["StoreSnapshot"],symbols()["LoadSnapshot"],symbols()["PermitRow"]) else 0
        require(ps&0x30==0x20 and bank==126 and d==expected and floor<=sp<=0x1f7f,
                f"ABI {row}")
    print("PASS",summary)


def full_board():
    seed = ERASED
    original = page(fixture(7),0)
    for i in range(3):
        for side in (0,1):
            seed = replace(seed,i,packet(original,i,65534+side),side)
    t,keys = route(7,0,0,{0,1,2})
    rows,out = capture("fullTimingFinal",t+950,keys,seed,(390,530))
    check(rows)
    inspect(only(seed,out,0,0),0,0,True)
    before,after = [int(r[3],16) for r in rows if r[0]=="at" and r[2] in ("C5ED20","C5ED24")]
    require(after>before,"No NMI during full-board write")
    print("PASS full board self-replacement, generation wrap, NMIs",after-before)


def first_board():
    from . import first_use
    rows,out = capture("firstTiming",first_use.END,first_use.OPEN|first_use.YES,first_use.RANDOM)
    check(rows,restart=0)
    first_use.check(out)
    before,after = [int(r[3],16) for r in rows if r[0]=="at" and r[2] in ("C5ED20","C5ED24")]
    require(after>before,"No NMI during first use")
    print("PASS first save on randomized board, NMIs",after-before)


def main():
    t,keys = route(7,0,1)
    seed = fixture()
    rows,child = capture("restart",t+600,keys,seed,(240,360,450,535))
    inspect(only(seed,child,1),1,0,True)
    follow,again = capture("reload",1650,save_keys(1),child)
    inspect(only(child,again,1,1),1,1,True)
    check(rows)
    check(follow)
    for buttons,media,interval in ((keys,seed,range(8,19)),(save_keys(1),child,range(40,49))):
        audio = play(1500,buttons,seed=media,audio=True)["audio"]
        for n in interval:
            samples,batches = audio[str(n)]
            require(15900<samples<16100 and batches==30,"Sound output gap")
    print("PASS title and save audio cadence")
    full_board()
    first_board()


if __name__=="__main__":
    main()
