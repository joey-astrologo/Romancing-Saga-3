"""Assertions on the private candidate, diagnostic calls and controller-only runs."""
from research import require
from . import checks, trials
from .checks import Packet, trace

ORDER = 0x1588
PARTNERS = {0x153d,0x156a,0x1579}
OTHERS = {0x154c,0x155b}
MENU = 0x0304515f


def matrix(lines, eligible):
    e = trace(lines,"matrix",1240)
    moves = (0x23,0x45,0x4b,0x29,0x47)
    require(e["alias"]==[(i,move,16 if i<3 else 0x4000,int((i<3)==(j<3)))
                          for i in range(5) for j,move in enumerate(moves)],"Delta learning matrix")
    require(len(eligible)==106 and e["row"]==[(i,128,1,255) if i in eligible else (i,255,0,0)
                                             for i in range(256)],"Enemy eligibility matrix")
    require(e["negative"]==[(205,255,0,0)]*6,"Direction, re-entry, pointer or malformed order")
    return dict(learned_pairs=25,rows=256,eligible=eligible,rejections=6)


def drill(name,lines,*,frames=3670):
    e = trace(lines,name,frames)
    menu,move = (0x021a4b,0x4b) if name=="delta" else (MENU,0x51)
    require(e["menu"]==[(menu,2,1),(menu,1,2)] and e["select"]==[(move,2)] and
            e["fresh"]==[(0,1,0,255,255)]*2 and e["last"]==[(769,5,2,0)],
            f"Cold load, confirmation or second round in {name}")
    actions = e["move"]
    require(actions and actions[0][5:7]==(10000,10000), "Practice HP")
    personal = [p for p,*_ in actions if p<ORDER]
    if name=="delta":
        require([(p,k) for p,k,*_ in actions if p<=ORDER]==[(ORDER,move)] and not e["magic"],
                "Reverse Delta did not execute")
    elif name=="spells":
        require([r[1] for r in actions[:4]]==[205,81,205,81] and
                [r[2] for r in actions[1:4:2]]==[128,129] and
                e["magic"]==[(0x2000,),(0x2080,),(0x2080,),(0x2000,)] and
                all(r[3]==0 and r[7]==930 for r in actions) and len(personal)==2 and
                set(personal)==OTHERS, "Two casters and two group replies")
    else:
        require([r[1] for r in actions[:2]]==[1,1] and not e["magic"] and
                len(personal)==5 and set(personal[:2])==OTHERS and set(personal[2:])==PARTNERS and
                all(p!=ORDER and fp==0 for p,_,_,fp,*_ in actions),"No-spell practice round")
    return dict(order=move, personal=len(personal), hits=[p for p, in e["magic"]], next_fp=1)


