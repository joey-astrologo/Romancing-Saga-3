"""Continue past the timed 401 snapshot to compare persistent outcomes."""
import sys

from tools import survey, routes
from .build import ROOT, OUT, shared
from .pilot import reference


def capture(label):
    folder=OUT/"arrest"/label
    folder.mkdir(exist_ok=True,parents=True)
    script=folder/"route.lua"
    start=7800 if label=="jp" else 7920
    script.write_text((ROOT/"tests/mesen/routes.lua").read_text()+f"\nlocal start={start}\n"+
                      (ROOT/"english/wait.lua").read_text())
    cart=shared() if label=="jp" else reference() if label=="bb" else (OUT/label/"rs3.sfc").read_bytes()
    text=survey._capture(cart,script,folder,scenario="arrest",timeout=240)
    events,pics=routes.read(text,"arrest",13200)
    print(label,[hex(r[2]) for r in events if r[1]=="event"][-6:],events[-1],flush=True)
    return events,pics


if __name__=="__main__":
    for label in sys.argv[1:]:
        capture(label)


def compare(label):
    from tools.cartridge import require, sha
    from .build import encoded
    results={}
    common=[]
    for tag in ("jp","bb",label):
        events,pics=capture(tag)
        status=[r for r in events if r[1]=="status"]
        clock=9800 if tag=="jp" else 9920
        step,=[r[2:] for r in status if r[0]==clock]
        require(step[:6]==(1,0x40d,607,112,184,3) and step[6:]==(
                (64,0,1,0,0,0) if tag=="jp" else (0,1,0,0,0,0)), "Wrong interim window")
        last=status[-1][2:]
        require(last==(0,0x40d,599,440,136,3,0,0,0,0,0,0),"Arrest did not complete")
        require([r[2] for r in events if r[1]=="event"][-3:]==[0x400,0x401,0x40d],"Wrong arrest chain")
        data=[r[1:] for r in events if r[1] in ("party","flags")]
        require(len(data)==2,"Missing persistence sample")
        common.append(data)
        results[tag]=dict(last_fetch=max(r[0] for r in events if r[1]=="fetch"),
                          screen=sha(pics["interim"]),interim=step,final=last,state=sha(encoded(data)))
    require(common[0]==common[1]==common[2],"Party, bag or flags differ after 40D")
    (OUT/label/"arrest.json").write_bytes(encoded(results))
