"""Long-call cost, stack contract, NMI survival and bus detector controls."""
from collections import Counter
from tools import survey
from . import OUT, WINDOWS, require, save, variant
from .native import START, STOP, cart, code
from .matrix import inspect, instrument, crosses

SITES = (0xc21400,0x403000,0x441000,0x4d1400)
# M=X=0, 16-bit arguments, 32-word additive check. Restore caller state.
KERNEL = """php
phb
phd
pha
phx
phy
phk
plb
lda.w #$0600
tcd
lda.w #0
ldx.w #0
Loop:
clc
adc.w ${table:04x},x
inx
inx
cpx.w #$0040
bne Loop
dey
bne Again
sta.l $7e1200
ply
plx
pla
pld
plb
plp
rtl
Again:
ldx.w #0
bra Loop
"""
ISR = """php
rep #$30
pha
lda.l $7e1202
inc a
sta.l $7e1202
sep #$20
lda.l $004210
rep #$20
pla
plp
rti
"""


def measure():
    parts = {h+0xea:b"\x00\x90" for h in (0xff00,0x40ff00)}
    for p in (0x9000,0x409000):
        parts[p] = code(0x9000,ISR)
    for pc in SITES:
        p = pc & 0x3fffff if pc>=0xc00000 else pc
        parts[p] = code(p&65535,KERNEL.format(table=(p&65535)+256))
        parts[p+256] = b"\x01\x00"*32
    common = START+"""lda.w #$0000
sta.l $7e1202
lda.w #$0800
tcd
ldx.w #$9753
"""
    program = common
    hooks = """local function mark(a)
    local t=emu.getState()
    record("tick",a,t.masterClock,t["cpu.sp"],t["cpu.dbr"],t["cpu.d"],
           t["cpu.a"],t["cpu.x"],t["cpu.y"],t["cpu.ps"],w(0x1200),w(0x1202))
end
hook(0x009000,mark)
"""
    calls = []
    for fast in (0,1):
        for pc in SITES:
            for n in (1,512) if fast and pc==SITES[-1] else (1,):
                program += f"""sep #$20
lda.b #${fast:02x}
sta.w $420d
lda.b #${128 if n>1 else 0:02x}
sta.w $4200
lda.b #$7e
pha
plb
rep #$30
ldy.w #${n:04x}
lda.w #$1357
"""
                start = 0xc08000+len(code(0x8000,program))
                calls.append((fast,pc,n,start))
                hooks += f"hook({start},mark) hook({start+4},mark)\n"
                program += f"jsl ${pc:06x}\nphk\nplb\nsep #$20\nlda.b #0\nsta.l $004200\npha\nplb\nrep #$30\n"
    for pc in SITES:
        # First instruction after PHK/PLB and six saved registers.
        hooks += f"hook({pc+8},mark)\n"
    # Force current-bank reads plus direct and indirect table detection.
    for a,b in WINDOWS:
        src = a-1 if a&65535 else a
        program += f"""sep #$20
stz.w $4300
lda.b #$22
sta.w $4301
rep #$20
lda.w #${src&65535:04x}
sta.w $4302
lda.w #$0008
sta.w $4305
sep #$20
lda.b #${a>>16:02x}
sta.w $4304
lda.b #$01
sta.w $420b
sta.w $420c
stz.w $420c
"""
    parts[0x8000] = code(0x8000,program+STOP)
    image = cart(parts)
    trace = capture("timing",image,hooks+"""
run(8,function() end,nil,function() record("stop",w(0x1ff0)) end)
""")
    rows,counts = [],Counter()
    for row in trace.splitlines():
        op,_,*vals = row.split()
        if op=="tick":
            rows.append(tuple(int(x,16) for x in vals))
        if op=="auditHit":
            kind,p = [int(x,16) for x in vals[:2]]
            counts[kind,p>>16] += 1
        if op=="auditChannel":
            kind,ch,ctl,bank,lo,n = [int(x,16) for x in vals]
            require(kind or crosses(bank,lo,ctl,n),"Bad MDMA test")
            counts[3+kind,bank] += 1
    for a,b in WINDOWS:
        require(all(counts[k,a>>16] for k in (1,2,3,4)), "Silent monitor")
    require("stop 8 5AC1" in trace,"Did not return")
    try:
        inspect(trace,image)
    except ValueError as exc:
        require("Candidate bus access" in str(exc),"Bad trap")
    else:
        raise ValueError("Detector accepted the active reader")
    result = []
    for fast,pc,n,start in calls:
        pre,inside = rows.pop(0),rows.pop(0)
        arrivals = []
        while rows and rows[0][0]==0x9000:
            arrivals.append(rows.pop(0))
        post = rows.pop(0)
        require((pre[0],inside[0],post[0])==(start,pc+8,start+4) and
                pre[2:9]==post[2:9] and pre[2:8]==(0x1fff,0x7e,0x800,0x1357,0x9753,n)
                and inside[2:4]==(0x1ff2,pc>>16) and post[9]==n*32,"Broken call")
        require((n>1)==bool(arrivals) and len(arrivals)==post[10]-pre[10],"NMI coverage")
        result.append(dict(site=f"{pc:06X}",fast=fast,iterations=n,clocks=post[1]-pre[1],
                           interrupts=len(arrivals),sp=[a[2] for a in arrivals]))
    require(not rows and result[4]["clocks"]<result[0]["clocks"],"Unexpected timing")
    return dict(calls=result,probes={f"{k}/{b:02X}":n for (k,b),n in counts.items()})


def capture(name,image,body):
    folder = OUT/name
    folder.mkdir(exist_ok=True,parents=True)
    script = folder/"probe.lua"
    script.write_text(instrument(body))
    return survey._capture(image,script,folder,fixture=True)


def workshop():
    # Exercise the stock shop list generator through the same four masks as
    # research.probes.offers, with the integrated English dispatch installed.
    result = []
    for index in (-1,3):
        image = variant(index)
        body = START
        for i in range(4):
            body += f"""rep #$30
lda.w #$0600
tcd
sep #$20
lda.b #$7e
pha
plb
lda.b #$24
sta.b $01
rep #$20
stz.w $f4dc
stz.w $f4de
stz.w $f4e2
lda.w #${(i&1)|((i&2)<<14):04x}
sta.w $f4e0
sep #$20
jsr.w $a6c6
rep #$30
"""
            for j in range(0,10,2):
                body += f"lda.l ${0x7e4f75+j:06x}\nsta.l ${0x7e1200+10*i+j:06x}\n"
        require(image[0x5a749]==0x20, "Changed renderer boundary")
        sample = cart({0x50000:code(0,body+STOP),0x5a749:b"\x60"},entry=0xc50000,index=index)
        trace = capture("shop"+str(index),sample,"""
run(3,function() end,nil,function() record("stock",w(0x1ff0),hex(0x1200,40)) end)
""")
        require("auditHit" not in trace and "auditChannel" not in trace,"Active reader")
        raw, = [bytes.fromhex(r.split()[3]) for r in trace.splitlines() if r.startswith("stock 3 5AC1 ")]
        rows = [list(raw[j:j+10].rstrip(b"\xff")) for j in range(0,40,10)]
        require(rows==[[],[204],[],[204]],f"Shop mismatch {rows}")
        result.append(rows)
    return result


if __name__=="__main__":
    data = measure()
    print(data)
    data["offers"] = workshop()
    save(OUT/"timing.json",data)
