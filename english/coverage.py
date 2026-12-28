"""Enumerate stock event consumers, then reconcile with the installed cartridge."""
from collections import Counter,defaultdict
from tools.events import event_rebuild,windows
from tools.cartridge import require,sha
from .build import shared,read,encoded,OUT
from .catalog import Catalog,overrides
from .layout import physical

INLINE={"085":["084"],"086":["085"],"088":["087"],"0BD":["0BC"],"4DC":["4DB"],
        "6AA":[f"{i:03X}"for i in (*range(0x6a4,0x6aa),0x6ab)]}
IRREGULAR={"08D","08E","0BF","4F5","58A","58B","803","8CC","98F"}
SPEAKERS={"43D":0x3b1c57,"494":0x3b3407,"532":0x3b68e2,"85B":0x3c3106,"85C":0x3c3238,"8F9":0x3c55b4}
FALLBACK={
    "469":"role branch","472":"role branch","490":"role branch","492":"role branch",
    "553":"Thomas caller gate","48E":"after unconditional return","4B1":"imported initial fallback",
    "4F6":"ticket prices","852":"camp punctuation","B32":"pub speaker gates","BFB":"diagnostic numbers"}
SPECIAL={
    "08C":"Two flag tests. Explicit skips select the salutation or 0ED instead of the overlapping CC glyph.",
    "414":"Two grant exits to 301 and the overlapping 3C window remain inside the identical terminal bytecode.",
    "51F":"Ticket cost table. 4F6 still calls the unmodified table. Last failed comparison leaves the slot.",
    "BAC":"Grammar fragment. Both 021 and 5E1 omit the call in English. Original final gate exits past the view.",
    "A77":"Forge loop. 972 replaces the literal only. Six aligned destinations and the overlapping seventh view remain.",
    "A8F":"Second forge loop. 972 shares the label. No seventh selectable row inferred."}


def classify(label,codes):
    if not codes:
        return "no literal"
    alphabet=(*range(0x2300,0x230a),0x54,0xc8,0x5c,0xc5,0x52,0x6c)
    if len(codes)==3 and set(codes)<=set(alphabet):
        value=sum(alphabet.index(c)*factor for c,factor in zip(codes,(256,16,1)))
        if int(label,16)-value in (0xfa,0x6b7):
            return "numeric actor" if label in ("101","102","103") else "indexed triple"
        if label in IRREGULAR:
            return "irregular triple"
    if label in INLINE:
        return "inline"
    if label=="48F":
        return "after return"
    if label in ("805","806","807","808"):
        return "prologue art"
    if label in ("5CC","85D","A77","A8F"):
        return "native redirection"
    if label in SPEAKERS:
        return "speaker"
    if label>="B74":
        return "helper or diagnostic"
    return "ordinary"


def original(stock):
    forms=event_rebuild.supplemental(stock)
    slots={}
    inbound=defaultdict(set)
    for i,row in enumerate(event_rebuild.extract(stock,extended=True)):
        label=row["id"]
        start=row["start"]
        p=start
        codes=[]
        glyphs=[]
        choices=[]
        queues=[]
        for op,args,count in row.get("ops",[]):
            item=windows.Op(p,op,tuple(args),count,extra_format=forms.get(op))
            raw=item.encode()
            require(stock[p:p+len(raw)]==raw,"Original instruction")
            if item.glyph:
                codes.append(op)
                glyphs.append([p,p+len(raw)])
            if op in (-1,-2,0x30,0x32):
                for target in args:
                    inbound[f"{target:03X}"].add(label)
            if op==0x26:
                choices.append(p)
            if op==0x30:
                queues.append(raw.hex())
            p+=len(raw)
        require(label==f"{i:03X}" and p-start==row["length"],"Original slot")
        kind=classify(label,codes) if p!=start else "empty"
        slots[label]=dict(start=start,end=p,kind=kind,glyphs=glyphs,choices=choices,queues=queues,
                          alternate=row.get("alternate_edges",row.get("loop")))
    for label,row in slots.items():
        row["from"]=sorted(inbound[label])
    require(len(slots)==3072 and sum(r["end"]!=r["start"] for r in slots.values())==2725 and
            sum(bool(r["glyphs"]) for r in slots.values())==2120 and
            {k for k,v in slots.items()if v["alternate"]}==SPECIAL.keys(),"Original denominator")
    return slots


def bypass(label,row,game,scripts):
    start,stop=row["start"],row["end"]
    areas=[]
    if label in SPEAKERS:
        site=SPEAKERS[label]
        require(game[site:site+2]==b"\x4f\x5c" and scripts[label][2],"Missing speaker switch")
        areas.append([site,stop,label])
    elif label=="85D":
        require(game[start:start+9]==bytes.fromhex("2f085c0aad09772e2e"),"Sitrep branch")
        areas.append([start+9,stop,"977"])
    elif label in ("A77","A8F"):
        require(game[start:start+5]==bytes.fromhex("2609724e03"),"Forge transfer")
        areas.append([start+1,start+8,"972"])
    elif label=="5CC":
        for site in (0x3b9757,0x3b976d,0x3b9858,0x3b987b,0x3b98a5,0x3b98bf):
            call=site+2+game[site+1]
            require(game[site]==78 and call+2<=stop,"Tournament skip")
            areas.append([site,call+2,f"{int.from_bytes(game[call:call+2],'big'):03X}"])
        require([a[2] for a in areas]==["7AC","7AD","7AF","7B0","7B1","7B2"],"Tournament tags")
    else:
        return []
    require(all(start<=a<b<=stop and scripts[key][2] for a,b,key in areas) and
            all(sum(a<=p<q<=b for a,b,key in areas)==1 for p,q in row["glyphs"]),
            "Exposed Japanese glyph in "+label)
    return areas


