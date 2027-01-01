"""Frame comparisons, actor interactions and quest transitions on private media."""
from concurrent.futures import ThreadPoolExecutor
from itertools import groupby

from enhanced.tests import retro
from enhanced.tests.availability import command
from english.names import CODES
from research import require
from tools.review.cores import pixels
from . import aftermath_checks as story, dialogue, integration, trials, visits
from .quest_review import BEDSIDE, CHARL, enter
from .second_rewards import screen
from .trials import word


def roster_ink(run,frame,names):
    """Compare the foreground of each live row with the English font."""
    require(tuple(run["frames"][str(frame)][:2])==(256,224),"Unexpected field resolution")
    rgb = pixels(run,frame)
    font = dialogue.font()
    for row,name in enumerate(names):
        ink = set()
        pen = 0
        for letter in name:
            ink.update((pen+x,y) for x,y in font.ink[letter])
            pen += font.width[letter]
        # Selected ink pulses from red to white. Exclude the gold border.
        seen = set()
        for y in range(16):
            p = 3*((23+16*row+y)*256+16)
            for x in range(128):
                red,green,blue = rgb[p:p+3]
                if red==31 and green==blue:
                    seen.add((x,y))
                p += 3
        require(seen==ink,f"Dream roster row {row} at {frame} should read {name}")


def dream_roster(v,home,packets):
    # Use the actual exported starts. Follow the second reply instead of
    # the watch-at-home branch exercised by the progression probes.
    full = "920:1340:40a 1360a 1480down 1530a 1600:1780:40a"
    choose = "2060a 2250down 2310a 2500down 2540down 2610a 2770a 2900:5500:40a"
    short = "920a 1040down 1090a 1160:1340:40a"
    names = [integration.LEADS[i] for i in (0,1,2,3,4,6)]
    def play(case,seed,keys,lists,end):
        d = retro.play(end,trials.buttons(keys),sorted(set(lists)|{end}),list(lists),
                       raw=v.ext.raw,seed=seed)
        require(d["save"]==seed,"Dream selection changed SRAM")
        for f,rows in lists.items():
            w = d["ram"][f]
            require(word(w,0xd51b)==(0xb2f if len(rows)==6 else 0xb2e) and w[0x76],
                    "Missing dream party list")
            roster_ink(d,f,rows)
            screen(d,f,home/f"{case}-{f}.png")
        return d["ram"][end]

    lists = {1980:names,2220:names[1:],2450:[names[i] for i in (1,3,4,5)],
             2740:[names[i] for i in (1,3,5)]}
    last = play("dream-party",packets["charl"],full+" "+choose,lists,5300)
    roster = list(last[0xf000:0xf300:128])[:last[0xf319]]
    require(roster==[0,2,4,1,16] and last[0xf4c5]&15==15 and not last[0x76],
            "Dream party selection did not carry through")
    play("dream-return",packets["charl-return"],short,{1540:names},1540)
    custom = "Alix"
    field = bytes(CODES[c] for c in custom.ljust(8))
    renamed = visits.revise(packets["charl"],lambda b:b.__setitem__(slice(248,256),field))
    play("dream-custom",renamed,full,{1980:[custom,*names[1:]]},1980)
    return dict(rows=lists,party=roster,return_frame=1540,custom=custom)


def dream_reentry(v,home,seed):
    """Wait for Charl, walk around the table, leave and immediately return."""
    keys = trials.buttons("920:3800:40a 4930:4965:1right 5000:5180:1down "
                          "5200:5205:1right 5230:5270:1down 5600:5770:1up")
    d = retro.play(6300,keys,[3900,5500,6300],[6300],raw=v.ext.raw,seed=seed)
    r = d["ram"]
    trials.expect(r[3900],769,0,15,14)
    trials.expect(r[5500],3,0,17,51)
    w = r[6300]
    trials.expect(w,769,0,21,32)
    actors = [w[p+58] for p in range(0xd9da,0xdc1a,64) if w[p]]
    require(all(t[0xf4c5]&15==13 and t[0xf4c4]&3==3 for t in r.values())
            and actors==[16,15] and d["save"]==seed,
            "Expected Charl and awake Muse after returning home")
    screen(d,6300,home/"dream-reentry.png")
    return dict(rooms=[word(r[f],0xd0a7) for f in (3900,5500,6300)],
                actors=actors,stage=w[0xf4c5]&15)


def inn(v,baseline,home):
    cases = story.cases(v.vm,v.julian)
    traces = {}
    for key,line,frames,width in (("julian","sleep",(1978,2020),22),("thomas","solo",(1500,1535),32)):
        _,src = cases["dream-"+key]
        photos = list(range(1270,1753)) if key=="julian" else []
        marks = frames+(1080,)
        def replay(raw):
            d = retro.play(max(marks),trials.buttons(story.DREAM),marks,photos+list(frames),raw=raw,seed=src)
            require(d["save"]==src,"Inn wrote SRAM")
            return d
        before,after = replay(baseline.raw),replay(v.ext.raw)
        for f in frames:
            a,w = before["ram"][f],after["ram"][f]
            require(word(w,0xd0a7)==141 and word(w,0xd51b)==0xd00+v.vm.labels[line] and
                    w[0xd5ac]==a[0xd5ac]==width and a[0xd5af] and not w[0xd5af],
                    "Expected fixed narration "+line)
            screen(after,f,home/f"{key}-{f}.png")
        require(after["ram"][1080][0xd5af],"Missing ordinary dialogue tail")
        traces[key] = dict(frames=frames,width=width,tail=0,tape=after["request"])
        if photos:
            # Compare every rendered frame. The old pose caught up at
            # the next 8-pixel boundary. Other poses already refreshed.
            def changed(f):
                return before["video"][f]!=after["video"][f]
            spans = [list(fs) for different,fs in groupby(photos,changed) if different]
            windows = [(s[0],s[-1]) for s in spans]
            require(windows==[(1279,1292),(1328,1343),(1420,1435),(1544,1557),(1636,1651)],
                    f"Unexpected inn animation changes {windows}")
            traces[key]["refresh"] = windows
            for tag,d in (("old",before),("new",after)):
                screen(d,1286,home/f"turn-{tag}.png")
    return traces


