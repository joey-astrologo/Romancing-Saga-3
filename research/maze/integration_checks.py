"""Controller and comparison checks for the private 8H3d build."""
from dataclasses import replace
from pathlib import Path

from enhanced.tests import retro
from enhanced.tests.availability import count
from research import require
from . import (closures, compatibility, integration, journey, second_checks, starts, summit_checks,
               summit_trace, third_checks, trials, visits)
from .field import media,probe
from .trials import expect,word


def control(v,index,baseline):
    """Ignore the Maze. Compare the normal opening and committed battery."""
    actor = media.ACTORS[index]
    current,new = media.start(index,raw=v.ext.raw)
    original,stock = media.start(index,raw=v.ext.stock)
    require(compatibility.status(current)==compatibility.status(original) and
            third_checks.party(current)==third_checks.party(original),"Opening changed")
    def packet(data):
        return media.inspect(media.page(data,0),0)
    b,old = packet(new),packet(stock)
    require(b[2:4]==bytes((actor,integration.PORTRAITS[actor])) and
            b[248:256].hex()==v.vm.names[actor],"Captain mismatch")
    changes = [i for i,(a,c) in enumerate(zip(b,old)) if a!=c]
    # The moving court NPCs in Mikhail's initial room can be at a different
    # point in their walk. Check the exact earlier Maze build in that case.
    if changes:
        require(actor==5 and all(i<2 or starts.ACTORS+24<=i<starts.ACTORS+120 for i in changes)
                and media.start(index,raw=baseline)[1]==new,"Unexpected original save difference")
    for rom in (v.ext.stock,v.ext.raw):
        run = retro.play(920,media.load_keys(0),[900],seed=stock,raw=rom)
        w = run["ram"][900]
        require(run["save"]==stock and compatibility.status(w)[:4]==compatibility.status(current)[:4]
                and not w[0xf505] and third_checks.party(w)==third_checks.party(current),
                "Ordinary save did not continue")
    return dict(lead=actor,room=word(current,0xd0a7),original=probe.sha(stock),
                integrated=probe.sha(new),changed_body_offsets=changes)


def retry(v,i):
    key = ["loss","khalid-member","taotie-loss","wanderlust-loss","zahhak-loss","yama-loss"][i]
    start = replace(v.starts[key],strong=False)
    group,hp = journey.BOSSES[i]
    enemy = [252,91,43,219,169,12][i]
    item = [None,246,247,248,242,249][i]
    times = list(range(900,15100,50))
    rows = v.play("retry-"+str(group),start,"920a 1050:15100:7a",times)
    def boss(t):
        w = rows[t]
        return w[0x1306]==group and word(w,0x2000)==32768+enemy and word(w,0x2014)==hp
    first = next(t for t in times if boss(t))
    lost = next(t for t in times if t>first and word(rows[t],0xd0a7)==0)
    restored = next(t for t in times if t>lost and word(rows[t],0xd0a7)==start.number)
    second = next(t for t in times if t>restored and boss(t))
    for t in (restored,second):
        w = rows[t]
        require(w[0xf505]==start.flags and not w[0xf4f3]&48 and (not item or not count(w,item)),
                "Defeat awarded credit")
    for t in (first,second):
        v.boss(rows[t],enemy,hp)
    return dict(group=group,health=hp,first=first,reset=lost,continued=restored,retry=second)


def gates(v):
    """Bridge native post-victory flag replays to cold relay conversations."""
    matrix = closures.check(v.ext.raw)
    require(len(matrix)==192,"Missing victory orders")
    distinct = {}
    for row in matrix:
        for i,s in enumerate(row["states"]):
            distinct.setdefault((i,*s[:5]),s)
    # Replay all counts with real earned packed values, including both
    # pre-first-win values. The full 16-value counter sweep is independent.
    sample = [matrix[0]["states"][0],*next(x for x in matrix if x["early"]==1)["states"]]
    for i,s in enumerate(sample):
        def pack(b):
            b[0x231:0x234] = bytes((s[0]*16+s[1],s[2]*16+s[3],s[5]))
        seed = visits.revise(starts.seed(v.julian,v.starts["seal-low"]),pack)
        steps = third_checks.HOME if s[-1] else second_checks.SEAL
        key = "earned-"+str(i)
        r = v.play(key,seed,steps,[980,1900,2800],save=1950)
        v.block(r[980],"cleared" if s[-1] else "closed")
        for w in (r[1900],v.reload(key,896,191,(32,26))):
            expect(w,896,191,32,26)
            require(w[0xf4ae:0xf4b1]==bytes((s[0]*16+s[1],s[2]*16+s[3],s[5])) and
                    third_checks.progress(w)==(0,0),"Damaged Gate values or bypass")
    return dict(orders=len(set(tuple(x["order"]) for x in matrix)),runs=len(matrix),
                distinct=len(distinct),cold=sample,allowed=third_checks.gates(v))


