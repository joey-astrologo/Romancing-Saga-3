"""Make new slot-one seeds using the game's own room loader and save menu."""
from concurrent.futures import ThreadPoolExecutor
import json

from enhanced.tests import retro
from research import require
from . import aftermath_checks as story, aftermath_guide, quest_checks, starts, trials, visits
from .field import media
from .quest_review import BEDSIDE, CHARL, enter
from .second_rewards import screen
from .trials import word

# Names, room, x, y, quest stage, expected actor pictures. An empty
# tuple is a positive check for an empty room after a long diversion.
ROOMS = (
    ("sleeping-muse",769,*BEDSIDE,9,(16,158,49,35,43)),
    ("charl",769,*CHARL,9,(16,158,49,35,43)),
    ("charl-return",769,*CHARL,10,(16,158,49,35,43)),
    ("first-chest-20h",448,38,44,3,(89,)),
    ("second-chest-5h",458,48,39,1,(86,75)),
    ("second-chest-10h",458,48,39,2,(86,)),
    ("third-chest-10h",460,54,40,2,(88,)),
    ("third-chest-20h",460,54,40,3,()),
)

# Walk to the head of the bed from Charl, then verify the return trip
# on a cold load. A valid talk target alone can be inside solid scenery.
TO_MUSE = "1290:1349:1left 1390:1473:1up 1520:1539:1left 1560down"
TO_CHARL = "1000:1019:1right 1060:1151:1down 1200:1259:1right 1300:1320:1up 1370a"


def after_gon(body):
    # Event 554 sets B5 bit 0 on the earlier visit about Gon. The house
    # entrance checks it independently of the dream stage in B7.
    body[0x247] |= 1


def native(v,home,row):
    key,n,x,y,stage,pics = row
    _,src = story.scenario(v.vm,v.julian,"dream")
    bedside = key=="sleeping-muse"
    entry,steps,save = (x,y),"",1340
    if n==769:
        src = visits.revise(src,after_gon)
        flags = [[0xf489,"03"],[0xf4c5,f"{stage:02x}"]]
        if bedside:
            entry,steps,save = CHARL,TO_MUSE,1610
            expected = (0,0xd00+v.vm.labels["end"])
        else:
            steps = "1290up"
            expected = (1,0x55e+stage-9)
    else:
        flags = [[0xf4bd,f"{stage}0"]]
        expected = (0,0)
    keys = trials.buttons(steps,save=save)
    d = retro.play(save+990,keys,[save-1],raw=v.ext.raw,seed=src,edits={940:enter(n,*entry,flags)})
    trials.expect(d["ram"][save-1],n,0,x,y)
    page = media.only(src,d["save"],1)
    require(media.select(d["save"])[1]==page,"Missing native save")
    body = media.inspect(page,1)
    data = visits.revise(src,lambda buf:buf.__setitem__(slice(None),body))
    # Reboot the sealed packet without any memory edits. Check the actual
    # actor list on Continue, which comes from the saved snapshot.
    keys = trials.buttons("920a "+TO_CHARL if bedside else "920a")
    marks = [900,990,1040,1350,1460] if bedside else [900,990]
    cold = retro.play(max(1060,marks[-1]),keys,marks,[900],raw=v.ext.raw,seed=data)
    w = cold["ram"][900]
    trials.expect(w,n,0,x,y)
    actors = tuple(w[p+58] for p in range(0xd9da,0xdc1a,64) if w[p])
    after = cold["ram"][990]
    require(actors==pics and cold["save"]==data and
            (bool(after[0x76]),word(after,0xd51b))==expected,f"Bad native restore {key} {actors}")
    if n==769:
        require(w[0xf4c4]&1 and w[0xf4c5]&15==stage,f"Missing Pidona history on {key}")
    if bedside:
        require(w[0xd9a9]==1 and after[0xf4c5]&15==stage,"Wrong bedside facing or stage")
        trials.expect(cold["ram"][1040],n,0,14,12)
        trials.expect(cold["ram"][1350],n,0,*CHARL)
        last = cold["ram"][1460]
        require(last[0x76] and word(last,0xd51b)==0x55e,"Charl unreachable after Muse")
    screen(cold,900,home/f"{key}.png")
    return key,starts.Start(n,x,y,0),data,expected


def deliver(home,report,result,v):
    require(not result["errors"] and len(result["results"]["orders"])==192,"Incomplete story checks")
    with ThreadPoolExecutor(max_workers=3) as pool:
        extra = list(pool.map(lambda row:native(v,home,row),ROOMS))
    packets = {key:data for key,_,data,_ in extra}
    report["details"]["dream_roster"] = quest_checks.dream_roster(v,home,packets)
    report["details"]["dream_reentry"] = quest_checks.dream_reentry(v,home,packets["charl-return"])
    folder,boots,ports = aftermath_guide.bundle(v,extra)
    report.update(folder=str(folder),boots=boots,ports=ports,
                  review_rooms=ROOMS,replays=len(result["replays"]),checks=len(result["results"]))
    (home/"report.json").write_text(json.dumps(report,indent=2,default=int)+"\n")
    from .quest_page import write
    write(home,report)
    print("Private review",home/"index.html",flush=True)
    print("Choose Continue and slot 1 in",folder,flush=True)
