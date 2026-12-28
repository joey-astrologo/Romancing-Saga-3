"""Audit native operands and generated directory owners in the pinned images."""
from bisect import bisect_right
from collections import Counter,defaultdict
from pathlib import Path
from struct import unpack_from

from english import layout, native, pools, relocations
from english.assembler import compile_unit
from tools import cartridge, survey
from tools.integration import line
from tools.opcodes import OPS
from . import OUT, ROOT, SOURCE, WINDOWS, inputs, read, require, save, sha

BANKS = {a>>16 for a,b in WINDOWS}
PREVIOUS = OUT.parent/"phase8/banks.json"


def english_lines(image,ledger):
    units = [r for k in ("modules","hooks","legacy","inline","operand","render","dispatch")
             for r in read(Path("translation")/(k+".json"))]
    relocations.assembly(units)
    units.append(dict(file="english/asm/selector.asm",define=["AlignMiss=1"],placements=[
        (a,0,b-a) for a,b,n,*_ in ledger if n=="EventSelector"]))
    tools = read(SOURCE.with_name("manifest.json"))["inputs"]["compiler"]
    parts = {(p,src):b for p,b,n,k,src,_ in ledger if k=="assembly"}
    found,lines = set(),{}
    for unit in units:
        name = unit["file"]
        path = (ROOT if name.startswith("english/") else native.MODULES)/name
        src = path.read_text().splitlines()
        flags = [arg for d in unit["define"] for arg in ("-D",d)]
        data,meta = compile_unit(path,flags,tools,SOURCE.parent.parent/"objects")
        for p,offset,size in unit["placements"]:
            if (p,name) not in parts:
                continue  # superseded inline hook
            require(parts[p,name]==p+size and data[offset:offset+size]==image[p:p+size],
                    "Changed assembly "+name)
            found.add((p,name))
            for pc,i,n in meta["lines"]:
                k = pc-meta["origin"]-offset
                if not (0<=k and k+n<=size):
                    continue
                cmd = src[i-1].strip().lower().split()
                if cmd and cmd[0].split(".")[0]==OPS[image[p+k]].split()[0]:
                    lines[p+k] = n
    require(found==parts.keys(),"Incomplete WLA placements "+str(list(parts.keys()-found)[:3]))
    return lines,len(found)


def touches(address,mode,a,b):
    # Conservative data word and full 16-bit X even for M=1 or X=1.
    return address<b and address+(65535 if mode=="longx" else 0)+1>=a


def scan(image,sites):
    count = Counter()
    interest = defaultdict(list)
    for p,n in sorted(sites.items()):
        ins = line(image,p,n)
        mode,v = ins.mode,ins.value
        count[mode] += 1
        if mode in ("long","longx"):
            require(n==4,"Truncated long operand")
            for a,b in WINDOWS:
                if touches(v,mode,a,b):
                    interest["long"].append([p,v,mode,a])
                if v>>16==a>>16:
                    interest["sameBank"].append([p,v,mode])
        if mode=="move":
            count[ins.op] += 1
            interest["moves"].append([p,v>>8,v&255])
        if ins.op=="plb":
            count["plb"] += 1
            prior = image[p-1]
            origin = "unknown"
            if prior==0x4b:
                origin = "program"
            elif prior==0x48 and image[p-3]==0xa9:
                origin = image[p-2]
            elif prior==0x48 and image[p-4]==0xa9:
                origin = image[p-3]
            interest["db"].append([p,origin])
        if mode in ("m","x","pea") and (v in BANKS or v>>8 in BANKS):
            interest["constants"].append([p,v,ins.op])
        if mode in ("ptr","ptry","pre","post","dpi","sry","table","ind","vector"):
            interest["indirect"].append([p,mode])
        if mode in ("abs","absx","absy","long","longx") and (
                0x420b<=v%65536<=0x420c or 0x4300<=v%65536<=0x437f):
            interest["ioOffsets"].append([p,v,mode])
    return dict(starts=len(sites),counts=count,**interest)


def selectors(image,ledger):
    current = {(p,q) for p,q,n,k,*_ in ledger if k=="event" or n.startswith("Title_")}
    banks = Counter()
    for p in range(0x410000,0x413c00,5):
        pc = int.from_bytes(image[p:p+3],"little")
        end = int.from_bytes(image[p+3:p+5],"little")
        if not pc:
            require(not end,"Malformed inactive selector")
            continue
        a = layout.physical(pc)
        b = (a&~65535)+(end or 65536)
        require((a,b) in current and all(b<=x or a>=y for x,y in WINDOWS),"Unknown selector")
        banks[f"{pc>>16:02X}"] += 1
    require(sum(banks.values())==1269 and all(all(b<=x or a>=y for x,y in WINDOWS)
                for a,b,_ in pools.PLANES),"Marker collision")
    return banks