def run(v,keys,marks,edits):
    _,src = story.scenario(v.vm,v.julian,"dream")
    d = retro.play(max(marks),trials.buttons(keys),marks,raw=v.ext.raw,seed=src,edits=edits)
    require(d["save"]==src,"Quest wrote a battery")
    return d["ram"]


def actor(v,row):
    x,y,variant,stage,absent,event,final = row
    flags = [[0xf489,f"0{variant}"],[0xf4c5,f"0{stage:x}"],[0xf48a,f"{absent}0"]]
    end = 5680 if final==13 else 2090
    face = "down" if (x,y)==BEDSIDE else "up"
    r = run(v,f"1290{face} 1320a 1490:5700:40a",[1290,1390,end],{940:enter(769,x,y,flags)})
    w = r[end]
    require(word(r[1390],0xd51b)==event and w[0xf4c5]&15==final and not w[0x76]
            and word(w,0xd0a7)==769,"Wrong Pidona interaction")
    if absent:
        require(r[1290][0xda14]==158 and not r[1390][0x76],"Moved Muse slot")
    return dict(position=[x,y],variant=variant,stage=stage,absent=absent,event=event,final=final)


def exit_room(v,i):
    room,exit_id = 448+i//2,i%2
    r = run(v,"",[1290,1710],{940:enter(room,38,44,[[0xf4bd,"30"]]),1350:command(16,exit_id)})
    trials.expect(r[1290],room,0,38,44)
    destination,x,y = ((458,16,34),(457,60,20))[exit_id]
    trials.expect(r[1710],destination,0,x,y)
    return [room,exit_id,destination,x,y]


def butterfly(v,row):
    color,streak,expected,room = row
    flags = [[0xf4af,f"{color}0"],[0xf4c0,f"0{streak:x}"],[0xf473,"20"],[0xf4c8,"00"]]
    w = run(v,"",[1750],{940:enter(333,42,22,[]),1300:command(6,185)+flags})[1750]
    require(word(w,0xd0a7)==room and w[0xf4c0]&15==expected and
            w[0xf473]==(0x60 if room==345 else 0x20),"Butterfly progress")
    return dict(color=color,before=streak,after=expected,room=room)


def ticket(v,paid):
    # Discover Fairyville and place the show in town 2. From the booth
    # through the world map, village and vine, use only controller input.
    flags = [[0xf4c0,"00"],[0xf4af,"00"],[0xf473,"20"],[0xf4c8,"00"],[0xf4b7,"02"]]
    travel = ("1930x 2370x 2840x 3280down 3330down 3380down 3430down 3480down 3620a "
              "4050:4062:1left 4110:4122:1down 4190a 4520:4540:1down ")
    keys = ("1290up 1320a 1490a 1550a " if paid else "")+travel
    # Reposition in the same jungle room without setting a color,
    # streak or discovery bit. Walk into the butterfly trigger normally.
    setup = {940:enter(499,32,51,flags),4830:enter(333,42,36,[])}
    r = run(v,keys+"5230:5290:1down",[1870,2350,2800,3190,4490,4800,5180,5550],setup)
    require([trials.compatibility.status(r[t])[0] for t in (2800,3190)]==[0xc33586,0xc51d85],
            "Missing regional map or atlas")
    path = [word(w,0xd0a7) for w in r.values()]
    require(path==[499,535,535,535,553,333,333,345 if paid else 332] and
            all(word(w,0xf31a)==100-10*paid and w[0xf4c0]&15==15*paid for w in r.values())
            and r[5180][0xf473]==32 and r[5550][0xf473]==32+64*paid
            and word(r[5550],0xd51b)==0x6b8,"Unexpected fortress reveal")
    return dict(paid=paid,rooms=path,streak=15*paid,position_fixture=4830,visible=paid)


def check(v,baseline,home):
    rows = [(*BEDSIDE,3,9,1,0xd00+v.vm.labels["end"],9),(7,16,3,9,0,0x557,9),
            (*BEDSIDE,2,8,0,0x55d,8),(*CHARL,3,9,0,0x55e,13),(*CHARL,3,10,0,0x55f,13)]
    colors = [(1,0,1,333),(2,1,2,333),(1,2,3,333),(3,2,0,333),(1,3,4,345)]
    with ThreadPoolExecutor(max_workers=3) as workers:
        def check_all(fn,cases):
            return list(workers.map(lambda row:fn(v,row),cases))
        return dict(inn=inn(v,baseline,home),interactions=check_all(actor,rows),
                    exits=check_all(exit_room,range(4)),colors=check_all(butterfly,colors),
                    travel=check_all(ticket,(False,True)))
