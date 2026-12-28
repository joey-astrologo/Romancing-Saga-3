"""Independent timing, picture and SRAM checks. Require like-for-like comparisons first."""
import json
import os
from pathlib import Path

from .. import routes
from ..cartridge import fixture, require, sha
from ..special import events
from . import census, cores, exchange as ex

START = {k:"start" for k in range(120,300,30)}
SLOTS = dict(room=7,court=2,forest=0)


def pulse(keys):
    return {f+i:k for f,k in keys.items() for i in range(4)}


def buttons(slot,until,end):
    keys = {**START,330:"a"}
    if slot>=4:
        keys[300]="down"
    for i in range(slot%4):
        keys[375+30*i]="down"
    for f in range(540,until,30):
        keys[f]="start" if 600<=f<690 else "a"
    for t,key in {60:"select",190:"up",240:"a",360:"a",690:"right",1340:"down",1710:"down"}.items():
        keys[until+t]=key
    for f in (9840,9900,9980,10220,10320,10410,10550,10650,10820,10930,11020,11190,11300,11400):
        keys[until+f-9410]="a"
    return {f:v for f,v in pulse(keys).items() if f<end}


def word(buf,p):
    return int.from_bytes(buf[p:p+2],"little")


def field(data,f,place,walking=False,menu=False):
    area,x,y,ids,_ = ex.PLACES[place]
    ram = data["ram"][f]
    vector = int.from_bytes(ram[0x1300:0x1303],"little")
    require((word(ram,0xD0A7),word(ram,0xD9AA),word(ram,0xD9AC),ram[0x76],vector)==
            (area,x+8*walking,y,0,0xC5F3C5 if menu else 0xFF00B1),"Core field, input or vector")
    if menu:
        require(ram[0x6D7]==int(len(ids)>1),"Wrong equipment member")
    return ex.sample(ram[0xF000:0xFE00],place)


