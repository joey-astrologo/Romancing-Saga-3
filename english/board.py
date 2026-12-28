"""Explicit ExHiROM board. Exercise both libretro metadata and file launches."""
from concurrent.futures import ThreadPoolExecutor
from tools import persistence
from .replay import BOARD
from .trials import play,carts,platforms as pp,OUT,encoded,require,sha
from .journeys import keys


def together(worker,jobs,session=0):
    """Avoid comparing captures from unrelated random power-on states."""
    import time
    import inspect
    key=sha(encoded([inspect.getsource(together),inspect.getsource(worker),jobs,session,
                    sha(carts()["english"]),sha(carts()["blackberry"])]))
    for attempt in range(3):
        # Power-on WRAM can differ even across cold boots of one cartridge.
        # Start all workers near the same whole second and compare the full
        # first frame before testing any later results. Keep mismatched runs.
        while time.time()%1>.2:
            time.sleep(.04)
        with ThreadPoolExecutor(len(jobs))as pool:
            results=list(pool.map(lambda j:worker(j,[key,attempt]),jobs))
        first={sha(r["ram"][1]) for r in results if r["ram"]}
        if len(first)==1:
            return results
        print("Different power-on memory",sorted(first),[r["cache"] for r in results],flush=True)
    raise ValueError("Could not obtain matching cold starts")


def check_save(task,cohort):
    side,mode,slot=task
    t={0:9180,2:12000,7:8100}[slot]
    end=t+(2080 if slot==7 else 790)
    marks=[t,t+320,end]
    frames=[300,1500,2600,4500,*marks]
    r=play(carts()[side],end,pp.buttons(slot,t,end),[] if mode=="files" else [1,*marks],
           frames,core="ACCURACY_CORE",board=mode,cohort=cohort)
    s=r["save"]
    print(task,r["cache"][:12],s[:6].hex(),flush=True)
    return r


def forest(side,cohort):
    marks=[*range(1200,38001,200)]
    r=play(carts()[side],38000,keys(0),[1,*marks],marks,core="ACCURACY_CORE",board="metadata",cohort=cohort)
    print(side,r["cache"][:12],list(dict.fromkeys(hex(pp.word(r["ram"][i],0xd51b))for i in marks)),flush=True)
    return r


def mapping():
    # One bank-local 65816 native program samples 64 words per full bank.
    # Only the two private test copies have the reset stub and vector.
    import tempfile
    from pathlib import Path
    from .assembler import assemble
    from .build import ROOT,read
    image=carts()["english"]
    addresses=range(0x400000,0x7e0000,1024)
    source=(ROOT/"english/asm/selector.asm").read_text().split(".ORG")[0]
    source+=".ORG $8000\nsei\nclc\nxce\nrep #$30\n"
    for i,p in enumerate(addresses):
        source+=f"lda.l ${p:06x}\nsta.l ${0x7e0000+2*i:06x}\n"
    source+="Stop:\nbra Stop\n"
    with tempfile.TemporaryDirectory()as tmp:
        path=Path(tmp)/"probe.asm"
        path.write_text(source)
        code=assemble(path,[])[0]
    require(len(code)==8*len(addresses)+7,"Unexpected board probe")
    data=bytearray(image)
    for p in (0,0x400000):
        data[p+0xfffc:p+0xfffe]=bytes([0,128])
        data[p+0x8000:p+0x8000+len(code)]=code
    for p in (0xffdc,0x40ffdc):
        n=sum(data)&65535
        data[p:p+4]=(n^65535).to_bytes(2,"little")+n.to_bytes(2,"little")
    tests={}
    for core,mode in (("SFC_CORE",None),("ACCURACY_CORE",None),("ACCURACY_CORE","metadata")):
        r=play(bytes(data),8,{},[8],core=core,board=mode)
        w=r["ram"][8]
        diff=[p for i,p in enumerate(addresses)if w[i*2:i*2+2]!=data[p:p+2]]
        low=[p for p in addresses if p>=0x700000 and p%65536<0x8000]
        if core=="ACCURACY_CORE" and mode is None and diff:
            require(diff==low and all(w[i*2:i*2+2]==b"\xff\xff"for i,p in enumerate(addresses)
                                     if p in low),"Unrecognized mapping failure")
        else:
            require(not diff,"Board does not map all ROM banks")
        tests[core+("-board"if mode else "")]=dict(cache=r["cache"],mismatches=len(diff))
    ranges=[]
    for a,z,name,kind,*_ in read(OUT/"english/manifest.json")["ledger"]:
        for bank in range(0x70,0x7e):
            left,right=max(bank<<16,a),min((bank<<16)+32768,z)
            if left<right:
                ranges.append([left,right,name,kind])
    require(sum(z-a for a,z,*_ in ranges)==14*32768,"Board exposure")
    return dict(observations=len(addresses),tests=tests,exposed=ranges)


