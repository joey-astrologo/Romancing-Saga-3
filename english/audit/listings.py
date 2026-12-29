"""Join the English WLA listings to their actual installed file locations."""
from collections import Counter,defaultdict

from tools.build import toolchain
from tools.cartridge import require,sha
from tools.flow import Instruction
from tools.opcodes import OPS
from english.assembler import compile_unit
from english.build import ROOT,OUT,read,encoded
from english.layout import address,physical
from english.native import MODULES
from english.relocations import assembly

GROUPS=("modules","hooks","legacy","inline","operand","render","dispatch")


def collect(ledger,rom):
    owners={p:(z,src)for p,z,_,k,src,_ in ledger if k=="assembly"}
    units=[(f,r)for f in GROUPS for r in read(ROOT/f"translation/{f}.json")]
    assembly([r for f,r in units])
    units.append(("core",dict(file="english/asm/selector.asm",define=["AlignMiss=1"],
                                placements=[[0x3a58e0,0,55]])))
    tools=toolchain()
    spans={}
    refs=defaultdict(list)
    files={}
    for group,unit in units:
        name=unit['file']
        source=(MODULES if group!="core" else ROOT)/name
        flags=[v for f in unit["define"] for v in ("-D",f)]
        code,meta=compile_unit(source,flags,tools,OUT/"objects")
        lines=source.read_text().splitlines()
        entry=files.setdefault(name,dict(source=sha(source.read_bytes()),groups={},variants=[],uses=[]))
        entry["variants"].append(meta["sha256"])
        for p,offset,n in unit["placements"]:
            if owners.get(p)!=(p+n,name):
                continue
            require(p not in spans and rom[p:p+n]==code[offset:offset+n],"Listing mismatch "+name)
            spans[p]=(p+n,name)
            entry["groups"][group]=entry["groups"].get(group,0)+n
            entry["uses"].append([p,n,len(entry["variants"])-1,offset])
            for addr,line,length in meta["lines"]:
                at=addr-meta["origin"]
                if at<offset+n and at+length>offset:
                    q=p+at-offset
                    refs[q].append((length,name,line,lines[line-1].strip(),max(p,q),min(p+n,q+length)))
    require(spans==owners,"Missing placement")
    return files,refs


def instructions(refs,rom):
    heads={}
    unusual=[]
    for p,records in refs.items():
        for n,name,line,text,a,z in records:
            text=text.split(":")[-1].strip() if ":"in text.split(";")[0] else text
            if text.startswith('.') or not text:
                continue
            op,_,mode=OPS[rom[p]].partition(" ")
            if op!=text.split()[0].split('.')[0].lower():
                if a==p:
                    unusual.append((hex(p),op,name,line,text[:35]))
                continue
            if a==p:
                heads[p]=Instruction(address(p),op,mode,n,int.from_bytes(rom[p+1:p+n],"little"))
    require(not unusual,"Unexpected assembler listing "+str(unusual[:3]))
    # Purslane moved the next test into the operand of Rosehip's REP.
    # The path before it ends in a JMP. No actual entry at C2CA.
    require(rom[0x68c2c7:0x68c2cc]==bytes.fromhex("4c 1c 86 c2 af"),"Oleander overlap")
    del heads[0x68c2ca]
    return heads


def transfer(i):
    return i.mode in ("rel","far") or (i.op in ("jmp","jsr","jml","jsl") and i.mode in ("abs","long"))


def widths(heads):
    """Check all known M transitions to the next width-sensitive operand.

    Stop at an unreviewed instruction, a call or a status restore. Starting
    from each known width makes this independent of entry reachability.
    """
    edges=[]
    for pos,i in heads.items():
        if i.mode=="m":
            m=int(i.size==2)
        elif i.op in ("sep","rep") and i.value&32:
            m=int(i.op=="sep")
        else:
            continue
        pending=[pos+i.size]
        seen=set()
        while pending:
            p=pending.pop()
            if p in seen or p not in heads:
                continue
            seen.add(p)
            t=heads[p]
            if t.mode=="m":
                require(t.size==3-m,f"Accumulator width {i.pc:06X} to {t.pc:06X}")
                edges.append([pos,p,m])
                continue
            if t.op in ("rtl","rts","jsl","jsr","plp","rti","xce") or t.op in ("rep","sep") and t.value&32:
                continue
            if transfer(t):
                pending.append(physical(t.target))
            if t.op not in ("jmp","jml","bra","brl"):
                pending.append(p+t.size)
    return sorted(edges)


def boundaries(heads,refs,rom,ledger):
    from bisect import bisect_right
    starts=[r[0]for r in ledger]
    covered=set()
    split=[]
    for p,i in sorted(heads.items()):
        for b in range(p,p+i.size):
            require(b not in covered,f"Overlapping listings {b:06X}")
            covered.add(b)
        if not any(a==p and z==p+i.size for *_,a,z in refs[p]):
            split.append([p,i.size,refs[p][0][1]])
    # Old code after Sycamore's unconditional jump and Saffron's
    # replaced D300 entry. Neither branch is on today's input path.
    require(rom[0x542432:0x542436]==bytes.fromhex("5c 40 6a 55") and
            rom[0x5ea16f:0x5ea173]==bytes.fromhex("5c 20 62 ed"),"Former callers")
    residual={(0x54243a,0x542435),(0x5ed303,0x5ed354)}
    direct=[]
    for p,i in sorted(heads.items()):
        if not transfer(i):
            continue
        t=physical(i.target)
        require(t not in (0x68c2ca,0x5ed300,0x542436),"Transfer to superseded code")
        require(t not in covered or t in heads or (p,t)in residual,f"Non-boundary {p:06X} -> {t:06X}")
        owner=ledger[bisect_right(starts,t)-1][3]
        if t in heads:
            kind="listing"
        elif (p,t)in residual:
            kind="former"
        elif t==0x6c737b:
            # Macro LDA split over two trade_money placements and WLA
            # emits only the suffix in the second listing.
            require(rom[t:t+4]==bytes.fromhex("bf 20 77 6c"),"Money macro")
            kind="macro"
        else:
            require(owner in ("shared","replica","relocated","names") or t==0x662c20,
                    f"Unexpected target {t:06X}")
            kind=owner
        direct.append([p,t,kind])
    return split,direct


def audit():
    target=OUT/"english"
    rom=(target/"rs3.sfc").read_bytes()
    manifest=read(target/"manifest.json")
    require(sha(rom)==manifest["sha256"],"Stale output")
    files,refs=collect(manifest["ledger"],rom)
    heads=instructions(refs,rom)
    split,direct=boundaries(heads,refs,rom,manifest["ledger"])
    chains=widths(heads)
    installed=sum(bool(v["uses"])for v in files.values())
    placements=sum(len(v["uses"])for v in files.values())
    size=sum(sum(v["groups"].values())for v in files.values())
    counts=dict(installed=installed,placements=placements,assembly=size,heads=len(heads),
                split=len(split),widths=len(chains),transfers=Counter(t for p,q,t in direct))
    require((installed,placements,size)==(392,2135,96179),"Review assembly population")
    report=dict(english=sha(rom),counts=counts,files=files,widths=chains,split=split,direct=direct)
    (OUT/"listings.json").write_bytes(encoded(report))
    print("WLA listing reconciliation",counts)


if __name__=="__main__":
    audit()
