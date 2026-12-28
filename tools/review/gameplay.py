"""Controller and assisted extensions. Keep these samples separate from 5N."""
from collections import Counter, defaultdict
import json

from .. import growth, routes, special, story, survey
from ..cartridge import fixture, ledger, physical, require, sha
from ..route_coverage import Coverage, samples
from ..special import events, one, path, requests
from . import census, challenges

IDLE = {"mikhail":17600,"monika":14900,"katarina":7800,"khalid":8150}
COUNTERS = ("exact","short","full","conflict","decline")


def specialty(case,rows):
    wrap = case=="wrap"
    entry = one(rows,"preview",0xC59645)
    require(entry[3:6]==((8,8,0) if wrap else (0,0,0)),"Wrong specialty")
    first = one(rows,"preview",0xC59667)
    last = one(rows,"preview",0xC00156)
    end = one(rows,"preview",0)
    stores = [r[2:] for r in events(rows,"store")]
    require(stores==([(0xC5,0x9667,1)] if wrap else [])+[(0xFF,0x6B90,0)] and
            first[5]==last[5]==int(wrap) and end[5]==0,"Off-row write or replacement")
    expected = bytes([2 if wrap else 3])+bytes(8)+bytes([int(wrap),0,0])
    points = bytes([10,10]+([6,6,5,5] if wrap else [9,9,0,0]))
    require(end[4]==8*wrap and end[6]==(0 if wrap else 9) and
            last[7]==end[7]==int.from_bytes(points,"big") and
            last[8]==end[8]+int(wrap)==int.from_bytes(expected,"big")+int(wrap) and
            len(events(rows,"preview",0xC596DE))==6 and requests(rows)==[0x800,0x846],
            "Hero equipment, points or level persistence")
    return dict(stores=stores,points=points.hex(),levels=expected.hex())


def branch(image,pc,target):
    p = physical(pc)
    require(image[p]&31==16 and p+1<len(image),"Expected short conditional branch")
    delta = int.from_bytes(image[p+1:p+2],"little",signed=True)
    after = (pc+2)&65535
    require(pc>>16==target>>16 and target&65535 in (after,(after+delta)&65535)
            and delta!=0,"Impossible or indistinguishable conditional outcome")
    return (target&65535)!=after


def formation(case,rows,pics,image):
    slot = story.HEROES.index(case)
    hero = story.MEMBERS[slot]
    intro = story.INTRO.get(case)
    if intro:
        chain = intro[0]+(story.FOLLOW[case][0] if case in story.FOLLOW else [])
    else:
        chain = story.VILLAGE+([0x84B] if case in ("sarah","thomas") else [])+story.FOREST
    require(requests(rows)==chain,"Chapter fork")
    size = {"katarina":1,"mikhail":2}.get(case,6)
    area = {"katarina":0x25F,"mikhail":0x262}.get(case,0x250)
    steps = [r[2] for r in events(rows,"party") if r[2] not in (1,0xC53000)]
    require(steps==[0xC537DA,0xC53BE9,0xC5579F,0xC53BE9,0xC537DA,0xC58543,
                    0xC20000,0xC2E441,0xC2E5DD,0xC2E9A1,0xC2E9FD,0xC2E9E9,0xC2E85D]+
            ([0xC2E942] if size>1 else [])+[0xC2E5DD,0xC585A8,0xC537DA,0xC53854,0],
            f"{case} gear, formation or return")
    gear = one(rows,"party",0xC5579F)
    begin = events(rows,"party",1)[0]
    final = one(rows,"party",0)
    require(begin[3:7]==final[3:7]==(hero,area,0,size) and gear[8]==int(size>1) and
            gear[13]==0xC5F3C5 and one(rows,"party",0xC20000)[10]==8 and
            all(r[13]==0xFEA032 for r in events(rows,"party",0xC2E5DD)) and
            final[10]==0 and final[13]==0xFF00B1,"Party, selected member or NMI restore")
    entry,leave = events(rows,"bag")
    require(entry[2]==leave[2]==100 and entry[4]>>8&0xFFFFFFFFFFFF==leave[4]>>8&0xFFFFFFFFFFFF,
            "Formation position order or funds changed")
    def contents(v):
        bag = v.to_bytes(64,"big")
        return [(i,n) for i,n in zip(bag[::2],bag[1::2]) if n and i!=255]
    require(contents(entry[3])==contents(leave[3]),"Bag content changed")
    actors = events(rows,"actor")
    require(len(actors)==2*size,"Actor snapshots")
    result = []
    for j,(a,b) in enumerate(zip(actors,actors[size:])):
        x,y = (r[3].to_bytes(128,"big") for r in (a,b))
        require(a[2]==b[2]==j and x[:2]==y[:2] and x[20:30]==y[20:30] and x[37:79]==y[37:79],
                f"{case} actor {j} persistent attributes")
        result.append(y[0])
    require(result[0]==hero and len(set(result))==size and
            (begin[11],final[11])=={1:(31,31),2:(29,29),6:(10,9)}[size],"Formation choice")
    require(set(pics)=={"gear","formation"} and len(pics["gear"])==512*478*3 and
            len(pics["formation"])==256*239*3 and all(len(set(v))>=8 for v in pics.values()),
            "Missing party display")
    hits = set()
    starts = samples(rows)
    for _,_,pc,target in events(rows,"edge"):
        require(pc in starts and target in starts,"Missing branch endpoint")
        hits.add((pc,branch(image,pc,target)))
    require(len(hits)==len(events(rows,"edge"))>=100,"Incomplete branch observations")
    return dict(members=result,formation=final[11],position=final[12],area=area,events=chain,
                gear_member=result[gear[8]],actors=sha(b"".join(a[3].to_bytes(128,"big") for a in actors)),
                bag=contents(leave[3]),edges=sorted(hits))