def exceptional(slots,stock,game,scripts):
    def body(k):
        return scripts[k][1]
    require(body("08C")[:15]==bytes.fromhex("3337cc4e024e073331cc4e0200ed4d"),"Greeting flag targets")
    end=slots["414"]["end"]
    require(body("414")[-31:]==stock[end-31:end],"Grant destinations")
    require(b"\x05\x1f" in body("4F6") and slots["51F"]["from"]==["4F6"],"Ticket table bypass")
    require(slots["BAC"]["from"]==["021","5E1"] and
            all(b"\x0b\xac" not in body(i) for i in ("021","5E1")),"Unexpected grammar call")
    for k in ("51F","BAC","A77","A8F"):
        row=slots[k]
        start=row["start"]+(5 if k.startswith("A") else 0)
        require(game[start:row["end"]]==stock[start:row["end"]],"Modified alternate command")
    for k,parents in INLINE.items():
        require(slots[k]["from"]==parents,"Inline call graph "+k)
    require(body("48E")[111]==46 and slots["48F"]["from"]==["48E"],"Dormant invitation")


def verify(stock,game,reference):
    slots=original(stock)
    cat=Catalog(stock)
    scripts,stats=cat.compile(overrides())
    require(reference["rom"]==sha(game) and reference["stock"]==sha(stock),"Stale independent reader")
    # The selector stores the start as a 24-bit bus address and an exclusive local end.
    starts=0
    menus=Counter()
    targets=Counter()
    for label,row in slots.items():
        event=int(label,16)
        p=0x410000+event*5
        address=int.from_bytes(game[p:p+3],"little")
        stop=int.from_bytes(game[p+3:p+5],"little")
        panel=label in ("805","806","807","808")
        which=cat.index[label]["mode"] if label in scripts else "card" if panel else "original"
        require(bool(address)==(which in ("selector","card")) and (address or not stop),"Selector "+label)
        row.update(mode=which,redirects=bypass(label,row,game,scripts),special=SPECIAL.get(label))
        if address:
            starts+=1
        if label in scripts:
            pc,data,marks=scripts[label]
            pos=physical(pc)
            require(game[pos:pos+len(data)]==data and
                    (not address or (address,stop)==(pc,(pc+len(data))&65535)),"Missing English script "+label)
            entry=cat.entry(label)
            blocks=entry["body"]
            queues=[x[0]for x in blocks if x[1].startswith("30.")]
            require(len(queues)==len(row["queues"]) and
                    all(data[p:p+len(q)//2].hex()==q for p,q in zip(queues,row["queues"])),"Queued words")
            choices=[pos+x[0]for x in blocks if x[1].startswith("26.")]
            menus[label]=len(choices)
            targets.update(x[-1][6:] for x in blocks if x[1]=="event")
            row.update(destination=pc,installed=sha(data),marks=len(marks),english_choices=choices,
                       bindings=cat.index[label]["lines"])
        elif panel:
            row["destination"]=address
        else:
            require(not row["queues"] and row["kind"] not in ("ordinary","speaker"),"Unplaced dialogue "+label)
            if row["kind"] in ("indexed triple","numeric actor","irregular triple"):
                require(not row["from"],"Script calls numbered text")
    exceptional(slots,stock,game,scripts)
    old=Counter({k:len(v["choices"])for k,v in slots.items()})
    require(sum(old.values())==556 and sum(menus.values())==536 and menus-old=={"7AD":3} and
            old-menus=={"5CC":3,"A1A":5,"A76":1,"A77":1,"A8E":1,"A8F":1,"B2E":5,"B2F":6},
            "Unassigned English menu row")
    remaining={f"{int(k):03X}":len(v)for k,v in reference["residual"].items()}
    require(remaining.keys()==FALLBACK.keys(),"Unreviewed residual glyphs")
    for k,n in remaining.items():
        slots[k].update(residual=n,resolution=FALLBACK[k])
    helpers={k for k in targets if k>="B74" and k not in scripts and slots[k]["glyphs"]}
    require(helpers=={"B8B","B8D","B8E","BE0","BE4"},"New helper call")
    for k,row in slots.items():
        if row["kind"]=="helper or diagnostic" and k not in scripts:
            row["remaining_callers"]=reference["branches"]["helper_callers"].get(k,[])
    require(starts==1269 and stats["marks"]==68513,"Installed script count")
    return dict(rom=sha(game),slots=slots,stats=stats,groups=Counter(r["kind"]for r in slots.values()),
                choices=reference["choices"],residual=remaining,
                glyphs=sum(len(r["glyphs"]) for r in slots.values()),
                queued=sum((len(q)-2)//4 for r in slots.values() for q in r["queues"]))


if __name__=="__main__":
    report=verify(shared(),(OUT/"english/rs3.sfc").read_bytes(),read(OUT.parent/"phase7/consumers.json"))
    (OUT/"coverage.json").write_bytes(encoded(report))
    print("PASS stock slots",report["groups"],"glyphs",report["glyphs"],"queued",report["queued"])
