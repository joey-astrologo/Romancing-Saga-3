"""Image isolation, Mesen cue and timing probes, and offline storage estimates."""
from collections import defaultdict
from contextlib import closing
from pathlib import Path
import sqlite3
import zlib

from research import PRIVATE,checked,require
from . import field,footprint,phrases,starts,summit_checks,third_checks,trials
from .field import probe

CONTROL = "fe85ec280c562d5a83e99125da490bc955df18ed2bd96fddba553c054f0593d3"
# Each capture ends before the next scripted section or in the returned field.
PROBES = {
    "floor5-arts":(2750,third_checks.TALK,[169]),
    "tatyana-away":(4020,third_checks.TALK,[90,90,8,169]),
    "boy-open":(4900,third_checks.OPEN,[169,84,84,84,84,169]),
    "boy-away":(4200,third_checks.TALK,[84,84,169,139,169,71]),
    "woods-away":(4150,third_checks.TALK,[169,169,71]),
    "yama-sarah":(26600,summit_checks.ATTACK,[169,169,169]),
}


def compare(previous,baseline,story,ext):
    require(probe.sha(baseline.raw)==CONTROL,"8H3a–c changed")
    before,after = previous.vm,story.vm
    addr = before.library.addresses[before.labels["eclipse"]]
    body = before.blocks["eclipse"]
    expected = body.replace(bytes((30,84,43,45)),bytes((43,1,43,44))).replace(
                            bytes((30,84,43,30)),bytes((43,1,43,29)))
    require(before.labels==after.labels and before.library.addresses==after.library.addresses and
            body.count(bytes((30,84)))==3 and after.blocks["eclipse"]==expected and
            baseline.raw[addr:addr+len(body)]==body,"Unexpected memory change")
    allowed = set(range(0xffdc,0xffe0))|set(range(0x40ffdc,0x40ffe0))
    changed = {i for i,(a,b) in enumerate(zip(baseline.raw,ext.raw)) if a!=b}
    require(len(ext.raw)==len(baseline.raw) and changed-allowed==
            {addr+i for i,(x,y) in enumerate(zip(body,expected)) if x!=y} and
            len(changed-allowed)==9,"Other changes to summit image")
    db = checked(PRIVATE/"reference/work/rs3.sqlite")
    with closing(sqlite3.connect(db.resolve().as_uri()+"?mode=ro&immutable=1",uri=True)) as conn:
        cues = {n:s for n,s in conn.execute(
            "SELECT line,command FROM events WHERE line BETWEEN 20550 AND 25533 AND command LIKE 'se %'")}
    require([n for n,s in sorted(cues.items()) if s=="se E_221"]==[25350,25391,25417]
            and all(cues[n]=="se E_084" for n in (24848,24869,24876,24898)),"Cue anchors")
    return dict(body=addr,changed=sorted(changed),reference=cues)


def observe(v,key,baseline=None):
    old = baseline is not None
    end,steps,expected = PROBES[key]
    if old:
        expected = [169,169,84,84,84,169]
    data = starts.seed(v.julian,v.starts[key])
    tag = "observe-"+key+("-old" if old else "")
    body = Path(__file__).with_name("integration.lua").read_text()
    rows,after = probe.run(tag,end,trials.buttons(steps),body=body,raw=baseline if old else v.ext.raw,
                           seed=data,observe="monitor(n)",finish="report()",refresh=field.COLD)
    def values(label):
        return [(int(t),*(int(s,16) for s in args)) for name,t,*args in rows if name==label]
    cues = values("cue")
    require(data==after and [r[-1] for r in cues]==expected,"Cue mismatch "+tag)
    interrupts = values("irq")
    limits = values("limit")
    (_,frames,over,time,area,flags,busy), = values("totals")
    if key=="yama-sarah":
        require((area,flags&48,busy)==(917,32,0),"Incomplete Sarah route")
    require(interrupts and all(225<=r[3]<262 for r in interrupts),"Late field interrupt")
    require(all(r[2]!=0xff00b1 for r in limits),"Field sprite limit")
    clocks = sorted(r[2] for r in interrupts)
    return dict(cues=cues,frames=frames,interrupts=len(clocks),median=clocks[len(clocks)//2],
                peak=clocks[-1],last_line=max(r[3] for r in interrupts),range_over=over,
                time_over=time,limits=limits)


def storage(ext,vm):
    # Some records contain zero operands. The existing dictionary uses zero
    # terminators, so test only complete compatible bodies, with no new format.
    unique = sorted(set(vm.library.entries))
    plain = [b for b in unique if len(b)>16 and 0 not in b]
    dictionary,encoded = phrases.train(plain)
    for data,stream in zip(plain,encoded):
        require(phrases.decode(dictionary,stream,len(data))==data,"Bad phrase expansion")
    native = phrases.native(ext.stock,dictionary,encoded,plain)
    sizes = {b:len(z) for b,z in zip(plain,encoded)}
    extra = [len(dictionary),native["reader"],2*len(plain),256]
    aliases = {}
    for data in sorted(unique,key=lambda b:(-len(b),b)):
        aliases[data] = 0 if any(n and data in other for other,n in aliases.items()) else len(data)
    # The page and plane streams already have native encodings. Benchmark
    # each independently so no estimate relies on decoding an entire map pack.
    streams = defaultdict(lambda:dict(stored=0,host_only=0,streams=0))
    for label,parts in ext.parts.items():
        blob = b"".join(ext.raw[p.address:p.address+p.size] for p in parts)
        z = zlib.compress(blob,9)
        require(zlib.decompress(z)==blob,"Host round trip")
        totals = streams[label.split()[1]]
        totals["stored"] += len(blob)
        totals["host_only"] += min(len(blob),len(z)+2)
        totals["streams"] += 1
    space = footprint.describe(ext)
    require(all(row["stored"]==space["items"][name] for name,row in streams.items()),"Stream ledger")
    return dict(available=space["available"],largest=space["largest"],streams=dict(streams),
                packed_bodies=len(plain),native=native,table=len(dictionary),
                phrases=phrases.capacity(ext,sizes,extra),alias_count=sum(not n for n in aliases.values()),
                alias_bytes=sum(len(b) for b,n in aliases.items() if not n),
                aliases=phrases.capacity(ext,aliases,[]))