def counter(case,rows,pics,image):
    path_ids = dict(exact=[0x4F97],short=[0x4DA1],full=[0x4F97,0x4FB0],
                    conflict=[0x4DE9,0x4F1E,0x4F97],decline=[0x4DE9])
    require(rows[0][1:]==("room",7,0,0x25F,100) and
            [r[2]&65535 for r in events(rows,"shop") if r[2]>2]==
            [0x497D,0x4CF8,0x4D85]+path_ids[case]+[0x5039,0x5055,0x3854],"Spell shop path")
    start = one(rows,"shop",1)
    check = one(rows,"shop",0xC54D85)
    end = one(rows,"shop",0)
    spell = image[0x3E9CA6]
    price = int.from_bytes(image[0x3E9CA7:0x3E9CA9],"little")
    require(spell==171 and price==300 and start[3]==price-int(case=="short") and
            check[3:7]==start[3:7] and check[8]==0 and check[9]>>56==spell and
            end[-1]==0xFF00B1 and set(pics)=={"offers"} and len(pics["offers"])==512*478*3,
            "Spell offer, price or exit")
    if case in ("exact","conflict"):
        require(end[3:7]==(0,0x500 if case=="exact" else 0x606,1<<40,0xABFFFFFFFFFFFFFF),
                "Incorrect new school, JP, spell or payment")
    else:
        require(end[3:7]==start[3:7],"Canceled purchase changed player")
    if case in ("conflict","decline"):
        require(start[5:7]==(2<<32,0xB2B3FFFFFFFFFFFF),"Wrong opposing school")
    if case=="full":
        require(255 not in start[6].to_bytes(8,"big"),"Missing full-list condition")
    return dict(wallet=end[3],jp=end[4],schools=end[5],spells=end[6],screens=path_ids[case])


