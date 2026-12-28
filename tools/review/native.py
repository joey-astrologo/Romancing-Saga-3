"""Join historical native questions to listings, evidence, ownership and new probes."""
from bisect import bisect_right
from collections import Counter, defaultdict
import json

from ..cartridge import fixture, require
from .census import BASE, ROOT, listing, observations, offset, read, split
from .edge_cases import field_cases, menu_cases, shops


def addr(p):
    return f"{p+BASE:06X}"


def word(image, p):
    return int.from_bytes(image[p:p+2],"little")


def pointer_review(image, pc, catalog):
    incoming = defaultdict(list)
    for a,op,b in catalog["direct"]:
        p = offset(a)
        if op == "generated":
            require((a,b)==("C43F2B","7E0A0A") and image[p:p+4]==bytes.fromhex("22 0a 0a 7e"),
                    "Unexpected generated-code edge")
            continue
        dest = offset(b)
        if op == "slot":
            target = (dest & ~65535) | word(image,p)
        elif op in ("jmp","jsr"):
            target = (p & ~65535) | word(image,p+1)
        elif op in ("jsl","jml"):
            target = int.from_bytes(image[p+1:p+4],"little")-BASE
            if op=="jml" and target+BASE==0xFF00:  # reset stub in bank zero
                target = 0xFF00
        else:
            require(op.startswith("b") and pc[p] in (2,3), "Unrecognized relative edge")
            displacement = int.from_bytes(image[p+1:p+pc[p]],"little",signed=True)
            target = (p & ~65535) | ((p+pc[p]+displacement)&65535)
        require(target==dest and dest in pc, f"Bad {op} at {a} to {b}")
        incoming[dest].append([a,op])
    for r in catalog["indirect"]:
        p = offset(r["pc"])
        require(r.get("contract") and not r.get("table_pending") and
                (r.get("tables") or r.get("candidates") or r.get("observations")),
                f"Missing transfer domain at {addr(p)}")
        for index,slot,dest in r["slots"]:
            require(dest-BASE in pc and word(image,slot-BASE)==dest&65535 and
                    p>>16==(dest-BASE)>>16, f"Bad {index} dispatch at {addr(p)}")
        for target in r.get("candidates",()):
            require(offset(target) in pc, f"Invalid indirect candidate {target}")
        for side in r.get("observations",{}).values():
            require(all(offset(q) in pc for q in side["destinations"]), "Unreviewed resume PC")
    require({offset(r["pc"]) for r in catalog["indirect"]} ==
            {p for p in pc if image[p] in (0x6C,0x7C,0xDC,0xFC)}, "Indirect coverage")
    return incoming


def immediate_width(op, flags):
    if op in (0x09,0x29,0x49,0x69,0x89,0xA9,0xC9,0xE9):
        return 2 if flags&32 else 3
    if op in (0xA0,0xA2,0xC0,0xE0):
        return 2 if flags&16 else 3


def stack_scan(image, pc, catalog, small):
    """Test immediate matching-register saves for possible RTS words."""
    isolated = {offset(r["pc"]) for r in catalog["isolated_sections"]}
    saved, suspicious = {}, {}
    for p,n in pc.items():
        require(image[p] not in (0x62,0xD4,0xF4), f"New stacked address at {addr(p)}")
        if n!=3 or {0xA9:0x48,0xA2:0xDA,0xA0:0x5A}.get(image[p])!=image[p+3]:
            continue
        dest = (p & ~65535) | ((word(image,p+1)+1)&65535)
        saved[addr(p)] = addr(dest)
        if dest in isolated or dest in small:
            suspicious[addr(p)] = addr(dest)
    for a,b in catalog["synthetic_returns"].items():
        require(saved.get(a)==b and offset(b) in pc, f"Stack destination changed at {a}")
    for a,b in suspicious.items():
        p = offset(a)
        # Eight scroll counters span JSR / PLA / DEC / BNE, the remaining
        # Y counter saves X too and both branches pop the two words.
        require(b=="C40004" and (a=="C442F7" or
                (image[p+4]==0x20 and image[p+7:p+10]==bytes.fromhex("68 3a d0"))),
                f"Review immediate push at {a} as possible return into {b}")
    return dict(matching_pushes=len(saved),near_islands=suspicious,
                synthesized=catalog["synthetic_returns"])


def opening(path):
    records = {}
    for row in path.read_text().splitlines():
        fields = row.split()
        if fields[:1]==["cpu"] and fields[2] in ("C00092","C00097","C000C4","C000CC"):
            records.setdefault(fields[2],(int(fields[1]),int(fields[-1],16)))
    require(list(records)==["C00092","C00097","C000C4","C000CC"] and
            [s for f,s in records.values()]==[0x1F7F,0x1F7F,0x1F77,0x1F7F] and
            records["C00092"][0]==records["C00097"][0] <
            records["C000C4"][0]==records["C000CC"][0],"Opening restart stack or order")
    return records


def vm_peaks(path):
    rows = [line.split() for line in path.read_text().splitlines() if not line.startswith("DONE")]
    require(rows and all(len(r)==16 for r in rows),"Incomplete VM replay")
    return [max(int(r[i],16) for r in rows) for i in (9,15)]


def patterns(records):
    places = {"D2806C":"FieldPages/0023","D2909C":"FieldPages/0022",
              "D59291":"FieldPages/0002","EB7827":"TitlePlanes/0002",
              "FE0F46":"PlayerAttacks/0005","FE14F6":"PlayerAttacks/006D",
              "FE183E":"PlayerAttacks/00A9"}
    result = {}
    for at,key in places.items():
        r = records[key]
        d = offset(at)-offset(r["at"])
        require(0<=d<=r["size"]-4 and r["readers"],f"Unsupported data claim at {at}")
        result[at] = dict(record=key,offset=d,readers=r["readers"])
    return result


