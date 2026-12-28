"""Link symbol uses to encoded operands and first-entry register samples.

Effective addresses here are *sampled*, not an exhaustive set. For
indirection, locate only the pointer storage, never invent a pointee.
"""
from collections import Counter, defaultdict
import json
import re

from .. import persistence
from ..cartridge import BASE, fixture, require
from ..resources.discovery import INDIRECT
from . import census, snapshots

TOKEN = re.compile(r"\b[A-Za-z_]\w*")
DEFINITION = re.compile(r"^\.DEFINE\s+(\w+)\s+\$([0-9A-Fa-f]+)\b")
WIDTHS = dict(u8=1,u16=2,u48=6,ptr16=2,ptr24=3,bank=1,fraction=1,pair=2)
TYPES = set(WIDTHS)|{"bits","id","array","buffer"}
INDEX_WIDTH = {"stx","sty","ldx","ldy","cpx","cpy"}
TRANSITIONS = {"tcd","pld","phd","tdc","plb","phb","mvn","mvp"}


def definitions(path):
    result = {}
    for number,line in enumerate(path.read_text().splitlines(),1):
        match = DEFINITION.match(line)
        if match:
            name = match[1]
            require(name not in result, "Duplicate "+name)
            result[name] = dict(line=number,value=match[2],uses=[],locations=[],groups=[])
    return result


def location(addr):
    """Normalize only proven WRAM, I/O and Japanese cartridge SRAM windows."""
    addr &= 0xFFFFFF
    bank,word = divmod(addr,65536)
    if bank in (126,127):
        return "WRAM",addr
    if bank & 0x7F < 0x40:
        if word<0x2000:
            return "WRAM",0x7E0000+word
        if 0x2100<=word<0x2144 or 0x2180<=word<=0x2183 or word in (0x4016,0x4017) or 0x4200<=word<=0x437F:
            return "registers",word
        if bank & 0x7F >= 0x20 and 0x6000<=word<0x8000:
            return "SRAM",0x300000+word
    return "unclassified",addr


def effective(mode, value, sample):
    if mode in INDIRECT or mode in ("dp","dpx"):
        require(not sample["e"], "Review emulation mode direct page wrapping")
        # None of the current pointer readers are preindexed or stack relative.
        require(mode not in ("pre","sry"), "Unsupported pointer")
        return (sample["direct"]+value+(sample["x"] if mode=="dpx" else 0)) & 65535
    require(mode in ("abs","absx","absy","long","longx"), "Unsupported memory mode")
    address = value if mode.startswith("long") else (sample["dbr"]<<16)+value
    return (address+(sample["x"] if mode.endswith("x") else sample["y"] if mode.endswith("y") else 0))&0xFFFFFF


def storage_width(op, mode, flags):
    if mode in INDIRECT:
        return 3 if mode in ("ptr","ptry") else 2
    return 1 if flags & (16 if op in INDEX_WIDTH else 32) else 2


def validate(layouts, aliases, aram):
    documented,regions,overlaps = {},[],[]
    for name,row in layouts.items():
        stride,n = row["stride"],row["count"]
        base = int(row["base"],16)
        driver = row["lifetime"]=="aram"
        space = "ARAM" if driver else location(base)[0]
        end = base+stride*n
        require(type(n) is int and type(stride) is int and n>0 and stride>0 and row["fields"] and
                row["notes"].strip() and row["lifetime"] and
                ((driver and end<=65536) or (space in ("WRAM","SRAM") and location(end-1)[0]==space)),
                "Invalid memory extent "+name)
        for start,stop,other,bus in regions:
            first,last = max(start,base),min(stop,end)
            if first<last and space==bus:
                overlaps.append([other,name,f"{first:06X}",last-first])
        regions.append((base,end,name,space))
        occupied = set()
        for field,(off,width,kind,desc) in row["fields"].items():
            addr = base+off
            cells = set(range(off,off+width))
            require(field not in documented and kind in TYPES and type(off) is int and type(width) is int
                    and cells and off>=0 and off+width<=stride and not occupied&cells and
                    width==WIDTHS.get(kind,width) and len(desc)>8,"Field extent or type "+field)
            occupied.update(cells)
            item = (aram if driver else aliases)[field]
            v = item["value"]
            literal = int(v,16)
            require(item["uses"],"Missing reader or writer for "+field)
            if driver:
                require(literal==addr, "ARAM offset "+field)
            elif len(v)==6:
                require(location(literal)==(space,addr), "Long address "+field)
            elif len(v)==4:
                require(literal==addr&65535,"Word address "+field)
            else:
                require(addr-literal in (0x7E0000,0x7E0300,0x7E0600,0x7E0900,0x7E0A00,0x7E1C00),
                        "Unknown DP context "+field)
            sites = item["locations"]
            if sites:
                require(sites==[f"{addr:06X}"], f"Unexpected mapped base for {field} at {sites}")
            documented[field] = dict(layout=name,base=f"{addr:06X}",context=bool(sites))
    return documented,overlaps


def save_map(runs):
    """Translate a shared offset into every slot position. Preserve duplicate fields."""
    table = defaultdict(list)
    pos = 0xF8
    for a,b,k in runs:
        require(0<=a<b<=3584 and k in (1,2) and not (b-a)%k, "Invalid shared run")
        for i in range(a,b):
            table[f"{0x7EF000+i:06X}"].append([pos, "byte" if k==1 else ("lo","hi")[(i-a)%2]])
            if (i-a)%k==k-1:
                pos+=1
    require(pos==0xAA5 and "7EF30D" not in table and
            {v for v,j in table.items() if len(j)>1}=={f"7EFA{i:02X}" for i in range(0x49,0x5C)},
            "Unexpected persistence overlap")
    return table