def battle(name,lines):
    cfg = trials.SETUPS[name]
    e = trace(lines,name,cfg["frames"])

    def expect(test,detail):
        require(test,f"{name} • {detail}")

    def one(k):
        expect(len(e[k])==1,f"Expected one {k}")
        return e[k][0]

    def packets(k):
        return [Packet(*row) for row in e[k]]

    expect(one("last")[0]==769,"Cold boot")
    fp = cfg["fp"]
    if name in ("reverse","crescent","none","one","short","locked"):
        listing,points = one("menu")
        if name in ("reverse","crescent"):
            expect(listing==(0x021a4b if name=="reverse" else 0x011a),"Three-person unlock")
        elif name=="locked":
            expect(listing==0x02045f,"Unlearned command")
        else:
            expect(listing==(0x020451 if name=="short" else MENU),"Learned command list")
        expect(fp==points and not e["reply"],"Unexpected points or reaction")
        if name=="short":
            # This menu skips the disabled row and accepts Genbu Stance.
            expect(Packet(*one("accepted")).move==4 and Packet(*one("prepared"))[3:5]==(0,fp),
                   "Insufficient casters")
        else:
            expect(not e["accepted"] and not e["prepared"] and not e["ordered"],"Unexpected order")
        return dict(menu=f"{listing:X}",fp=fp,available=name=="reverse")

    remaining = fp if cfg.get("waiver") else fp-2
    expect(e["menu"][0]==(MENU,fp) and Packet(*one("accepted")).move==81 and
           Packet(*one("prepared"))[:5]==(ORDER,81,139,4,remaining),"Activation and wait")
    if cfg.get("waiver"):
        expect(one("learned")== (64,4,fp),"Native cost exception")
    before,armed,done = one("initial"),one("armed"),one("done")
    expect(before[2]==fp and armed[2:]==(remaining,0 if name=="inactive" else 4,255,0,255)
           and done[2]==remaining and done[5:]==(0,255),"FP or deferred state")
    expect(armed[0]==before[0] and all(row[0]==before[0] and row[2]==remaining
           for row in e["reply"]+e["returned"]),"Personal or repeat payment")
    if name=="alone":
        expect(one("result")[0]==0 and not e["reset"],"Final enemy removal")
    else:
        expect(one("reset")== (0,remaining+1,0,255) and len(e["clean"])==2 and
               e["clean"][-1][2:]==(remaining+1,0,255,0,255),"Native turn cleanup")
    actions = packets("action")
    expect(actions[0].move==cfg["enemy"] and all(r.fp==remaining for r in actions),
           "Incoming move or payment")
    responses = [p for p in actions if p.command==ORDER]
    count = 2 if cfg.get("pair") else 1
    hit = name not in ("inactive","recovery","excluded")
    replies = count if hit and name!="alone" else 0
    expect(len(responses)==len(e["reply"])==replies and
           all(p.move==81 and p.flags==5 for p in responses) and not e["returnhit"]
           and not e["roll"],"Extra, missing or recursive counter")
    expect(done[4]==(0 if hit else 255),"Pending response at end of turn")
    if hit:
        targets = list(range(5)) if name in ("sun","freeze","thunder") else list(range(count))
        expect([p.target for p in packets("check") if p.command>ORDER]==targets and
               before[1]==done[1] and not any(p.command>ORDER for p in packets("damage")),
               "Incoming damage or missed target")
        if cfg.get("defeated"):
            expect(one("fallen")== (128,128,0),"Removal before reply")
        sequence = {"first":[128,129],"second":[129,128],"fallen":[129]}.get(name,[128]*replies)
        expect([p.target for p in packets("delayed")]==sequence and
               [p.target for p in responses]==sequence[:replies],"Caster-first group order")
        if "group" in cfg:
            hp = one("targets")
            expect(all(0<v<10000 if i+128 in sequence else v==0 for i,v in enumerate(hp)),
                   "Removed enemy or secondary HP")
        elif replies:
            expect(Packet(*one("endturn")).enemy<10000,"No reply damage")
    elif name!="excluded":
        expect(before[1]!=done[1] and any(p.command>ORDER for p in packets("damage")),
               "Ineligible hit blocked")
    if cfg.get("full"):
        participants = [p.command for p in actions if p.command<ORDER]
        expect(len(participants)==(2 if hit else 5) and set(participants[:2])==OTHERS and
               set(participants[2:])==(set() if hit else PARTNERS),"Caster action recovery")
        raw = one("ordered")[1].to_bytes(18,"big")
        original = [raw[i:i+2] for i in range(0,16,2)]
        sorted_queue = sorted(original,key=lambda b:int.from_bytes(b,"little") in PARTNERS)
        expect(one("queue")[0].to_bytes(18,"big")==b"".join(sorted_queue)+b"\xff\xff",
               "Turn queue membership or priority")
    return dict(fp=[fp,remaining,None if name=="alone" else remaining+1],replies=replies,
                targets=[p.target for p in packets("delayed")],actions=len(actions))


def verify(logs,eligible):
    results = {"matrix":matrix(logs["matrix"],eligible)}
    for name in trials.DRILLS:
        results[name] = drill(name,logs[name])
    for name in trials.SETUPS:
        results[name] = battle(name,logs[name])
    for name in trials.CONTROLS:
        results[name] = checks.check(name,logs[name],mage_ring=name=="fire")
    for key in ("fire-control","fire-bare"):
        results[key] = checks.check("fire",logs[key],mage_ring=key=="fire-control",route=key)
    require(results["fire"]==results["fire-control"],"Changed Enhanced JP cost")
    require(set(logs)==set(results),"Unreviewed case")
    return results
