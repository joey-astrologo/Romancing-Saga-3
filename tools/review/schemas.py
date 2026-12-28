"""Index all physical and secondary schemas, separating evidence from documentation."""
from bisect import bisect_right
from collections import Counter, defaultdict
from functools import partial
import json

from ..cartridge import BASE, bus, fixture, ledger, require
from ..resources import archive, encounters, maps, records, strict
from . import census


def profile(node, name, paths):
    typ = type(node)
    if name not in paths:
        paths[name] = dict(types=Counter(),ranges={})
    info = paths[name]
    info["types"][typ.__name__]+=1
    if typ is dict:
        for key,v in node.items():
            require(type(key) is str and key.isidentifier(),f"Unsafe field {key!r}")
            profile(v,name+"."+key,paths)
    elif typ is list:
        for v in node:
            profile(v,name+"[]",paths)
    if typ in (int,list,str):
        n = node if typ is int else len(node)
        bounds = info["ranges"].setdefault(typ.__name__,[n,n])
        bounds[0]=min(n,bounds[0])
        bounds[1]=max(n,bounds[1])
    else:
        require(typ in (dict,bool,type(None)),f"Unsupported value at {name}")


def storage(unit):
    """Recover byte and bit placement from the actual encoder traversal."""
    fn = unit.encode
    trace = []
    if isinstance(fn,partial) and fn.func==records.encode:
        blob = fn(unit.fields,trace=trace)
    elif unit.family=="Encounters":
        blob = records.encode(partial(encounters.record,short=unit.slot==242),unit.fields,trace=trace)
    elif unit.family=="Maps":
        buf = bytearray()
        for schema,data,prefix in [(maps.descriptor,unit.fields["map"],"map.")]+[
                (maps.exit_record,e,"exits[].") for e in unit.fields["exits"]]:
            r = records.Record(buf,data,trace=trace,prefix=prefix)
            schema(r)
            r.finish()
        blob = bytes(buf)
    else:
        return []
    require(blob==unit.pack(unit.fields),f"Layout traversal disagreement for {unit.key}")
    check_bits(trace,len(blob))
    return trace


def check_bits(trace,size):
    covered = bytearray(size)
    for name,at,width,order,shift,bits,lo,hi in trace:
        require(0<=at<at+width<=size and 0<=shift<shift+bits<=8*width and
                0<=lo<=hi<1<<bits and order in ("little","big"),"Invalid scalar "+name)
        mask = (((1<<bits)-1)<<shift).to_bytes(width,order)
        for i,v in enumerate(mask):
            require(not covered[at+i]&v,"Overlapping bits "+name)
            covered[at+i] |= v
    require(covered==bytes([255])*size,"Missing encoded bits")


def summarize(units,secondary):
    ids,readers,paths,addresses = [],set(),{},{}
    layouts = defaultdict(lambda:defaultdict(set))
    lengths,banks = Counter(),Counter()
    step, = {u.step for u in units}
    markers,split = 0,[]
    for u in units:
        ids.append(u.slot)
        readers.update(u.readers)
        lengths[u.end-u.start]+=1
        addresses[f"{u.slot:04X}"] = [bus(u.start),u.end-u.start]
        if u.start>>16 != (u.end-1)>>16:
            split.append(u.key)
        p = u.start
        while p<u.end:
            end = min(u.end,(p|65535)+1)
            banks[f"{192+(p>>16):02X}"]+=end-p
            p=end
        for k,v in u.fields.items():
            profile(v,k,paths)
        for k,off,*fmt in storage(u):
            if k.endswith("#marker"):
                markers+=1
            else:
                require(k in paths,"Unmapped encoder key "+k)
                layouts[k][tuple(fmt)].add(off)
    require(len(addresses)==len(ids),"Duplicate record ID")
    for k,formats in layouts.items():
        paths[k]["storage"] = [[min(pos),max(pos),len(pos),*fmt] for fmt,pos in sorted(formats.items())]
    keys = sorted(k for k in paths if "." not in k and "[" not in k)
    return dict(step=step,secondary=secondary,records=len(ids),lengths=dict(lengths),banks=banks,
                crosses=split,markers=markers,first=min(ids),last=max(ids),holes=max(ids)-min(ids)+1-len(ids),
                fields=keys,paths=paths,addresses=addresses,readers=sorted(readers))


def notes(items,definitions,nested):
    for source,top in ((definitions,True),(nested,False)):
        for family,fields in source.items():
            require(family in items and fields, "Missing glossary family "+family)
            row = items[family]
            for k,v in fields.items():
                require(k in row["paths"] and (k in row["fields"])==top and
                        isinstance(v,str) and len(v.strip())>=12, f"Bad glossary path {family}.{k}")
                row["paths"][k]["meaning"]=v


