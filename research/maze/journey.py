"""One cold power-on, Anna, both world views, twenty floors, summit and save."""
from pathlib import Path

from enhanced.tests import retro
from enhanced.tests.availability import count
from research import require
from . import expedition, integration, journey_pad, starts, summit_checks, third_checks, trials
from .field import media,probe
from .trials import expect,word

# Ask from the west, walk out of the house, step clear of the entrance,
# zoom out from Lance, select the southern region and choose the Maze.
ENTRY = (trials.YES+" 2390:2540:1left 2580:2660:1down 2850:2864:1right 2900:3020:1down"
         " 3050x 3440x 3750down 3790down 3830down 3870down 3910down 4020a"
         " 4300:4313:1up 4550a 4950:5260:1up 5310a")
ROOMS = [144,138,896,*range(897,902),918,901,*range(902,907),919,906,
         594,534,594,41,594,*range(907,912),920,921,911,*range(912,917),922,916,917,41,917]
BOSSES = [(176,7200),(177,4500),(178,8600),(179,11600),(180,12600),(181,65535)]
RETURN = ("910:983:1up 1170a 1450:1810:1down 2100:2138:1up 2170:2179:1right"
          " 2350a 2710:3100:1up 3300a 3500a")
ITEMS = (242,246,247,248,249)


def walk(v,routes,pages):
    seed = starts.seed(v.julian,v.starts["lance"])
    keys = trials.buttons(ENTRY,save=191000)
    keys.update({n+165374-920:k for n,k in trials.buttons(summit_checks.ATTACK).items()
                 if 1700<=n<25200})
    marks = [900,2360,2800,4500,4900,165374,166000,185000,187000,190600,191900]
    paths = expedition.directions(True,True,routes,True)
    run = retro.play(marks[-1],keys,marks,seed=seed,raw=v.ext.raw,
                     controller=(Path(journey_pad.__file__),dict(paths=paths)))
    return validate(v,pages,run,seed)


def validate(v,pages,run,seed):
    r,pad = run["ram"],run["pad"]
    expect(r[900],144,0,39,23)
    expect(r[2360],144,1,39,23)
    expect(r[2800],138,1)
    require(r[4500][0x16ae9:0x16af1]==bytes((104,40,32,32,1,90,14,0)),"No regional marker")
    expect(r[4900],896,1,32,60)
    require([n for _,n in pad["rooms"]]==ROOMS,"Journey changed rooms")
    progress = pad["progress"]
    for col in range(2,6):
        require(third_checks.changes(row[col] for row in progress)==list(range(13)),
                "Missing fragment or progress reset")
    require(third_checks.changes(row[6] for row in progress)==[0,16,32] and
            all(row[7]==5 for row in progress),"Gate or summit state changed")
    for k in ("topics","offer","legend","sphinx","scene","dinner","cleared","sacrifice",
              "temple","bridge","meadow","register","ascend","wishes","eclipse","baby",
              "homecoming","reactions","gotMaster"):
        require(any(label==v.vm.labels[k] for _,label in pad["events"]),"Missing "+k)
    require([(n,hp) for _,_,n,_,hp in pad["battles"] if 176<=n<=181]==BOSSES,
            "Missing boss or incorrect starting health")
    expect(r[165374],917,191,32,34)
    summit_checks.check_boss(r[166000],pages)
    v.block(r[185000],"eclipse")
    v.block(r[187000],"reactions")
    fresh = run["save"]
    require(all(run["media"][t]==seed for t in r if t<191000),"Early write")
    media.inspect(media.only(seed,fresh,1),1)
    v.saves["walk"] = fresh
    for w in (r[190600],v.reload("walk",917,191,(32,35))):
        expect(w,917,191,32,35)
        summit_checks.verify_prize(w,(1,0,32))
    # Leave through the south exit after the credits for all four relays,
    # then reselect the actual regional point and travel back to Point 4.
    back = v.play("postgame",fresh,RETURN,[1350,2280,2620,3890],slot=1)
    expect(back[1350],896,191,32,26)
    require(trials.compatibility.status(back[2280])[0]==0xc33586,"Missing world map")
    expect(back[2620],896,191,32,60)
    expect(back[3890],917,191,32,60)
    for w in back.values():
        summit_checks.verify_prize(w,(1,0,32))
    require(not back[2620][0xd9da] and not back[3890][0xd9da],"Respawned boss")
    return dict(pad,seed=probe.sha(seed),save=probe.sha(fresh),core=run["binary"],
                tape=run["request"],frames=run["elapsed"],return_slot=2)


def generations(v):
    """Carry the unedited finish in slot 2 to 3, then 1, then 2."""
    seed = v.saves["walk"]
    result = []
    for i,(source,dest) in enumerate(((1,2),(2,0),(0,1))):
        rows = media.select(seed)
        t,keys = media.route(0,source,dest,set(rows))
        # Save before a wolf can reach the boosted opening party.
        keys = {n-(195 if n>=t+50 else 0):k for n,k in keys.items() if n>=t+50 or n<t-195}
        run = retro.play(t+455,keys,[1000,t-196],seed=seed,raw=v.ext.raw)
        preview = run["ram"][1000]
        require(preview[0x1fa4:0x1fa7]==bytes((3,1,source)) and
                preview[0x43de:0x44f0]==rows[source][58:58+0x112] and
                all(s==seed for s in run["media"].values()),"Wrong NG+ donor or early write")
        fresh = run["save"]
        side = int(dest in rows)
        page = media.only(seed,fresh,dest,side)
        media.inspect(page,dest,side,True)
        require(media.select(fresh)[dest]==page,"Unselected generation")
        w = v.play(f"inherit-{i}",fresh,"",[900],slot=dest)[900]
        expect(w,592,0,12,58)
        counts = [count(w,j)+w[0xf460+j-246] for j in ITEMS]
        require(counts==[1,1,1,7,1] and not w[0xf4f3]&48 and not any(w[0xf501:0xf508])
                and not w[0xf4da]&32 and not w[0xf4b0]&240 and third_checks.progress(w)==(0,0)
                and summit_checks.fourth_checks.progress(w)==(0,0,0),"Progress or reward leak")
        result.append(dict(donor=source+1,target=dest+1,generation=side,counts=counts,
                           seed=probe.sha(seed),save=probe.sha(fresh)))
        seed = fresh
    return result