def play(cart,place):
    t = ex.TIMES[place]
    end = t+(2080 if place=="room" else 790)
    replay = cores.run(cart,end,buttons(SLOTS[place],t,end),[t,t+320,end],[t,end])
    raw = replay["save"]
    require(raw[:2]==(b"\xff\x02" if place=="room" else b"\xff\x00"),"Cursor")
    for idx in range(raw[1]+1):
        ex.stored(raw,idx)
    if not raw[1]:
        require(raw[2732:]==ex.saves.BLANK[2732:],"Write crossed slot boundary")
    before = field(replay,t,place)
    packed = ex.sample(replay["ram"][t+320][0xF000:0xFE00],place)
    bag = replay["ram"][t][0xF32A:0xF36A]
    compact = b"".join(bag[i:i+2] for i in range(0,64,2) if bag[i+1] and bag[i]!=255)
    require(dict(before,bag=sha(compact+b"\xff\x00"*((64-len(compact))//2)))==packed,
            "Menu bag normalization")
    return raw,dict(party=packed,input=sha(raw),
                    captures={n:sha(cores.pixels(replay,n)) for n in (t,end)})


def load(cart,place,raw,core=None,lead=0):
    keys = pulse({**START,330:"a",780:"right",840:"select",960:"a",1050:"down",1140:"a"})
    keys = {f-lead if f>400 else f:k for f,k in keys.items()}
    marks = [f-lead for f in ex.MOMENTS]
    replay = cores.run(cart,1320,keys,marks,marks,sram=raw,core=core)
    require(replay["save"]==raw and replay["region"]==0,"Unexpected save or region change")
    screenshots = {}
    state = field(replay,marks[0],place)
    for i,f in enumerate(marks):
        require(field(replay,f,place,i>0,i==2)==state,"Unstable state after load")
        screenshots[f] = cores.pixels(replay,f)
    require(len(set(screenshots.values()))==3,"Static frame")
    return dict(party=state,input=sha(raw),screens={f:sha(v) for f,v in screenshots.items()},
                core=replay["core"],version=replay["version"],binary=replay["binary"]),screenshots,replay["ram"]


def visible(src,parity=0):
    """Mesen RGB8 with 239 lines or both hires fields. Compare all 224 visible rows."""
    require(len(src) in (256*239*3,512*478*3),"Bad picture")
    scale = 2 if len(src)>256*239*3 else 1
    pitch = 768*scale
    require(0<=parity<scale,"Field parity")
    buf = b"".join(src[i*pitch:(i+1)*pitch] for i in range(7*scale+parity,231*scale,scale))
    return bytes(x>>3 for x in buf)


def compare(states,ram,pics,video):
    result = {}
    for f in ex.MOMENTS:
        work = ram[f][0xF000:0xFE00]
        diffs = [[i,v,w] for i,(v,w) in enumerate(zip(work,states[f])) if v!=w]
        require(all(i==0x30D or f==1260 and i>=0xB00 for i,v,w in diffs),
                "Cross-core persistence mismatch")
        pixels = []
        for parity in range(2 if f==1260 else 1):
            a,b = visible(pics[f"at{f}"],parity),video[f]
            require(len(a)==len(b),"Cross-core geometry")
            count = sum(a[i:i+3]!=b[i:i+3] for i in range(0,len(a),3))
            pixels.append(count)
        result[f]=dict(changed_pixels=pixels,changed_work=diffs)
    return result


def hazard(cart,raw):
    keys = pulse({**START,330:"a",780:"right",840:"select",960:"a",1050:"down",1140:"a"})
    data = cores.run(cart,1320,keys,[720,810,841,860,900,1260],[1260],sram=raw)
    field(data,720,"forest")
    field(data,810,"forest",True)
    modes = [int.from_bytes(w[0x1300:0x1303],"little") for w in data["ram"].values()]
    battle = modes[-1]==0xFEA032
    if battle:
        require(0xFF9614 in modes and word(data["ram"][1260],0x9BA)==0x2500,"Battle transition")
    else:
        field(data,1260,"forest",True,True)
    return dict(modes=modes,battle=battle,frame=sha(cores.pixels(data,1260)))


def interchange(root,out,carts,place):
    print("Core save and restore",place,flush=True)
    results = {}
    for side,other in (("original","rebuilt"),("rebuilt","original")):
        writer,reader = carts[side],carts[other]
        raw,write = play(writer,place)
        peer = ex.write(root,out,writer,side,place)
        # Compare every slot before transferring files across both core and cartridge.
        changes = [ex.delta(ex.stored(raw,i),ex.stored(peer,i)) for i in range(raw[1]+1)]
        mesen,pics,states = ex.restore(root,out,reader,other,place,raw,place)
        matched,video,ram = load(reader,place,raw)
        via = matched if raw==peer and place!="forest" else load(
            reader,place,peer,lead=180 if place=="forest" else 0)[0]
        require(write["party"]==mesen["summary"]==matched["party"]==via["party"],"Transfer mismatch")
        results[side]=dict(writer=write,reader=matched,from_mesen=via,from_snes9x=mesen,
                           actor_changes=changes,comparison=compare(states,ram,pics,video))
        if place=="forest":
            original,rebuilt = [hazard(c,peer) for c in carts.values()]
            require(original==rebuilt,"Late encounter differs on the same SRAM")
            results[side]["late"] = original
    for key in ("writer","reader"):
        require(results["original"][key]==results["rebuilt"][key],"Snes9x pair changed at "+place)
    return results


def video_pages(f,initial,current,other,stock):
    """Two regions shrink as BG data arrives. Preserve power-on bytes separately."""
    require(all(len(v)==65536 for v in (initial,current,other,stock)),"VRAM size")
    residue = ((0x4000 if f==480 else 0x4800,0x5000),(0x7000 if f==480 else 0x7C00,0xA000))
    expected = bytearray(other)
    for a,b in residue:
        require(other[a:b]==stock[a:b] and current[a:b]==initial[a:b],"VRAM residue changed")
        expected[a:b] = initial[a:b]
    require(current==expected,"Transferred VRAM differs")
    return sum(b-a for a,b in residue)


def timing(root,out,cart,side):
    trace = routes.replay(root,out/"phase6",cart,side,"synchrony","sync")
    rows,pics = routes.read(trace,"sync",1310)
    times = [1,10,60,180]+list(range(470,490))+list(range(1260,1317))
    s9 = cores.run(cart,max(times),snapshots=times,pictures=times[4:])
    video = {f:sha(cores.pixels(s9,f)) for f in times[4:]}
    require(s9["ram"][1][0xD941]==85 and s9["ram"][10][0xD941]==0,"Snes9x initialization")
    regs = {}
    for row in events(rows,"sync"):
        f,_,power,nmi,dma,last,mask,started,done,vec,vm,scroll,y,phase,tick,limit,addr,port = row
        regs[f] = dict(sample=row[2:])
        if f==1:
            continue
        if f==10:
            require(scroll==y==port==0 and vec==0xFF00B1,"Mesen initialization")
        require(started-done in (0,1) and vec==0xFF00B1,"Sound handshake or NMI handler")
        if f<470:
            if f==180:
                require(port==int.from_bytes(s9["ram"][f][0x1C00:0x1C04],"big"),"Command buffer")
            continue
        require(nmi==f-59 and dma>nmi and last==64 and started==done==8909,"NMI, DMA or APU counts")
        if f>=1270:
            require(mask==8 and vm==0xFC09C9 and y==65524 and phase==tick>>2&15 and
                    limit==144-phase and addr==0xD813+2*phase,"Wave state")
        else:
            require(mask==0 and vm==0,"Coast mask or VM")
        rgb = sha(visible(pics[f"at{f}"]))
        same_picture = [t for t,v in video.items() if v==rgb and abs(t-f)<=8]
        same_state = []
        for t,w in s9["ram"].items():
            if abs(t-f)<=8 and word(w,0xD941)==scroll and word(w,0xD949)==y and (
                    int.from_bytes(w[0x78:0x7B],"little")==vm and w[0xD77C:0xD77E]==bytes([phase,tick])
                    and w[0xD780]==limit and word(w,0xD781)==addr):
                same_state.append(t)
        require(same_picture and same_state,f"Missing image or state at {side} {f}")
        regs[f].update(picture=same_picture,state=same_state,aligned=sorted(set(same_picture)&set(same_state)))
    require(len(pics)==26 and len(regs)==30 and len({sha(v) for v in pics.values()})>=12,
            "Missing animation phases")
    memory = {}
    for f in (1,480,1280,1300):
        chunks = [r for r in events(rows,"vram") if r[0]==f]
        require([r[2] for r in chunks]==list(range(4)),"Missing VRAM page")
        current = b"".join(r[3].to_bytes(16384,"big") for r in chunks)
        if f==1:
            initial=current
        else:
            memory[f]=video_pages(f,initial,current,s9["vram"][f],s9["vram"][1])
    return dict(registers=regs,untouched=memory,trace=sha(trace.encode()),video=video)


def check(root,out,image):
    dest = out/"phase6/platforms.json"
    dest.unlink(missing_ok=True)
    carts = dict(original=image,rebuilt=(out/"rs3.sfc").read_bytes())
    require(image==carts["rebuilt"],"Expected stock link")
    times = {k:timing(root,out,cart,k) for k,cart in carts.items()}
    require(times["original"]["video"]==times["rebuilt"]["video"],"Different NTSC Snes9x images")
    matrix = {place:interchange(root,out,carts,place) for place in SLOTS}
    extra = os.getenv("ACCURACY_CORE")
    other = None
    if extra:
        src = ex.write(root,out,image,"original","room")
        a,b = [load(c,"room",src,Path(extra).expanduser().resolve())[0] for c in carts.values()]
        require(a==b and a["party"]==matrix["room"]["original"]["writer"]["party"],
                "Additional accuracy core")
        other=a
    dest.write_text(json.dumps(dict(timing=times,routes=matrix,additional=other),
                               sort_keys=True,indent=2)+"\n")
    print("PASS Snes9x cartridge pairs, 26 animation samples per side and three bidirectional saves",
          "plus "+other["version"] if other else "")


if __name__=="__main__":
    check(census.ROOT,census.ROOT/"build",fixture())