def index(root,output,image):
    src = root/"src"
    aliases,hardware,aram = (definitions(src/k) for k in ("wram.asm","hardware.asm","spc/driver.asm"))
    names = {**aliases,**hardware}
    require(len(names)==len(aliases)+len(hardware), "Hardware name collision")
    refs = census.read(output/"resources/references.json")["access"]
    groups = census.read(output/"phase6/source-cpu.json")["modules"]
    pc,sites,changes = {},{},{}
    for path in sorted((output/"code").glob("*.lst")):
        key = "code/"+path.with_suffix(".asm").name
        source = (src/key).read_text().splitlines()
        for p,n,number,line in census.listing(path,image):
            require(line==source[number-1].strip() and p not in pc, f"Stale listing {key}:{number}")
            pc[p] = n
            addr = f"{p+BASE:06X}"
            code = line.partition(";")[0]
            op = code.split()[0].split(".")[0]
            syms = [k for k in TOKEN.findall(code) if k in names]
            group = groups[key]["group"]
            if op in TRANSITIONS:
                changes[addr] = dict(op=op,source=key,line=number,states=set())
            if addr not in refs and not syms:
                continue
            if addr in refs:
                section,action,operation,mode,operand = refs[addr]
                require(op==operation and image[p+1:p+n]==int(operand,16).to_bytes(n-1,"little"),
                        f"Memory operand disagreement at {addr}")
            else:
                section,action,mode,operand = None,"reference",None,None
            sites[addr] = dict(symbols=syms,section=section,action=action,mode=mode,
                               module=key,line=number,locations=set(),widths=set())
            for symbol in syms:
                names[symbol]["uses"].append(addr)
                names[symbol]["groups"].append(group)
    require(set(refs)<=sites.keys(),"Access missing from current listings")
    counts = census.aliases(root,{v["module"] for v in sites.values()})
    require(all(len(r["uses"])==counts[k] for k,r in aliases.items()),"Unindexed WRAM references")
    direct,hardware_sites = defaultdict(set),defaultdict(set)
    for g,p,samples in census.observations(output,pc,image):
        addr = f"{BASE+p:06X}"
        for sample in samples:
            direct[sample["direct"]].add(addr)
            if addr in changes:
                ch = changes[addr]
                value = sample["a"] if ch["op"]=="tcd" else None
                ch["states"].add((sample["direct"],sample["dbr"],value))
            if addr not in refs:
                continue
            _,action,op,mode,operand = refs[addr]
            if action=="copy":
                continue
            site = sites[addr]
            v = int(operand,16)
            where = effective(mode,v,sample)
            space,physical = location(where)
            width = storage_width(op,mode,sample["ps"])
            site["widths"].add(width)
            site["locations"].add((space,f"{physical:06X}"))
            if space=="registers":
                for i in range(width):
                    hardware_sites[f"{physical+i:04X}"].add(addr)
            for sym in site["symbols"]:
                # Resolve the alias base before expression offsets or indexing.
                if sym in aliases:
                    base = effective(mode,int(aliases[sym]["value"],16),dict(sample,x=0,y=0))
                    aliases[sym]["locations"].append(f"{location(base)[1]:06X}")
    for item in sites.values():
        for key in ("locations","widths"):
            item[key]=sorted(item[key])
    for ch in changes.values():
        ch["states"]=sorted(ch["states"])
    for name,r in names.items():
        r["locations"]=sorted(set(r["locations"]))
        r["groups"]=sorted(set(r["groups"]))
        r["roles"]=Counter(sites[k]["action"] for k in r["uses"])
    for path in sorted((src/"spc").glob("*.asm")):
        for number,line in enumerate(path.read_text().splitlines(),1):
            code = line.partition(";")[0].strip()
            if code.startswith("."):
                continue
            for name in TOKEN.findall(code):
                if name in aram:
                    aram[name]["uses"].append([path.name,number])
    return dict(aliases=aliases,hardware=hardware,aram=aram,sites=sites,changes=changes,
                direct={f"{k:04X}":sorted(v) for k,v in direct.items()},
                registers={k:sorted(v) for k,v in hardware_sites.items()})


def check(root,output,image):
    folder = output/"phase6"
    result = index(root,output,image)
    aliases = result["aliases"]
    layouts = census.read(root/"analysis/memory.json")
    fields,overlaps = validate(layouts,aliases,result["aram"])
    shared = save_map(persistence.RUNS)
    counts = dict(aliases=len(aliases),used=sum(bool(v["uses"]) for v in aliases.values()),
                  sampled_bases=sum(bool(v["locations"]) for v in aliases.values()),
                  multiple_bases=sum(len(v["locations"])>1 for v in aliases.values()),
                  fields=len(fields),sampled_fields=sum(r["context"] for r in fields.values()),
                  layouts=len(layouts),arrays=sum(v["count"]>1 for v in layouts.values()),
                  bit_fields=sum(v[2]=="bits" for d in layouts.values() for v in d["fields"].values()),
                  overlaps=len(overlaps),direct_pages=len(result["direct"]),
                  transitions=Counter(v["op"] for v in result["changes"].values()))
    result.update(snapshots=snapshots.verify(image,output),fields=fields,overlaps=overlaps,counts=counts,layouts=layouts,persistent=shared)
    (folder/"memory.json").write_text(json.dumps(result,sort_keys=True)+"\n")
    print("PASS memory",counts)


if __name__=="__main__":
    check(census.ROOT,census.ROOT/"build",fixture())
