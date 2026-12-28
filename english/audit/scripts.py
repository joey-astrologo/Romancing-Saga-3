"""Lift historical event compiler products into readable, round-trippable sources."""
from collections import Counter
import json
import struct

from tools.cartridge import require, sha
from tools.events import symbolic, windows
from english.bold import Font, ITEMS, collapse
from english.events import Engine
from english.layout import physical
from .history import OUT, REFERENCE, fixture, BB, read, emit
from .index import products


def decode_control(engine,event,pc,data,island):
    code=data[0]
    n=1
    if code<=11:
        return ["event",symbolic.symbol(int.from_bytes(data[:2],"big"))],2
    if code==0x4f or 0x20<=code<=0x23:
        code=int.from_bytes(data[:2],"big")
        n=2
    if windows.Op(0,code).glyph:
        return ["native",code],n
    name=engine.command(code)
    if code==0x17:
        return [name,data[1],engine.actions[data[1]]],2
    if code==0x48:
        size=3+data[2]
        return [name,symbolic.operands(code,[data[1],*data[3:size]])],size
    if code==0x4f5c:
        n=5 if len(data)>2 and data[2]<8 else 2
        return [name,*data[2:n]],n
    if code==0x4e and data[1]==1:
        return ["skip_byte",data[2]],3
    if code==0x4e and event in (0x505,0xb59) and data[1]>3 and island:
        part=data[2:2+data[1]]
        if event==0x505:
            at=physical(pc)+2-0x400000
            match=engine.stock[at:at+len(part)]==part
        else:
            at=engine.stock.find(part,*engine.bounds[event])
            match=at!=-1
        if match:
            return ["skip_source",data[1],at],len(part)+2
    fmt=engine.forms[code]
    args=struct.unpack_from(fmt,data,n)
    n+=struct.calcsize(fmt)
    if not args or code in (0x14,0x18,0x1f,0x4f43):
        return [name,*args],n
    return [name,symbolic.operands(code,list(args))],n


def template(font,info,first):
    raw=first[2:]
    if info["kind"]=="Item":
        key,=[k for k,v in ITEMS.items() if bytes([253,v]) in raw]
        mark=bytes([253,ITEMS[key]])
    else:
        val,=[v for v in raw if v>=253]
        key={255:"name",254:"alternate",253:"quantity" if info["kind"]=="Number" else "member"}[val]
        mark=bytes([val])
    before,after=raw.split(mark)
    require(font.read(before)+"@"+font.read(after)==info["line"], "Template comparison")
    return key,font.read(before)+"{"+key+"}"+font.read(after)


def lift(engine,event,start,data,ops,speaker,live):
    marks={p for p in ops if p>=0}
    controls={-p-1 for p in ops if p<0}
    require(not marks&controls,"Marker ambiguity")
    p=0
    body=[]
    while p<len(data):
        if p not in marks:
            require(p in controls or speaker,f"Unknown command boundary {event:03X}+{p:X}")
            row,n=decode_control(engine,event,start+p,data[p:],not speaker and p+2 not in controls|marks)
            body.append([p,*row])
            p+=n
            continue
        cells=[]
        offsets=[]
        template_row=data[p+1:p+2]==b"\xff"
        while p in marks and (data[p+1:p+2]==b"\xff")==template_row:
            if cells and template_row and data[p]==80:
                break
            end=p+1
            while end<len(data) and data[end]>=128:
                end+=1
            cells.append(data[p:end])
            offsets.append(p)
            p=end
        if template_row:
            info=live[start+offsets[0]]
            require(info["room"]==16*len(cells),"Template extent")
            body.append([offsets[0],"template",len(cells),*template(engine.font,info,cells[0])])
        else:
            for index,row in collapse(engine.font,cells):
                body.append([offsets[index],*row])
    if not speaker:
        require(controls=={row[0] for row in body if row[1] not in ("line","cell","template")},
                "Missing control")
    return body,sorted(marks)


def reconstitute(stock,reference):
    """Use emitted producer values, resolving alternate trials by comparison.

    No bytes from the reference image are assigned to the result. The only
    exceptions to byte coverage in the traces can be packed selector rows,
    rebuilt separately by directory(). This stage feeds the importer only.
    """
    source=bytearray(stock*2)
    raw,writes,_=products()
    for pos,key in writes:
        buf=raw[key]
        for p in (pos,pos+len(stock)) if pos+len(buf)<=len(stock) else (pos,):
            if reference[p:p+len(buf)]==buf:
                source[p:p+len(buf)]=buf
            else:
                for i,v in enumerate(buf,p):
                    if reference[i]==v:
                        source[i]=v
    return bytes(source)


def encode_record(record):
    # Keep each command on a separate line with its offset.
    header={k:v for k,v in record.items() if k!="body"}
    body=",\n".join("  "+json.dumps(row,ensure_ascii=False) for row in record["body"])
    return (json.dumps(header)[:-1]+', "body": [\n'+body+"\n]}\n").encode()


def import_events():
    dest=OUT/"import"
    collected=OUT/"collected"
    field=read(collected/"field.json")
    rows=read(collected/"bold.json")
    stock=fixture()
    reference=(REFERENCE/"build/latest-build/RS3-English-Blackberry-ExHiROM.sfc").read_bytes()
    require(sha(reference)==BB,"Reference changed")
    engine=Engine(stock,Font(rows))
    live={int(r["pc"],16):r for r in read(collected/"lettering.json")["live"]}
    source_file=OUT/"observed.bin"
    if not source_file.exists():
        source_file.write_bytes(reconstitute(stock,reference))
    source=source_file.read_bytes()
    require(source[:0x410000]==reference[:0x410000] and source[0x413c00:]==reference[0x413c00:],
            "Unmatched compiler products")
    emit(dest/"bold.json",rows)
    emit(dest/"items.json",read(collected/"items.json"))
    lines=read(collected/"associations.json")
    index={}
    emit(dest/"associations.json",lines)
    emit(dest/"terms.json",read(collected/"terms.json"))
    counts=Counter()
    for key,ops in sorted(field["commands"].items(),key=lambda pair:int(pair[0])):
        i=int(key)
        start,end=field["spans"][key]
        pos=physical(start)
        data=source[pos:pos+end-start]
        speaker=key in field["speakers"]
        label=f"{i:03X}"
        try:
            body,marks=lift(engine,i,start,data,ops,speaker,live)
            mode="speaker" if speaker else "indirect" if key in field["redirected"] else "selector"
            event=dict(id=symbolic.symbol(i),start=start,length=len(data),mode=mode,body=body)
            raw,new_marks,c=engine.compile(event)
            require(raw==data and new_marks==marks,"Reassembled field script")
        except Exception as exc:
            raise ValueError(f"Event {label} at {start:06X}") from exc
        index[label]=dict(start=start,length=len(data),mode=mode,sha256=sha(raw),marks=marks,
                          lines=sorted(int(k) for k,v in lines.items() if i in v["bindings"]))
        file=dest/"events"/(label+".json")
        file.parent.mkdir(exist_ok=True)
        file.write_bytes(encode_record(event))
        counts.update(c)
        counts["marks"]+=len(marks)
        counts["bytes"]+=len(data)
    require(len(index)==1280 and counts["marks"]==68513 and counts["template"]==235,"Field coverage")
    emit(dest/"field.json",index)
    emit(OUT/"script-counts.json",counts)
    print(len(index),"scripts", {k:v for k,v in counts.items() if "." not in k})


if __name__=="__main__":
    import_events()