def portraits(image, incoming):
    poses = image[0x44076:0x4407A]
    calls = incoming[0x43E9D]
    require(len(calls)==23 and poses==bytes([0,1,2,1]),"Recheck portrait caller domain")
    for a,op in calls:
        p = offset(a)
        # Immediate 1 followed by LDY, optionally with a preceding LDX.
        if p<0x44035:
            require(image[p-7:p-5]==bytes([0x68,0x48]), "Pose stack")
        else:
            require(any(image[p-d:p-d+3]==bytes([0xA9,1,0]) for d in (6,9)), "New pose ID")
    return {base:sorted({base+i for i in poses}) for base in (0,21,30)}


def reconcile(queue, review):
    require(len(queue)==len(review)==len({r["id"] for r in queue}) and
            set(review)=={r["id"] for r in queue},"Missing or duplicate native questions")
    for r in queue:
        result = review[r["id"]]
        require(result["at"]==r["at"] and result["state"] in ("resolved","bounded","open") and
                len(result["finding"])>30 and (result["state"]=="resolved" or result["next"]),
                f"Stale native review at {r['at']}")
    return Counter(row["state"] for row in review.values())


def audit(root, output, image):
    parts = list(split(read(root/"analysis/ownership.json")))
    starts = [a for a,b,r in parts]
    pc = {p:n for src in sorted({r["source"] for a,b,r in parts if r["kind"]=="cpu"})
          for p,n,_,_ in listing((output/src).with_suffix(".lst"),image)}
    groups = defaultdict(set)
    modes = defaultdict(set)
    for group,p,samples in observations(output,pc,image):
        groups[p].add(group)
        for s in samples:
            size = immediate_width(image[p],s["ps"])
            require(not size or size==pc[p],f"Width conflict at {addr(p)} in {group}")
            modes[p].add((s["ps"]&48,s["direct"],s["dbr"],s["e"]))
    cat = read(output/"integration/catalog.json")
    incoming = pointer_review(image,pc,cat)
    gaps = read(output/"integration/gaps.json")
    small = {offset(g["start"])+i for g in gaps if g["size"]<=32 for i in range(g["size"])}
    isolated = {}
    for r in cat["isolated_sections"]:
        p = offset(r["pc"])
        a,b,s = parts[bisect_right(starts,p)-1]
        require(a==p and p not in groups and not r["observed"], f"New entry evidence {r['pc']}")
        isolated[r["pc"]] = dict(name=s["name"],source=s["source"],
            internal_entries=[addr(q) for q in range(a+1,b) if q in groups or
                              any(not a<=offset(j)<b for j,op in incoming.get(q,()))])
    result = dict(direct=len(cat["direct"]),indirect=len(cat["indirect"]),
                  slots=sum(len(r["slots"]) for r in cat["indirect"]),
                  contexts=sum(len(m) for m in modes.values()),multi=sum(len(m)>1 for m in modes.values()),
                  observed_immediates=sum(immediate_width(image[p],0) is not None for p in groups),
                  isolated=isolated,stack=stack_scan(image,pc,cat,small),
                  patterns=patterns(read(output/"resource-report.json")["records"]),
                  poses=portraits(image,incoming),
                  long_shapes=sum(len(g["long_shapes"]) for g in gaps),
                  known_long=sum(r["long_entry"] for g in gaps for r in g["long_shapes"]))
    for side in ("original","rebuilt"):
        result[side]=dict(restart=opening(output/"legend/loop"/side/"survey.tsv"),
                          vm_peaks=vm_peaks(output/"vm"/side/"survey.tsv"))
    require(result["original"]["vm_peaks"]==result["rebuilt"]["vm_peaks"]==[2,4], "VM boundary changed")
    return result,parts,incoming,groups,modes


def fixed_text(image):
    from ..resources.text import FIXED, JP
    result = {}
    for family,start,width,count,*_ in FIXED+(("Names",0x1480,8,256),("Teams",0x5960,8,16)):
        pairs = 0
        for i in range(count):
            pos = 0x3D0000+start+i*width
            end = pos+width
            while pos < end:
                n = 1 if image[pos]>=80 else 2
                require(pos+n<=end and int.from_bytes(image[pos:pos+n],"big") in JP,
                        f"Truncated or unknown glyph at {addr(pos)}")
                pos += n
                pairs += n==2 and pos==end
        result[family] = dict(slots=count,final_pairs=pairs)
    return result


def check(root, output, image):
    result,parts,incoming,groups,modes = audit(root, output, image)
    queue = read(root/"analysis/queue.json")
    review = read(root/"analysis/native-review.json")
    result["counts"] = reconcile(queue,review)
    for row in review.values():
        p = offset(row["at"])
        a,b,r = next(t for t in parts if t[0]<=p<t[1])
        row.update(kind=r["kind"],owner=r.get("name",f"Raw_{a:06X}"),site_incoming=incoming[p],section_incoming=incoming[a],
                   groups=sorted(groups[p]),states=sorted(modes[p]))
    result["review"] = review
    field_cases(output,image)
    menu_cases(output,image)
    shops(output,image)
    result["fixed_text"] = fixed_text(image)
    (output/"phase6/native.json").write_text(json.dumps(result,sort_keys=True,indent=2)+"\n")
    print("PASS native investigations",dict(result["counts"]))


if __name__=="__main__":
    check(ROOT,ROOT/"build",fixture())
