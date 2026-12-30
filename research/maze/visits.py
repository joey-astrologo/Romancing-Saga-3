"""Reproducible variants of the first chapter on fresh, private media."""
from . import starts,trials,route_test
from .field import media,probe
from .trials import word,expect,necklaces
from research import require


def revise(seed,change):
    page = media.page(seed,0)
    b = bytearray(media.inspect(page,0))
    change(b)
    out = media.replace(seed,0,media.packet(page,0,body=b))
    require(media.select(out)=={0:media.page(out,0)},"Invalid scenario")
    return out


def canonical(seed):
    """Use the tested animation phase on the isolated Julian donor."""
    def pose(b):
        b[starts.ACTORS+16] |= 128
    fixed = revise(seed,pose)
    require(probe.sha(fixed)=="9339ac2193c7f6abce00fc1e0e6be105ae9f5188451f166eb840ccf6899cdd5a",
            "Unexpected change in the generated Julian opening")
    return fixed


def relocate(opening,template,*,equip=False):
    """Keep the actual opening party, formation and story. Borrow the test landing only."""
    t = media.inspect(media.page(template,0),0)
    def change(b):
        b[261:264] = t[261:264]
        if t[starts.PROGRESS]&16:
            require(b[0x15f:0x161]==bytes((255,0)),"Occupied fixture slot")
            b[0x15f:0x161] = bytes((246,1))
        for p in (starts.PROGRESS,starts.VOICES):
            b[p] = t[p]
        p = starts.ACTORS
        b[p+4:p+7] = t[p+4:p+7]
        b[p+24:-5] = t[p+24:-5]
        if equip:
            # Borrow only the same quick-test stats and gear as starts.seed.
            for i in range(b[0x110]):
                p = 2+41*i
                for a,z in ((2,4),(5,7),(9,13),(33,34),(37,41)):
                    b[p+a:p+z] = t[p+a:p+z]
    return revise(opening,change)


def stock(seed,count,warehouse,full):
    def change(b):
        if full:
            b[0x121:0x161] = bytes(v for i in range(32) for v in (i,1))
        if count:
            b[0x121:0x123] = bytes((246,count))
        b[0x1e8] = b[0x1e8]&240 | warehouse
    return revise(seed,change)


RESUME = "910:936:1up 1140:1430:60a"
RETURN = "1600up 1790:2040:60a"
SECOND = "2360:2400:1up 2630:2870:60a 2970up 3130:3400:60a"