def map_links(units):
    physical = sorted(units,key=lambda u:u.start)
    starts = [u.start for u in physical]
    refs,owners = {},defaultdict(list)
    for u in physical:
        if u.family!="Maps":
            continue
        for n in u.fields["ids"]:
            require(type(n) is int and n not in refs,"Duplicate map ID")
            refs[n]=u.key
        for layer,p,patch in maps.sources(u.fields["map"]):
            addr = BASE+p
            i = bisect_right(starts,p)-1
            target = physical[i]
            require(target.start<=p<target.end,f"Unowned layer {u.key}: {addr:X}")
            owners[target.key].append([u.key,p-target.start,layer,patch])
    require(set(refs)==set(range(896)),"Map ID domain")
    return dict(ids=refs,layers=owners)


def render(items):
    lines = ["# Japanese resource reference", "",
             "IDs and addresses use hexadecimal. Counts, offsets and bounds are decimal. A list or string "
             "reports lengths. Numeric ranges describe this image only. An encoder may impose additional "
             "constraints, including neighboring records, flags and exceptional IDs. Each storage tuple lists "
             "the first and last byte displacement, distinct positions, width in bytes, byte order, "
             "least significant bit, bit width and scalar bounds. Positions can be noncontiguous. "
             "A dash denotes a custom codec or container.",""]
    for name,row in sorted(items.items()):
        kind = "assembly view" if row["secondary"] else "physical"
        lines.extend([f"## {name}","",f"{kind}, {row['records']} records, "
                      f"{row['first']:04X}–{row['last']:04X} with {row['holes']} ID gaps. "
                      f"Stored length {min(row['lengths'])}–{max(row['lengths'])} bytes. "
                      f"Bank splits within {len(row['crosses'])} records.","",
                      "Readers include "+", ".join(f"[{k}](../../src/{v})" for k,v in row["modules"].items())+".",
                      "", "Field | Types | Observed | Storage | Reviewed meaning","---|---|---|---|---"])
        for k,v in sorted(row["paths"].items()):
            s = " / ".join(", ".join(map(str,r)) for r in v.get("storage",[]))
            t = ", ".join(sorted(v["types"]))
            limits = ", ".join(f"{t} {a}–{b}" for t,(a,b) in sorted(v["ranges"].items())) or "–"
            lines.append(f"{k} | {t} | {limits} | {s or '–'} | {v.get('meaning','Unresolved')}")
        lines.append("")
    return "\n".join(lines)+"\n"


def check(root,output,image):
    folder = output/"phase6"
    spans = ledger(root/"analysis/ownership.json")
    units = list(archive.units(image))
    views = archive.views(image,spans)
    require(archive.layout(units)==archive.owners(spans),"Stale resource owners")
    archive.audit(output,spans,image)
    archive.produce(image,units,strict.read(output/"resources.json"))
    archive.produce(image,views,strict.parse(archive.serialize(views)))
    grouped = defaultdict(list)
    table = {r.family for r in views}
    require(not table.intersection(u.family for u in units),"Ambiguous view")
    for u in units+views:
        grouped[u.family].append(u)
    info = {k:summarize(rows,k in table) for k,rows in sorted(grouped.items())}
    notes(info,strict.read(root/"analysis/structures.json"),strict.read(root/"analysis/nested.json"))
    readers = {s.name:s.source for s in spans if s.kind=="cpu"}
    memory = census.read(folder/"memory.json")
    names = defaultdict(set)
    for site in memory["sites"].values():
        names[site["section"]].update(set(site["symbols"]) & memory["aliases"].keys())
    for k,row in info.items():
        row["modules"]={v:readers[v] for v in row["readers"]}
        row["aliases"]={v:sorted(names[v]) for v in row["readers"]}
    links = map_links(units)
    counts = Counter(records=len(units),views=len(views),families=len(info),secondary=len(table))
    for r in info.values():
        counts.update(top=len(r["fields"]),nested=len(r["paths"])-len(r["fields"]),
                      split=len(r["crosses"]),mapped_families=int(any("storage" in v for v in r["paths"].values())))
        for k,v in r["paths"].items():
            counts.update(scalars=int("storage" in v))
            if "meaning" in v:
                counts["documented" if k in r["fields"] else "documented_nested"]+=1
    result = dict(counts=counts,families=info,maps=links)
    (folder/"schemas.json").write_text(json.dumps(result,sort_keys=True)+"\n")
    (folder/"schemas.md").write_text(render(info))
    print("PASS schemas",dict(counts))


if __name__=="__main__":
    check(census.ROOT,census.ROOT/"build",fixture())
