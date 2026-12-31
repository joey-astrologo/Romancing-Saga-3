"""Controller and native renderer checks for the guarded second chapter-one build."""
from collections import defaultdict
from itertools import groupby

from enhanced.tests import retro
from research import require
from . import expedition, field, ground, patrols, revision, starts, trials
from .field import probe


def observed_path(route,steps):
    """Check every aligned position through the entrance leg and a complete repeat."""
    points = list(map(tuple,route["path"]))
    start = tuple(route["spawn"])
    first = patrols.sweep(start,points)
    loop = patrols.sweep(points[-1],points)[1:]
    cells = [cell for cell,_ in groupby(steps)]
    expected = first+loop*(1+len(cells)//len(loop))
    require(len(cells)>=len(first)+len(loop) and cells==expected[:len(cells)],
            f"Patrol {route['script']:03x} diverged or stopped after {len(cells)} cells")
    return len(cells)-1


def floor(i,story,raw,seed):
    keys = "910up"
    if i==16:
        start = starts.cases(story.vm)["point3"]
        keys = "910up 1110:1430:60a"
    elif i==11:
        start = starts.cases(story.vm)["point2-ready"]
        keys = "910up 1110:1430:60a"
    elif i==6:
        start = starts.cases(story.vm)["resume"]
        keys = "910up 1110:1430:60a"
    elif i==1:
        start = starts.cases(story.vm)["encounter"]
    else:
        prev = story.g[ground.ROOMS[i-1]]
        x,y = prev.check(next(e["source_cells"][0] for e in prev.nav["exits"] if e["mode"]==0))
        start = starts.Start(895+i,x,y+1,7)
    # Arrive via a real exit. Only sample actors after the descriptor is
    # loaded. The field can spend part of a frame constructing the last slot.
    watch = """
if n>960 and w(0xd0a7)==%d and ptr(0x1300)==0xff00b1 and b(0x76)==0 then
    for i=1,14 do
        local p=0xd99a+i*64
        local x,y=w(p+16),w(p+18)
        if b(p)~=0 and b(p+56)==0x19 and b(p+57)==expected[i] and x>0 and y>0 and x%%8==0 and y%%8==0 then
            record("cell",i,x//8,y//8,b(p+46),b(p+31))
        end
    end
end"""%(896+i)
    routes = [r for r in story.routes if r["floor"]==i]
    # Ignore the previous map's actors while the loader is changing maps.
    watch = "local expected={"+",".join(str(r["group"]) for r in routes)+"}\n"+watch
    rows = patrols.fixed(f"loops-{i}",(15000 if i==17 else 12000 if i>=6 else 8500),trials.buttons(keys),raw=raw,
                          seed=starts.seed(seed,start),observe=watch,refresh=field.COLD)
    # The engine fills the action identity before initializing the
    # coordinates. Start when all slots are present in the same frame.
    slots = {r["slot"] for r in routes}
    first = next(t for t,batch in groupby(rows,key=lambda row:row[1])
                 if {int(row[2],16) for row in batch}==slots)
    paths = defaultdict(list)
    for kind,t,*args in rows:
        if int(t)<int(first):
            continue
        slot,x,y,cursor,task = (int(v,16) for v in args)
        require(kind=="cell" and task in (0,1) and cursor%2==0,"Unexpected patrol task")
        paths[slot].append((x,y))
    require(set(paths)==slots,"Missing patrol actor")
    return {r["script"]:observed_path(r,paths[r["slot"]]) for r in routes}


def route(ext,story,seed):
    cells = defaultdict(set)
    for r in story.routes:
        points = list(map(tuple,r["path"]))
        cells[896+r["floor"],r["group"]].update(patrols.sweep(tuple(r["spawn"]),points*2))
    return expedition.connected(ext,story.vm,seed,"fixed",patrols=cells)


POSES = """
local lead=w(0xd9ea)
if n>=1150 and n<1750 and w(0xd0a7)==918 and
        (lead==106 or lead==114 or lead==122 or (lead==128 and seen[122] and n>=seen[122]+24)) then
    local x=w(0xd9ea)
    if not seen[x] then
        seen[x]=n
        local slots={}
        for i=1,6 do
            local p=0xd99a+64*i
            local base=0xc000+32*w(p+20)
            local tiles={}
            for y=0,3 do
                for u=0,255 do
                    tiles[#tiles+1]=string.format("%02X",emu.read(base+512*y+u,emu.memType.snesVideoRam))
                end
            end
            slots[#slots+1]=w(p+16)
            slots[#slots+1]=b(p+10)
            slots[#slots+1]=table.concat(tiles)
        end
        record("pose",table.unpack(slots))
    end
end"""


def poses(raw,vm,seed,key):
    src = starts.seed(seed,starts.cases(vm)[key])
    rows,after = probe.run("walk-"+key,1740,trials.buttons("920a 1060:1400:60a"),
        body="local seen={}",observe=POSES,seed=src,raw=raw,refresh=field.COLD)
    require(src==after and len(rows)==4,"Incomplete march "+key)
    images = [[] for _ in range(6)]
    for row,x,frame in zip(rows,(106,114,122,128),(1,2,3,0)):
        kind,t,*values = row
        require(kind=="pose" and len(values)==18,"Missing marching actor")
        for i,goal in enumerate([x,x-16,x-32]+[320-x]*3):
            pos,phase,pixels = values[3*i:3*i+3]
            require(int(pos,16)==goal and int(phase,16)==frame,"March marks")
            images[i].append(probe.sha(bytes.fromhex(pixels)))
    for i,(a,b,c,d) in enumerate(images):
        require(b==d and len({a,b,c})==3,f"Check walking pose {i+1} on {key}")
    return dict(frames=[int(row[1]) for row in rows],tiles=images)


def owners_for(n):
    if n==192:
        return 6,8,1,0x10a2
    return 10 if n==165 else 12,6,2,0x10c6


def retire(raw,w,n):
    """Feed the native retirement routine real C1 records in both possible orders."""
    from enhanced.tests.accessories import assign,readers
    setup = (assign(0x106f,w[0x106f:0x1137])+assign(0x1306,[n])+
             assign(0xd0a7,w[0xd0a7:0xd0a9])+"""
rep #$20
lda.w #0
tcd
lda.w #$5a5a
sta.w $3e00
ldx.w #$3e00
ldy.w #$3e01
lda.w #$37fe
mvn $7e,$7e
sep #$20
""")
    base,size,slot,addr = owners_for(n)
    blocks = bytes(range(base,base+size))
    cleared = b"\xff"*size
    require(w[addr:addr+size]==w[addr+36:addr+36+size]==blocks,"Missing shared pair")
    for first in (slot,slot+1):
        code = setup+assign(0xf1c,[1,128+first,0,0,0,128])+"jsr.w $1ccd\n"
        after = readers(bytes(131072),0xc1,code,origin=0x3000,raw_base=raw)
        old,new = (addr,addr+36) if first==slot else (addr+36,addr)
        require(after[old:old+size]==cleared and after[new:new+size]==blocks and
                after[0x1123:0x1137]==w[0x1123:0x1137] and
                after[0x3e00:0x7600]==b'Z'*0x3800,"Surviving image damaged")
        code += assign(0xf1d,[129+slot*2-first])+"jsr.w $1ccd\n"
        last = readers(bytes(131072),0xc1,code,origin=0x3000,raw_base=raw)
        require(last[new:new+size]==last[old:old+size]==cleared and
                last[0x1123:0x1137]==bytes(base)+b'\xff'*(20-base) and
                last[0x3e00:0x7600].count(0)==size*512,"Last owner failed to release graphics")


def fight(raw,n,source,positions=revision.ORIGINS):
    """Follow every originally flagged group through actions back to the field."""
    end = 24500 if n in positions and (n<145 or n>=250) else 17500 if n>=163 else (11500 if n==154 else 8000)
    marks = [1360,*range(1600,end+1,100)]
    keys = f"910up 1420:{end}:7a"
    if n in (192,197,98,103,107,253):
        # These groups can defeat the opening party on repeated basic
        # attacks. Use Scattered Petals on the first turn of the replay.
        from .second_checks import update_slot
        for i in range(6):
            source = update_slot(source,0,2+41*i+17,bytes((50,47))+b"\xff"*6)
        moves = " ".join(f"{i}down {i+20}a {i+40}a" for i in range(1450,1820,75))
        keys = f"910up {moves} 1850:{end}:7a"
    d = retro.play(end,trials.buttons(keys),marks,seed=source,raw=raw)
    require(d['save']==source and d['ram'][1360][0x1306]==n,"Wrong field encounter")
    if n!=249:
        row = 0xe0c0+15*{2:7,3:4,4:2}[len(positions[n])]
        require(trials.word(d["ram"][1360],0x146e)==row and
            trials.word(d["ram"][1360],0x1470)==row+10,"Target navigation changed")
    pair = n in (155,156,157,165,192)
    base,size,slot,addr = owners_for(n)
    if pair:
        retire(raw,d['ram'][1360],n)
    owners = []
    for t,w in d['ram'].items():
        if w[0x1300:0x1303]==bytes.fromhex("b100ff"):
            # There is one frame of field dispatch before the cleanup event.
            if w[0x76] or w[0xd9da]:
                continue
            require(w[0xf505]==7 and
                    (not pair or owners in ([2,1,0],[2,1])),
                    f"Encounter {n} cleanup, owners {owners}")
            return dict(frame=t,owners=owners,tape=d["request"])
        if pair:
            a,b = w[addr:addr+size],w[addr+36:addr+36+size]
            require(all(v in (bytes(range(base,base+size)),b'\xff'*size) for v in (a,b)),
                    "Shared block list changed")
            count = int(a[0]==base)+int(b[0]==base)
            require(w[0x1123+base:0x1123+base+size]==bytes([0 if count else 255])*size,"Bad pool state")
            if not owners or owners[-1]!=count:
                owners.append(count)
    raise ValueError(f"No field return from group {n}")


def allocation(groups,second=False):
    """Require disjoint backing blocks except for the exact duplicate pairs."""
    expected = set(range(145,179))|set(range(183,188)) if second else set(range(145,163))|{176,177}
    require(len(groups)==len(expected) and {g["group"] for g in groups}==expected,
            "Incomplete paired captures")
    for row in groups:
        n = row["group"]
        images = row["images"]
        shared = n in (155,156,157,165)
        if shared:
            require(len(images)==4 and images[2]["enemy"]==images[3]["enemy"] and
                    images[2]["blocks"]==images[3]["blocks"] and row["allocated"]==(16 if n==165 else 18),
                    f"Missing duplicate pair in {n}")
        require(not row["issues"] and row["range_over"]==row["time_over"]=="false" and
                row["allocated"]<=20 and
                row["allocated"]==row["blocks"]-(6 if shared else 0) and
                row["verified_cells"]==4*row["blocks"],f"Unsafe layout in {n}")


def saved_patrol(v,story):
    """Save during a step. Check all six actors continue along their own paths."""
    before = v.play("patrol-save","encounter","910up",[1700,2450],save=1700)[1700]
    trials.expect(before,897,7,30,77)
    after = v.play("patrol-reload",v.saves["patrol-save"],"",[900,1050,1400],slot=1)
    for w in after.values():
        trials.expect(w,897,7,30,77)
    for row in story.routes:
        if row["floor"]!=1:
            continue
        p = 0xd99a+64*row["slot"]
        def pose(w):
            return trials.word(w,p+16),trials.word(w,p+18),w[p+46]
        samples = [pose(w) for w in (before,*after.values())]
        targets = row["path"]
        require(len(set(samples))==4,"Stopped patrol after Continue")
        for x,y,cursor in samples:
            require(cursor%2==0 and cursor//2<len(targets),"Invalid saved target")
            j = cursor//2
            cells = patrols.sweep(targets[j-1],[targets[j]])
            require(min(abs(x-u*8)+abs(y-v*8) for u,v in cells)<=4,
                    f"Left patrol {row['script']:03x} after Continue")


def safe_return(tag,raw,vm,julian):
    """Repeat the original pursuit tapes. Do not move after leaving the scene."""
    start,steps,end = patrols.TESTS[tag]
    flags = {"back":15,"won":31}[tag]
    rows = patrols.fixed("idle-"+tag,end,trials.buttons(steps),raw=raw,
                         seed=starts.seed(julian,starts.cases(vm)[start]),
                         observe=patrols.WATCH,refresh=field.COLD)
    first = None
    closest = 10000
    for kind,t,*args in rows:
        room,pc,busy,progress,group,*p = (int(v,16) for v in args)
        if first is None:
            if room!=901 or pc!=0xff00b1 or busy or progress!=flags:
                continue
            first = int(t)
        require((room,pc,busy,progress,p[1],p[2])==(901,0xff00b1,0,flags,328,408),
                "Interrupted after "+tag)
        for i in range(3,33,3):
            live,x,y = p[i:i+3]
            require(live,"Missing patrol on return")
            closest = min(closest,abs(x-p[1])+abs(y-p[2]))
    require(first and end-first>=1800 and closest>=8*10,"Unsafe return after "+tag)
    return dict(first=first,last=end,nearest_pixels=closest)