def hero(v,index):
    # Native New Game and first save, then isolated starting positions.
    # Two court openings have fewer than six people, including a solo lead.
    _,opening = media.start(index,raw=v.ext.raw)
    actor = media.ACTORS[index]
    body = media.inspect(media.page(opening,0),0)
    size = body[0x110]
    prefix = f"actor-{actor}-"
    def at(key):
        return relocate(opening,starts.seed(v.julian,v.starts[key]))

    def party(w):
        require(w[0xf319]==size and w[0xf000:0xf000+128*size:128]==body[2:2+41*size:41],
                f"Party changed for {actor}")

    frames = v.play(prefix+"intro",at("floor1"),"910up 1250:1900:60a",[1150,1530])
    variant = actor if actor in (1,2,6,7) else 0
    v.block(frames[1150],f"arrival_{variant}")
    expect(frames[1530],897,7,30,77)
    party(frames[1530])
    branch = {4:"lead",7:"away_7"}.get(actor,"member")
    # The absent version reaches the choice one A pulse earlier.
    start = 2220 if actor==7 else 2280
    steps = f"920a 1060:{start-30}:60a {start}down {start+60}a {start+120}:{start+340}:60a"
    name = prefix+"decline"
    frames = v.play(name,at("khalid-member"),steps,[970,1510,start+180,start+410,start+1200],
                    save=start+440)
    v.block(frames[970],branch)
    v.block(frames[1510],"scene")
    v.block(frames[start+180],"refuse")
    for w in (frames[start+410],v.reload(name,901,15,(41,51))):
        party(w)
        expect(w,901,15,41,51)
        require(w[0xdc5a]==1 and w[0xf507]>>4==12,"Retry lost")
    retry = v.play(prefix+"retry",v.saves[name],"920a 1060a 1120a",[970,1480],slot=1)
    v.block(retry[970],{4:"lead2",7:"away2_0"}.get(actor,"member2"))
    v.block(retry[1480],"scene")

    # Separate accelerated battle. The solo party loses on this input tape,
    # so check the reset and second attempt instead of claiming a clear.
    strong = relocate(opening,starts.seed(v.julian,v.starts["khalid-member"]),equip=True)
    if actor==7:
        fight = v.play(prefix+"loss",strong,trials.WISH,[2900,7350,7650,8800])
        require(word(fight[7350],0xd0a7)==0,"Missing defeat")
        party(fight[7650])
        expect(fight[7650],901,7,43,52)
        require(fight[8800][0xf505]==7 and not necklaces(fight[8800]),"Credit after defeat")
        v.boss(fight[8800],91,4500)
    else:
        end = 7800 if actor==6 else 9500
        fight = v.play(prefix+"win",strong,trials.WISH+" 9360:9500:7a",[2900,end])
        w = fight[end]
        party(w)
        expect(w,901,31,41,51)
        require(necklaces(w)==1 and not w[0xf460] and not w[0xdc5a],"Award on victory")
    v.boss(fight[2900],91,4500)

    name = prefix+"loop"
    frames = v.play(name,at("resume")," ".join([RESUME,RETURN,SECOND]),
                    [1560,2230,2910,3530,4360],save=3600)
    for t in (1560,2910):
        expect(frames[t],901,63,41,17)
        require(not frames[t][0xdc5a],"Memory actor reappeared")
    for w in (frames[2230],frames[3530],v.reload(name,896,63,(32,26))):
        party(w)
        expect(w,896,63,32,26)
        require(not w[0xd9da] and necklaces(w)==1 and w[0xf507]>>4==12,"Lost relay state")
    again = v.play(prefix+"cold-resume",v.saves[name],RESUME,[1560],slot=1)[1560]
    party(again)
    expect(again,901,63,41,17)
    require(not again[0xdc5a] and necklaces(again)==1,"Cold relay state")
    return dict(leader=actor,opening=probe.sha(opening),size=size,branch=branch,
                arrival=variant,roster=list(body[2:2+41*size:41]),
                outcome="loss and retry" if actor==7 else "win")


STOCK = [(8,0,True,9,0),(9,0,True,9,1),(9,9,False,9,9),
         (9,9,True,9,9),(0,8,True,0,9),(1,9,False,2,9)]


def inventory(v,row):
    count,warehouse,full,bag,store = row
    name = f"stack-{count}-{warehouse}-{int(full)}"
    src = stock(starts.seed(v.julian,v.starts["khalid-member"]),count,warehouse,full)
    frames = v.play(name,src,trials.WISH,[2900,9370,10200],save=9410)
    v.boss(frames[2900],91,4500)
    pending = count+warehouse==bag+store
    flags = 79 if pending else 31
    for w in (frames[9370],v.reload(name,901,flags,(41,51))):
        expect(w,901,flags,41,51)
        require((necklaces(w),w[0xf460],w[0xdc5a])==(bag,store,int(pending)),"Prize accounting")
    if pending:
        # Make room only in the warehouse of a copy of the actual pending save.
        seed = v.saves[name]
        page = media.page(seed,1)
        b = bytearray(media.inspect(page,1))
        b[0x1e8] -= 1
        free = media.replace(seed,1,media.packet(page,1,body=b))
        after = v.play(name+"-claim",free,"910down 960a 1140a 1260a",[1330],slot=1)[1330]
        expect(after,901,31)
        require((necklaces(after),after[0xf460],after[0xdc5a])==(9,9,0),"Pending retry")
    return dict(bag=bag,warehouse=store,pending=pending)


def check(ext,vm,seed):
    v = trials.Trial(ext,seed,vm)
    cases = {}
    jobs = [(f"opening{i}",hero,(v,i)) for i in range(8)]
    jobs += [(f"stock{i}",inventory,(v,row)) for i,row in enumerate(STOCK)]
    route_test.batch(jobs,cases)
    return dict(cases=cases,trials=v.runs)
