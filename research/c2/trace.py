"""Mesen write order, real reset, readback faults and CPU high-water marks."""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from struct import pack
import tempfile

from research.c1 import pages, native, read, require, save, sha
from . import HERE, OUT, model as m
from .fixtures import cases
from .native import program, cartridge, inspect


def run(case,pause=0,inject=0,offset=0,mask=1):
    seed,req = case.media,case.request
    pos = m.prepare(seed,req).start+offset if inject else 0
    image = cartridge(req,pause)
    symbols = program()[1]
    prefix = read(pages.HERE/"pages.lua").split("local frames=0")[0]
    params = dict(pause=pause,inject=inject,position=pos,mask=mask,
                  **{k:symbols[k] for k in ("BeginProof","EndProof","StepHit","InvalidationCheck")})
    script = prefix+"".join(f"local {k}={v}\n" for k,v in params.items())+read(HERE/"trace.lua")
    with tempfile.TemporaryDirectory() as tmp:
        p = Path(tmp).resolve()
        (p/"seed").write_bytes(seed)
        (p/"game.sfc").write_bytes(image)
        native.run(p,script)
        files = {n:(p/n).read_bytes() for n in ("boot","boot.srm","reset","reset.srm")}
        return files,read(p/"trace").splitlines(),sha(image)

# (injection checkpoint, offset, xor mask). -1 is just before invalidation readback.
FAULTS = {
    "stuck":(-1,4095,165), "header":(3,28,1), "stock":(4,80,128),
    "profiles":(5,3000,4), "extra":(6,4089,8), "crc":(7,4093,16),
    "inverse":(8,4094,32), "late":(9,3000,64), "marker":(10,4095,1),
}


def decode(lines):
    stores,steps,flips = [],[],[]
    start = end = None
    for row in lines:
        kind,*args = row.split()
        values = list(map(int,args))
        if kind=="store":
            a,v = values
            bank = a>>16
            require(0x31<=bank<=0x33 and 0x6000<=a%65536<0x8000,"Noncanonical write")
            stores.append(((bank-0x30)*m.BANK+a%m.BANK,v))
        elif kind=="stage":
            i,clock = values
            require(i==len(steps)+1 and len(stores)==list(m.STAGES.values())[i-1],"Stage order")
            steps.append(clock-start[0])
        elif kind=="inject":
            flips.append(values)
        elif kind=="begin":
            require(start is None and values[3:7]==[4660,22136,39612,8191],"Wrong caller")
            start = values
        elif kind=="end":
            require(end is None and values[2:]==start[2:],"Unrestored registers")
            end = values
        else:
            raise ValueError("Unexpected trace "+kind)
    require(start and all(b>a for a,b in zip([0]+steps,steps)),"Clock order")
    timing = dict(rate=start[2],checkpoints=steps)
    if end:
        timing.update(clocks=end[0]-start[0],cycles=end[1]-start[1])
    return stores,flips,timing


def verify(job):
    case,pause,mode = job
    args = FAULTS.get(mode,())
    files,lines,cart = run(case,pause,*args)
    seed,req = case.media,case.request
    tx = m.prepare(seed,req) if case.accept else None
    boundary = next(i for i,row in enumerate(lines) if row.startswith("boot "))
    stores,flips,timing = decode(lines[:boundary])
    reboot,extra,reload = decode(lines[boundary+1:-1])
    require(not reboot and not extra and not reload["checkpoints"] and "clocks" in reload,"Reset wrote")
    spans = []
    for tag,row in (("boot",lines[boundary]),("reset",lines[-1])):
        name,high,low = row.split()
        require(name==tag and int(high)==201 and 0x1f00<=int(low)<8192,"WRAM extent")
        spans.append(8192-int(low))
    stage = pause or (len(m.STAGES) if tx else 0)
    if args:
        at,offset,mask = args
        stage = 1 if at==-1 else 8 if at<9 else 10
    n = list(m.STAGES.values())[stage-1] if stage else 0
    if args and at==-1:
        n = 1
    wanted = list(tx.writes())[:n] if tx else []
    require(stores==wanted and len(timing["checkpoints"])==stage and
            ("clocks" in timing)==(not pause),"Store sequence or return mismatch")
    expected = tx.apply(seed,n) if tx else seed
    if args:
        pos = tx.start+offset
        old = expected[pos]
        require(flips==[[at,pos,old,old^mask]],"Missed injection")
        expected = expected[:pos]+bytes([old^mask])+expected[pos+1:]
        require(m.scan(expected)[req.dest].page==m.scan(seed)[req.dest].page,"Fault lost current copy")
    else:
        require(not flips,"Spurious fault")
    result = m.VERIFY_ERROR if args or pause else m.OK if tx else m.REFUSED
    inspect(files["boot"],seed,result,stage,not pause)
    readable = req.dest in m.SLOTS and m.scan(expected)[req.dest].page is not None
    inspect(files["reset"],expected,m.OK if readable else m.REFUSED,0)
    require(files["boot.srm"]==files["reset.srm"]==expected,"Persistence mismatch")
    return dict(case=case.name,pause=pause,fault=mode,image=cart,seed=sha(seed),output=sha(expected),
                stores=n,trace=sha(b"".join(pack("<HB",*s) for s in stores)),stack=spans,
                timing=timing,reload=reload,dp=202)


def check(job):
    try:
        return verify(job)
    except Exception as error:
        raise ValueError((job[0].name,*job[1:])) from error


def jobs():
    for case in cases():
        yield case,0,""
        if case.accept:
            for stage in range(1,len(m.STAGES)+1):
                yield case,stage,""
        if case.name in ("fork01","wrap0","chain-undo"):
            for name in FAULTS:
                yield case,0,name


def main():
    program()
    with ThreadPoolExecutor(5) as pool:
        results = list(pool.map(check,jobs()))
    save(OUT/"trace.json",dict(mesen=sha(native.mesen().read_bytes()),results=results))
    print("PASS",len(results),"Mesen resets,",sum(bool(r["pause"]) for r in results),
          "staged cuts,",sum(bool(r["fault"]) for r in results),"injected faults")


if __name__=="__main__":
    main()
