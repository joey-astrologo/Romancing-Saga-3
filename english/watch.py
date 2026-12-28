"""Observe original and suspected secondary graphics consumers."""
from concurrent.futures import ThreadPoolExecutor
import sys
from .scenarios import cases,carts,encoded,require,sha,special,gameplay,HOME,ROOT,BASE,routes,survey

FOLDER=HOME/"watch"


def watch(pair):
    side,job=pair
    topic,case,n,check,room=job
    path=FOLDER/topic/case/side
    path.mkdir(exist_ok=True,parents=True)
    src=ROOT/"tests/mesen"
    script=path/"probe.lua"
    body=(src/f"{topic}.lua").read_text()
    image=carts()[side]
    if topic=="formation":
        if case=="katarina" and side!="japanese":
            body=body.replace("katarina=7800","katarina=8100")
            n+=300
        if case=="monika" and side!="japanese":
            body=body.replace("monika=14900","monika=14660")
            n-=240
        if case=="khalid" and side!="japanese":
            # Snapshot the field after menu exit, before the next transfer
            # temporarily installs FF:9614. All 19 inputs have been issued.
            body=body.replace("idle+1740","idle+1714")
            n-=26
    elif case in ("advance","simulate"):
        draws="306,489,755,953,192"+(",114,308" if case=="advance" else "")
        ext=(ROOT/"english/bracket.lua").read_text().replace("DRAWS","" if side=="japanese" else draws)
        body=body.replace("local opened=false",ext+"\nlocal opened=false")
    script.write_text((src/"routes.lua").read_text()+"\n"+(ROOT/"english/watch.lua").read_text()+"\n"+body)
    seed=BASE/side/"room/katarina"/("" if side=="japanese" else "8100")/"state.mss"
    trace=survey._capture(image,script,path,scenario=case,fixture=topic!="formation",timeout=260,
                          seed=seed.read_bytes() if room else None)
    rows,pics=routes.read(trace,case,n,hires=True)
    hits=[r[2:] for r in rows if r[1]=="read"]
    focus=[(hex(a),hex(p)) for a,p in hits if 0xfd0140<=a<0xfd0280 or 0xfefa00<=a<0xfefc00]
    print(side,case,len(hits),focus[:8],flush=True)
    model=check(case,rows,pics,image) if topic=="formation" else check(case,rows,image)
    reads=[r[2:]for r in rows if r[1]=="second"]
    if topic=="formation" and side!="japanese":
        require(reads and all((a,pc,base)==(0xfd0140,0xc5ffc5,0xfd013f) and not ps&32
                              for a,pc,base,ps in reads),"Secondary formation read "+str(reads[:2]))
        require(image[0x5ffc3:0x5ffc8]==bytes.fromhex("b77529ff00"),"High byte not discarded")
    elif case=="katarina":
        require(reads and all((a,pc,base)==(0xfd0140,0xc5de4d,0xfd013f) and not ps&32
                              for a,pc,base,ps in reads),"Original high-byte access "+str(reads[:2]))
        require(image[0x3d013f]==0x50 and image[0x5de4b:0x5de50]==bytes.fromhex("b7752062de") and
                image[0x5de62:0x5de64]==bytes.fromhex("e220"),"Original SEP")
    else:
        require(not reads,"Unexpected formation consumer")
    lines={a for a,p in hits if 0xfefa00<=a<0xfefc00}
    expect={0xfefa00+i*32+j for i in range(1,8)for j in (0,16,256,272)}
    require(lines==(expect if case in ("advance","simulate")else set()),"Position tiles")
    return dict(second=reads,rom=sha(image),focus=focus,hits=hits,model=model,trace=sha(trace.encode()))


def run():
    todo=[job for job in cases()if job[0]=="bracket"]
    todo.extend(("formation",hero,gameplay.IDLE.get(hero,9800)+1740,gameplay.formation,False)
                for hero in gameplay.story.HEROES)
    pairs=[(s,job)for job in todo if not sys.argv[1:]or job[1]in sys.argv[1:] for s in carts()]
    def test(pair):
        side,(topic,name,*_)=pair
        try:
            report=watch(pair)
        except Exception as exc:
            print("FAILED",side,name,str(exc)[:140],flush=True)
            return False
        folder=topic
        (FOLDER/folder/name/side/"report.json").write_bytes(encoded(report))
        return True
    with ThreadPoolExecutor(3)as pool:
        require(all(list(pool.map(test,pairs))),"Read monitors")
    print("PASS",len(pairs),"monitors")


if __name__=="__main__":
    run()