def award(root,out,cart,side,case):
    seed = routes.forest_state(root,out,cart,side)
    src = root/"tests/mesen"
    folder = out/"phase6/award"/case
    folder.mkdir(parents=True,exist_ok=True)
    script = folder/"probe.lua"
    script.write_bytes(b"\n".join((src/(n+".lua")).read_bytes() for n in ("routes","award","growth")))
    trace = survey.capture(cart,script,folder/side,scenario=case,fixture=True,seed=seed,timeout=120)
    rows,_ = routes.read(trace,case,12700)
    require(one(rows,"fixture",1)[3:]==(0x2280,32768,435,0,0) and
            one(rows,"fixture",2)[3:]==(0x2280,1024,407 if case=="school" else 405,0,0),
            "Unexpected actor, action or random cursor")
    data = [r for r in rows if r[1] in ("growth","roll")]
    starts = [i for i,r in enumerate(data) if r[2]==0xC2DBE6]
    stops = [i for i,r in enumerate(data) if r[2]==0xC2DC52]
    results = [growth.award(cart,data[a:b+1]) for a,b in zip(starts,stops)]
    require(len(starts)==len(stops)==5 and [v["id"] for v in results]==[4,0,1,2,3],"Missing award")
    field = events(rows,"party")[-1][2].to_bytes(768,"big")
    for actor in results:
        off = field[::128].index(actor["id"])*128
        for change in actor["gains"]:
            at = off+change["offset"]
            n = 2 if change["offset"]==22 else 1
            require(int.from_bytes(field[at:at+n],"little")==change["new"],"Award transfer")
    jp = case=="jp"
    require(results[0]["gains"]==[dict(offset=29 if jp else 42,old=0,new=1)] and
            bool(events(rows,"fixture",0xC2DD35))==jp and
            results[0]["draws"][-1]["index"]==(423 if jp else 409),"Non-HP award or RNG path")
    return rows,dict(actors=results,party=sha(field))


def court(case,rows):
    initial = 20640-int(case=="below")
    add,approval = special.levy(100,80,10)
    total = initial+add
    for pc,value in ((1,0),(2,initial)):
        require(one(rows,"check",pc)[8:10]==(value,0),"Treasury staging")
    calc = {r[4]:r for r in events(rows,"throne",0xC01BC6)}
    require(calc[0xFC5AB2][6:10]==(100,80,initial,0) and
            calc[0xFC5AEE][6:10]==(approval,80,total&65535,total>>16),"Tax truncation or carry")
    end = one(rows,"check",3)
    spent = 100000*int(total>=100000)
    funds = total-spent
    require((0x961 in requests(rows))==bool(spent) and end[5]==0 and
            end[8:10]==(funds&65535,funds>>16),"Proposal threshold")
    return dict(before=initial,after=total,reserve=funds,events=requests(rows))