def save_report():
    report=[]
    for slot,hero,area in ((0,0,0x250),(7,7,0x25f),(2,5,0x262)):
        trio=together(check_save,[(s,m,slot) for s,m in
                      (("english","metadata"),("english","files"),("blackberry","metadata"))])
        first=trio[0]
        raw=first["save"]
        last=2 if slot==7 else 0
        require(all(r["save"]==raw and r["video"]==first["video"]for r in trio),
                "Board save or picture mismatch")
        require(raw[:2]==bytes([255,last]) and raw[2+2730*(last+1):]==persistence.BLANK[2+2730*(last+1):],
                "Unexpected slot selection")
        for j in range(last+1):
            v=persistence.get_slot(raw,j)
            require(persistence.valid(v,j) and v[2]==hero,"Bad save or protagonist")
        keys=pp.pulse({**pp.START,330:"a"})
        def restart(mode,cohort):
            return play(carts()["english"],750,keys,[] if mode=="files" else [1,720],[295,720],
                        seed=raw,core="ACCURACY_CORE",board=mode,cohort=cohort)
        loads=together(restart,["files","metadata"])
        require(all(d["save"]==raw for d in loads),"Changed board media")
        require(loads[0]["video"]==loads[1]["video"],"Inconsistent board restart")
        w=loads[1]["ram"][720]
        require(w[0xf000]==hero and pp.word(w,0xd0a7)==area and w[0x76]==0,"Bad field state")
        report.append(dict(hero=hero,save=sha(raw),writes=[r["cache"]for r in trio],
                           reads=[r["cache"]for r in loads]))
    return report


def campaign(session):
    r,b=together(forest,["english","blackberry"],session)
    require(all(r[k]==b[k]for k in ("ram","vram","video","save")),"Board gameplay drift")
    trail=[]
    for i,w in sorted(r["ram"].items()):
        state=[pp.word(w,0xd51b),pp.word(w,0xd0a7),int.from_bytes(w[0x1300:0x1303],"little")]
        if not trail or trail[-1][1:]!=state:
            trail.append([i,*state])
    phases=iter(row[3]for row in trail)
    require(all(v in phases for v in [0xc1cee0,0xff00b1]*3),"Missing battle or return")
    fourth=0xc1cee0 in phases
    return dict(fourth=fourth,english=r["cache"],reference=b["cache"],trail=trail,
                samples=len(r["ram"]),pictures=len(r["video"]))


def verify():
    report=mapping()
    report["sessions"]=save_report()
    report["timing"]=[]
    # An early encounter can also leave the player on the field after three.
    # Keep and check every pair including that timing. Also require a
    # cold pair at the historical FEA032 phase, with the same inputs.
    for session in range(8):
        pair=campaign(session)
        if pair["fourth"] and pair["trail"][-1][1:]==[0xb44,0x250,0xfea032]:
            report["forest"]=pair
            break
        require(pair["trail"][-1][1:3]==[0xb44,0x250] and
                pair["trail"][-1][3] in (0xff00b1,0xc1cee0,0xfea032),"Unrecognized forest timing")
        print("Additional timing",pair["trail"][-1],flush=True)
        report["timing"].append(pair)
    require("forest" in report,"Missing FEA032 checkpoint")
    (OUT/"board.json").write_bytes(encoded(report))
    print("PASS board probes, nine saves, six restarts and 38,000 frames per side")


def bundle():
    image=(OUT/"english/rs3.sfc").read_bytes()
    folder=OUT/"board"/sha(image)
    folder.mkdir(exist_ok=True,parents=True)
    for name,data in (("program.rom",image),("manifest.bml",BOARD)):
        target=folder/name
        require(not target.is_symlink()and target.resolve()==target,"Unexpected bundle path")
        if not target.exists():
            with target.open("xb")as stream:
                stream.write(data)
        require(target.read_bytes()==data,"Existing bundle differs")
    print("Open",folder/"manifest.bml","in bsnes2014. Keep save.ram separate from build products.")


if __name__=="__main__":
    import sys
    if sys.argv[1:]==["bundle"]:
        bundle()
    else:
        verify()
