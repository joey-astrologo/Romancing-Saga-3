"""Generate 8 KiB controls from controller input. No path accepts a user save."""
from concurrent.futures import ThreadPoolExecutor
import os
from pathlib import Path

from english.exchange import ACTORS, ALT, WHEN
from english import replay
from research.c1 import inputs, read, save, encoded, sha, require
from tools.review import cores, exchange, platforms
from . import OUT
from .model import BANK, BLANK, IMPORT, Request, inspect_import
from .native import execution, program, snes
from .proof import reject


def capture(job):
    name,i,image = job
    at = WHEN[i] if name=="jp11" else ALT.get(i,WHEN[i])
    end = at+(2080 if i==7 else 790)
    controls = platforms.buttons(i,at,end)
    key = sha(encoded([sha(image),end,controls,*[sha(Path(f).read_bytes())
                       for f in (cores.WORKER,replay.__file__,os.environ["SFC_CORE"])]]))
    path = OUT/"controls"/key
    receipt = path.with_suffix(".json")
    if not (receipt.exists() and path.exists() and sha(path.read_bytes())==read(receipt)["digest"]):
        result = replay.run(image,end,controls,[at,end],[])
        raw = result["save"]
        require(result["core"]=="Snes9x" and len(raw)==BANK,"Wrong stock board")
        path.parent.mkdir(parents=True,exist_ok=True)
        path.write_bytes(raw)
        save(receipt,dict(digest=sha(raw),image=sha(image),core=result["binary"]))
    data = path.read_bytes()
    require(data[1]==(2 if i==7 else 0),"Cursor")
    for j in range(data[1]+1):
        record = exchange.stored(data,j)
        require(record[2]==ACTORS[i] and inspect_import(data,j,name)==record,"Stock mismatch")
    # The first bank is a protected canary. It is never a transaction source.
    media = data+BLANK*6
    request = Request(IMPORT,i%3,donor=data[1])
    reject(media,request)
    _,check = execution(snes(),request,media,False)
    require(path.read_bytes()==data,"Control changed")
    return dict(label=name,actor=ACTORS[i],slots=data[1]+1,fixture=key,digest=sha(data),
                refusal=check)


def main():
    program()
    jobs = [(label,i,image) for label,image in zip(("jp11","english"),inputs()[:2]) for i in range(8)]
    with ThreadPoolExecutor(4) as pool:
        results = list(pool.map(capture,jobs))
    save(OUT/"compatibility.json",results)
    print("PASS generated controls",len(results),"validated records",sum(r["slots"] for r in results))


if __name__=="__main__":
    main()
