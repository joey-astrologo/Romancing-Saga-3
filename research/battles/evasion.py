"""Private 8I3c. Change just the decision at the caller, never the shared roller."""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from research import require
from tools.cartridge import sha
from . import checks, native, prototype

PARENT = "8e99156c04255a379593b8f4de126cc2c1190ffa25411eb78e5fcdc5c0ad9231"
HOOK, START = 0x2aaca, 0x541380
BEFORE = bytes.fromhex("a03300b1b88544644520d5c0")
CHANCES = (50,47,46,44,42,39,37,34,31,28,25,21,18,15,12,9,6,4,2,1,0)


def link(raw):
    require(sha(raw) == PARENT, "Expected the clean private battle review")
    data, symbols = prototype.compile_asm("evasion")
    def call(name):
        return b"\x22"+(0x540000+symbols[name]).to_bytes(3,"little")
    require(START == 0x540000+symbols["Prepare"] and START+len(data)<=0x541600
            and data.startswith(BEFORE[:9]+b"\x6b"), "Displaced instructions or reserve changed")
    # Original JSR and failure branch still execute in C2.
    hook = call("Prepare")+BEFORE[9:]+call("Decide")+b"\xea"
    return prototype.apply(raw, {HOOK:(BEFORE,hook), START:(bytes(len(data)),data)})


def chances(gap, count):
    value = CHANCES[min(20,max(0,gap+10))]
    return max(0,value-1), value, value*max(0,8-count)//8


# Attacker level, number of earlier sparks, actual byte to draw.
TRIALS = {
    "zero":(2,0,0), "edge":(3,0,0), "outside":(3,0,1), "next":(4,0,1),
    "half":(4,4,1), "even":(12,0,24), "prior":(12,1,21), "round":(12,1,20),
    "last":(22,7,5), "cap":(22,8,0), "overflow":(22,9,0), "wide":(22,0,49),
    "blind":(4,0,0), "sleep":(4,0,0), "guest":(4,0,0), "low":(4,0,0),
    "held":(4,0,0), "packed":(4,0,0), "mastered":(4,0,0),
}
BLOCKED = {"held","packed","mastered","sleep","guest","low"}


def trials(parent, candidate, out):
    seed = native.extended_seed()
    observer = Path(__file__).with_name("evasion.lua").read_text()
    rng = parent[0x17e63c:0x17ea3c]

    def run(case):
        if case in ("spark","stale"):
            logs = []
            for kind,rom in (("before",parent),("after",candidate)):
                name = kind+"-"+case
                log = native.replay(name, rom, seed, out, setup=dict(native.CASES[case],proto=True))
                checks.check(case,log,route=name)
                logs.append(log[:-1])
            require(logs[0]==logs[1], case+" spark changed")
            return case, {"identical":True}
        level,count,draw = TRIALS[case]
        old,base,new = chances(12-level,count)
        pos = rng.index(draw)
        setup = dict(native.SKULL, proto=True, level=level, count=count, roll=pos, gate=case)
        results = []
        for kind,rom,limit in (("before",parent,old),("after",candidate,new)):
            name = kind+"-"+case
            log = native.replay(name,rom,seed,out,setup=setup,extra=observer)
            e = checks.trace(log,name,2400)
            condition = {"sleep":(16,0,255), "blind":(0,128,255),
                         "guest":(0,0,0), "low":(0,1,255)}
            if case in condition:
                require(e["status"]==[condition[case]],name+" eligibility input")
            learned = draw<limit and case not in BLOCKED
            expected = [] if case in BLOCKED else [(base,draw,0 if learned else 255,count,pos+1)]
            require(e["judge"]==expected, f"{name} decision {e['judge']} vs {expected}")
            require(len(e["installed"])==int(learned) and (not learned or
                    e["installed"][0]==(0x2280,248,0x2f32171bf8ffffff)), name+" installed")
            require(e["counter"]==[(count,)] and len(e["menu"])==2, name+" counter or next turn")
            require(bool(e["damage"])==(not learned and case!="held"),name+" damage")
            results.append(learned)
        return case,dict(level=level,count=count,draw=draw,learned=results)

    with ThreadPoolExecutor(3) as pool:
        return dict(pool.map(run,[*TRIALS,"spark","stale"]))
