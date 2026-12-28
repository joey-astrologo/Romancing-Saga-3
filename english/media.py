"""Cross-check all three versions using the original Mesen save service hooks."""
from tools import survey,routes,persistence
from tools.cartridge import require,sha
from .build import OUT,ROOT,encoded
from .trials import carts

BASE=OUT/"media"


def probe(side,topic,case,frames,**kwargs):
    source=ROOT/"tests/mesen"
    folder=BASE/side/topic/case
    body=(source/(topic+".lua")).read_text()
    if side!="japanese" and topic=="room":
        # Wait for control after the longer opening, preserving the relative
        # checkpoint clock in persistence.lua on resume.
        folder=folder/"8100"
        frames+=300
        body=body.replace("7800","8100").replace("7801","8101")
    folder.mkdir(exist_ok=True,parents=True)
    script=folder/"probe.lua"
    script.write_bytes((source/"routes.lua").read_bytes()+b"\n"+body.encode())
    trace=survey._capture(carts()[side],script,folder,scenario=case,timeout=240,**kwargs)
    return routes.read(trace,case,frames)[0]


def check():
    runs={}
    for side,cart in carts().items():
        room=probe(side,"room","katarina",7801,save=True)
        t=7800 if side=="japanese" else 8100
        require(room==[(t,"room",7,0,0x25f,296,112,100)],"Cold checkpoint")
        seed=(BASE/side/"room/katarina"/("" if t==7800 else "8100")/"state.mss").read_bytes()
        rows=probe(side,"persistence","write",9880,seed=seed)
        raw,result=persistence.inspect(cart,"write",rows,persistence.BLANK)
        runs[side]=dict(write=result,digest=sha(raw))
        print(side,"wrote",sha(raw),flush=True)
        for case,data in persistence.readers(raw):
            rows=probe(side,"persistence",case,750,sram=data)
            _,runs[side][case]=persistence.inspect(cart,case,rows,data)
    require(runs["english"]==runs["blackberry"],"Mismatch in Mesen persistence")
    (BASE/"report.json").write_bytes(encoded(runs))
    print("PASS three cold starts, save, cancel, overwrite and 21 restarts")


if __name__=="__main__":
    check()