def market(rows):
    require(not events(rows,"gauge") and requests(rows)==[0xACB,0xAE2],"Trading assistance")
    path(rows,"trade",0xC4C04E,0xC468A0,0xC474A0,0xC4758D,0xC4762B,0xC47745,
         0xC4761F,0xC4C5BE,0xC4C5BE,0xC42293,0xC4C04E,0xC468A0)
    board = [special.ranking(r) for r in events(rows,"rank")]
    require(board[0]==dict(rank=40,competitors=94,value=1954000) and len(board)==3 and
            board[1]==board[2] and board[2]["competitors"]==95,"Trade revaluation")
    first,last = events(rows,"trade",0xC4C04E)
    old,new = [v[18].to_bytes(96,"big") for v in (first,last)]
    holdings = bytearray(old[:32])
    for firm in (86,105):
        mask = 1 << (firm%8)
        require(holdings[firm//8]&mask,"Missing starting firm")
        holdings[firm//8] ^= mask
    for pc, cash in ((0xC474A0,100000),(0xC4762B,1740600),(0xC47745,1740600)):
        account = one(rows,"trade",pc)[18].to_bytes(96,"big")
        require(account[:32]==holdings and int.from_bytes(account[66:72],"little")==cash,
                f"Holdings or settlement at {pc:06X}")
        if pc==0xC4762B:
            holdings[11] |= 2
    require(first[14:18]==(21,40,1,1) and last[14:18]==(149,board[2]["rank"],1,2) and
            new[:32]==holdings and old[11]&2==0 and (old[32],new[32])==(64,65) and
            one(rows,"trade",0xC474A0)[7:11]==(1,0,89,21),"Acquisition, ownership or calendar")
    cash = int.from_bytes(new[66:72],"little")
    require(cash==board[-1]["value"]-374000 and
            events(rows,"trade",0xC468A0)[-1][9:11]==(86,22),"Revaluation or next firm")
    return dict(board=board,period=last[17],cash=cash,owner=last[14],next_target=86)


def drill(rows,image):
    special.training("start",rows,image)
    points = [(r[0],*r[16:18]) for r in events(rows,"check",0) if r[0]>=8400]
    require(points[0][1:]==(20,30) and points[-1][0]==13800 and
            all(0<c<=a and 0<d<=b for (_,a,b),(_,c,d) in zip(points,points[1:])) and
            points[-1][1]<20 and points[-1][2]<30,"Drill roster evolution")
    return dict(troops=points)


def scaling(rows,image):
    draws = events(rows,"rng")
    require(len(draws)==256 and all(r[2:]==(i&255,i&255,image[0x3AB4EF+(i&255)])
            for i,r in enumerate(draws,1)),"Army random table")
    rolls = events(rows,"scaled")
    require(rolls and len(rolls)%3==0,"Incomplete roll")
    outcomes = []
    for a,b,c in zip(rolls[::3],rolls[1::3],rolls[2::3]):
        limit = image[b[3]-0xC00000]
        require(a[2]==0xC35C4A and b[2]==0xC35C54 and b[3]==a[3]+1 and
                b[5]==(a[5]+1)&255 and b[6]==image[0x3AB4EF+b[5]] and
                a[4]!=1 and b[4]==b[7]==min(a[4],a[4]*a[6]//100) and
                c[2]==(0xC35C58 if b[4]<limit else 0xC35C5C),"Army roll or branch")
        outcomes.append([b[0],b[3],a[5],a[6],a[4],b[4],limit,c[2]])
    return outcomes


def play(root,out,image,side,probe,case):
    if probe=="challenges":
        rows,pics = challenges.replay(root,out,image,side,case)
        if case in ("threshold","below"):
            result = court(case,rows)
        elif case=="trio":
            result = story.ending(case,rows,image)
            result["script"] = story.script(rows,image)
            story.validate_captures("ending",case,rows,pics,result["panels"])
        elif case=="market":
            result = market(rows)
        elif case=="drill":
            result = drill(rows,image)
        elif case=="duel":
            result = special.tournament("draw",rows,image)
            require(pics.keys()=={"bracket"},"Tournament capture")
        else:
            require(case=="machine","Unknown cutscene")
            result = special.instruction("zweig",rows,image)
    elif probe=="award":
        rows,result = award(root,out,image,side,case)
        pics = {}
    else:
        seed = routes.room_state(root,out,image,side) if probe=="counter" else None
        trace = routes.replay(root,out/"phase6",image,side,probe,case,fixture=seed is not None,seed=seed)
        length = {"formation":IDLE.get(case,9800)+1740,"specialty":1620,"counter":8800}[probe]
        rows,pics = routes.read(trace,case,length,hires=True)
        result = (specialty(case,rows) if probe=="specialty" else
                  (counter if probe=="counter" else formation)(case,rows,pics,image))
    return rows,pics,result


def compare_clocks(root,out,carts,results):
    # Compare identical inputs across images *before* comparing independent boots.
    report = {}
    for origin,rom in carts.items():
        seed = routes.room_state(root,out,rom,origin)
        a,b = [challenges.cross(root,out,image,side,seed,origin) for side,image in carts.items()]
        require(a==b and drill(a,rom)==results[origin]["outcome"],"Same-state army replay mismatch")
        report[origin] = dict(seed=sha(seed),rolls=scaling(a,rom),trace=sha(repr(a).encode()))
    a,b = (v["rolls"] for v in report.values())
    delta = next(([u,v] for u,v in zip(a,b) if u[-1]!=v[-1]),None)
    return dict(inputs=report,first_different_branch=delta)


def opportunities(out,spans,coverage,edges):
    from ..reconcile import subsystem
    pc,image = coverage.refs,coverage.image
    prior = {p for _,p,_ in census.observations(out,pc,image)}
    union = prior|coverage.seen.keys()
    added = union-prior
    catalog = census.read(out/"integration/catalog.json")
    unseen = lambda row: census.offset(row["pc"]) not in union
    entries = sorted((r for r in catalog["functions"] if unseen(r)),
                     key=lambda r:(-len(r["sources"]),r["pc"]))
    pending = sorted((r for r in catalog["indirect"] if unseen(r)),
                     key=lambda r:(-r.get("table_targets",0),r["pc"]))
    grouped = defaultdict(Counter)
    readers = {}
    choices = defaultdict(list)
    for span in spans:
        if span.kind!="cpu":
            continue
        label = subsystem(span.source)
        live = []
        for p in range(span.start,span.end):
            if p not in pc:
                continue
            live.append(p in union)
            for group in (label,f"{0xC0+(p>>16):02X}"):
                g = grouped[group]
                g["starts"] += 1
                g["bytes"] += pc[p]
                if p in union:
                    g["hit"] += 1
                    g["hit_bytes"] += pc[p]
                if p in added:
                    g["new"] += 1
                    g["new_bytes"] += pc[p]
            if image[p]&31==16 and p not in edges:
                grouped[label]["conditionals_without_observed_edge"] += 1
        readers[span.name] = any(live)
        if not any(live):
            choices[label].append([len(live),span.name,f"{0xC00000+span.start:06X}"])
    for k,v in choices.items():
        grouped[k]["cold_blocks"] = sorted(v,reverse=True)
    families = census.read(out/"phase6/schemas.json")["families"]
    resources = {k:[v for v in row["readers"] if not readers[v]] for k,row in families.items()}
    resources = dict(sorted(resources.items(),key=lambda item:(-len(item[1]),item[0])))
    def count(starts):
        return dict(starts=len(starts),instruction_bytes=sum(pc[p] for p in starts))
    return dict(earlier=count(prior),added=count(added),union=count(union),
                new_offsets=[f"{p:06X}" for p in sorted(added)],by_group=grouped,
                entries=entries,indirect=pending,cold_readers=resources,
                newly_seen_entries=[r["name"] for r in catalog["functions"] if census.offset(r["pc"]) in added],
                branches=dict(sites=len(edges),both=sum(len(v)==2 for v in edges.values()),
                              outcomes=sum(map(len,edges.values())),
                              single=[f"{p+0xC00000:06X}" for p,v in sorted(edges.items()) if len(v)==1]))


RUNS = [
    ("formation",story.HEROES,"controller"),("specialty",("standard","wrap"),"controller"),
    ("counter",COUNTERS,"assisted room"),("award",("school","jp"),"assisted forest"),
    ("challenges",challenges.CASES,"assisted"),
]


def check(root,out,image):
    folder = out/"phase6/gameplay"
    folder.mkdir(parents=True,exist_ok=True)
    report = folder/"report.json"
    report.unlink(missing_ok=True)
    spans = ledger(root/"analysis/ownership.json")
    coverage = Coverage(out,spans,image)
    carts = dict(original=image,rebuilt=(out/"rs3.sfc").read_bytes())
    require(image==carts["rebuilt"],"Stale match")
    edges = defaultdict(set)
    results,sources = {},defaultdict(set)
    for probe,cases,origin in RUNS:
        for case in cases:
            key = probe+"/"+case
            print(key,flush=True)
            seeded = probe=="challenges" and challenges.CASES[case][-1]
            row = results[key] = dict(origin=origin+(" room" if seeded else ""))
            for side,cart in carts.items():
                rows,pics,result = play(root,out,cart,side,probe,case)
                entry = row[side] = dict(outcome=result,captures={k:sha(v) for k,v in pics.items()},
                                         trace=sha(repr(rows).encode()))
                for pc,taken in result.get("edges",()):
                    edges[physical(pc)].add(taken)
                starts = set()
                if probe!="specialty":
                    entry["coverage"] = coverage.record(key+"/"+side,rows)
                    starts = set(samples(rows))
                    sources[row["origin"]].update(physical(p) for p in starts)
                if side=="original":
                    first,previous = pics,starts
                else:
                    row.update(original_only=sorted(previous-starts),rebuilt_only=sorted(starts-previous))
                    row["pixels"] = story.differences(first,pics)
                    require(not row["pixels"] or (case=="trio" and
                            all(k=="end" or k.startswith(("movie","panel")) for k in row["pixels"])),
                            "Screen mismatch "+key)
                    if case=="drill":
                        row["cross"] = compare_clocks(root,out,carts,row)
                    else:
                        require(result==row["original"]["outcome"],"Outcome changed "+key)
    totals = coverage.save(folder)
    require(totals["pending"]==0,"Unreviewed instruction boundaries")
    analysis = opportunities(out,spans,coverage,edges)
    by_input = {k:coverage.totals(v) for k,v in sources.items()}
    report.write_text(json.dumps(dict(routes=results,totals=totals,by_input=by_input,analysis=analysis),
                                 sort_keys=True,indent=2)+"\n")
    print("PASS",len(results),"paired scenarios",totals,analysis["added"])


if __name__=="__main__":
    check(census.ROOT,census.ROOT/"build",fixture())