def marker_bounds(image,ledger,sites):
    """The four preceding-bank long,X sites share a guarded byte load."""
    bounds = {}
    for p,v,mode,bank in sites:
        limit = unpack_from("<H",image,p-11)[0]
        require(mode=="longx" and bank==0x4d0000 and
                image[p-15:p-11]==bytes.fromhex("a5783ac9") and
                image[p-9:p+1]==bytes.fromhex("b00fda4a4a4aaae220bf"),"Review marker index")
        # CMP limit, BCS miss, PHX, LSR x3, TAX, SEP #$20, LDA.l
        end = v+1+((limit-1)>>3)
        require(0<limit and end<=bank and any(a==v and b==end and n.startswith("Marks_")
                for a,b,n,*_ in ledger),"Marker read outside owner")
        bounds[f"{p:06X}"] = [v,limit,end]
    require(len(bounds)==4,"Changed marker sources")
    return bounds


def event_gates(image,ledger):
    """Reconcile the two bank constants and their non-selector paths."""
    require(image[0x5420ab:0x5420b1]==bytes.fromhex("3a38e9005890"),"Missing 4D lower bound")
    require(image[0x6b094f:0x6b0953]==image[0x6b0a7d:0x6b0a81]==bytes.fromhex("a94d857a"),
            "Changed cursor assignment")
    events = {int(n[6:],16):(a,b) for a,b,n,k,*_ in ledger if k=="event" and a>>16==0x4d}
    entries = [unpack_from("<HHH",image,p+4) for p in range(0x6b0980,0x6b09d4,12)]
    shadow = image[0x6b0a30:0x6b0a8b]
    for event in (0x452,0x453):
        i = shadow.index(bytes([0xc9,event%256,event>>8]))
        require(shadow[i+5]==0xa9 and shadow[i+8]==0xa2,"Changed shadow loads")
        entries.append((event,unpack_from("<H",shadow,i+6)[0],unpack_from("<H",shadow,i+9)[0]))
    for event,lo,hi in entries:
        a,b = events[event]
        require(0x4d5800<=a<=0x4d0000+lo<0x4d0000+hi==b,"Cursor outside event")
    require(len(events)==144 and all(a>=0x4d5800 and b<0x4e0000 for a,b in events.values()),
            "Changed story bank")
    return entries


def main():
    stock,image,ledger = inputs()
    previous = read(PREVIOUS)
    spans = cartridge.ledger(Path("analysis/ownership.json"))
    refs,_ = survey.reviewed(Path("build"),spans)
    english,total = english_lines(image,ledger)
    kept = {p:n for p,n in refs.items() if image[p:p+n]==stock[p:p+n]}
    # Probe also the historic starts at modified JP sites, including operand edits.
    changed = {p:n for p,n in refs.items() if p not in kept and image[p]==stock[p]}
    result = {name:scan(image,r) for name,r in
              (("stable",kept),("changed",changed),("linked",english))}
    result["metadata"] = dict(jp=len(refs),placements=total,selectors=selectors(image,ledger),
                              digest=sha(image),ledger=sha(SOURCE.with_name("manifest.json").read_bytes()))
    result["gates"] = event_gates(image,ledger)
    result["bounds"] = marker_bounds(image,ledger,result["linked"]["long"])
    for label in ("stable","changed","linked"):
        group = result[label]
        require((label=="linked" or not group.get("long")) and not group.get("sameBank") and
                not any(BANKS.intersection(r[1:]) for r in group.get("moves",())) and
                not any(v in BANKS for p,v in group.get("db",())),"New bank dependency")
    starts = [r[0] for r in ledger]
    result["ranges"] = {}
    for a,b in WINDOWS:
        key = f"{a:06X}"
        entry = previous["experiments"][key]
        require(entry["seen"]==entry["bases"]==0 and not entry["indexed"] and
                any(x<=a<b<=y for x,y in previous["screened"]),"Screen changed")
        group = Counter()
        for span in spans:
            overlap = min(span.end,b-layout.SIZE)-max(span.start,a-layout.SIZE)
            if overlap>0:
                group[span.kind]+=overlap
        triples,plausible = Counter(),defaultdict(list)
        for p in entry["literals"]:
            pc = int.from_bytes(image[p:p+3],"little")
            require(a<=pc<b,"Literal drift")
            kind = ledger[bisect_right(starts,p)-1][3]
            triples[kind]+=1
            if p and "long" in OPS[image[p-1]]:
                plausible[kind].append(p-1)
        # Include alias enumeration, not just the canonical address.
        for point in (a,b-1):
            aliases = []
            for bank in range(256):
                try:
                    if layout.physical(bank*65536+(point%65536))==point:
                        aliases.append(bank)
                except ValueError:
                    pass
            require(aliases==[a>>16],"Unexpected alias")
        result["ranges"][key] = dict(primary=group,raw=triples,plausible=plausible,
            owner=[r[:5] for r in ledger if r[0]<=a<b<=r[1]],
            bank=Counter(k for p,q,n,k,*_ in ledger if p>>16==a>>16))
    save(OUT/"references.json",result)
    for key in ("stable","changed","linked"):
        g = result[key]
        print(key,g["starts"],g.get("long",[])[:3],len(g.get("indirect",[])),
              [r for r in g.get("moves",[]) if BANKS.intersection(r[1:])],
              [r for r in g.get("db",[]) if r[1] in BANKS])
    print(total,result["metadata"]["selectors"])


if __name__=="__main__":
    main()