def relays(v):
    cases = [
        ("relay",63,"910up 1120a 1240down 1340a",(902,13,77)),
        ("seal-open",191,third_checks.HOME,(906,46,21)),
        ("point3-seal",191,third_checks.HOME,(912,112,30)),
        ("point4-seal",191,third_checks.HOME,(917,32,60)),
    ]
    checked = {}
    for key,flags,steps,dest in cases:
        label = "leave-"+key
        w = v.play(label,key,steps,[1930,2800],save=1980)[1930]
        expect(w,896,flags,32,26)
        loaded = v.reload(label,896,flags,(32,26))
        require(w[0xf4eb:0xf508]==loaded[0xf4eb:0xf508],"Lost checkpoint")
        w = v.play("resume-"+key,v.saves[label],"910:936:1up 1130:1740:55a",[1900],slot=1)[1900]
        expect(w,dest[0],flags,*dest[1:])
        checked[key] = list(dest)
    return checked


def tasks(v,story,baseline,pages):
    from . import integration_audit as audit
    jobs = [
        ("journey",journey.walk,(v,story.routes,pages)),
        ("gates",gates,(v,)),
        ("anna",v.anna,()),
        ("optional",optional,(v,)),
        ("world",v.world,()),
        ("relays",relays,(v,)),
        ("stockBattle",opening_battle,(v,baseline)),
        ("savings",audit.storage,(v.ext,v.vm)),
        ("old-cues",audit.observe,(v,"yama-sarah",baseline.raw)),
    ]
    jobs.extend(("cues-"+key,audit.observe,(v,key)) for key in audit.PROBES)
    jobs.extend(("retry-"+str(i),retry,(v,i)) for i in range(6))
    jobs.extend(("ordinary-"+str(i),control,(v,i,baseline.raw)) for i in range(8))
    jobs.extend((key,summit_checks.victory,(v,key,pages,i)) for i,key in enumerate(integration.KEYS))
    return jobs


def opening_battle(v,baseline):
    """Check the same first fight and isolate the later roaming contact."""
    from . import field,walktest
    names = ("g1d-normal","summit-control","g1d-trial")
    original,previous,current = [field.battle(rom,key,detail=True)
                                for rom,key in zip((v.ext.stock,baseline.raw,v.ext.raw),names)]
    states,frames,hits,party = current
    # All three return to the forest at 16200. With the pad idle on
    # directions another roaming enemy then makes contact at different times.
    def common(run):
        return ([s for s in run[0] if int(s[0])<=16400],
                [s for s in run[2] if int(s[0])<=16400],run[3][:74])
    shared = common(current)
    require(shared==common(original) and len(shared[1])==16 and
            shared[0][-1][1:3]==["FF00B1","250"],"Opening battle mismatch")
    require(states==previous[0] and current[2:]==previous[2:] and states[-1]==original[0][-1],
            "Later contact changed since 8H3a–c")
    changes = []
    for n,image in frames.items():
        if image!=original[1][n] and n!=18500:
            require(13590<=n<=13614,"Changed forest frame")
            changes.append(walktest.changes(names[0],names[2],n,(152,130,190,171)))
    def contact(run):
        return next(int(s[0]) for s in run[0] if int(s[0])>16400 and s[1]!="FF00B1")
    return dict(common_hits=len(shared[1]),samples=len(states),party=len(party),hits=len(hits),
                first_difference=changes,later_contact=[contact(r) for r in (original,previous,current)],
                original_hits=len(original[2]),return_frame=states[-1])


def optional(v):
    """Original Enhanced stays disabled. Ignoring the extra topic is harmless."""
    result = {}
    for key in ("anna-before","anna"):
        seed = starts.seed(v.julian,v.starts[key])
        for label,rom in (("enhanced",v.ext.stock),("maze",v.ext.raw)):
            extra = key=="anna" and label=="maze"
            run = retro.play(1500,trials.buttons(trials.TOPICS+" 1380a"),[1340,1470],seed=seed,raw=rom)
            menu,answer = run["ram"][1340],run["ram"][1470]
            require(word(menu,0xd51b)==(0xd00 if extra else 0x985) and menu[0xd3c1]==6+extra
                    and word(answer,0xd51b)==0x989 and not answer[0xf505] and run["save"]==seed,
                    "Original Anna topic or discovery changed")
            result[label+"-"+key] = [word(menu,0xd51b),menu[0xd3c1],word(answer,0xd51b)]
    return result
