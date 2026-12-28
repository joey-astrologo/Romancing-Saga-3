"""Exercise hardware page decoding, reset, persistence and ExHiROM reads."""
from concurrent.futures import ThreadPoolExecutor
from functools import lru_cache
import hashlib
import os
from pathlib import Path
import subprocess
import sys
import tempfile

from english.replay import BOARD
from . import HERE, OUT, WINDOWS, read, require, save, sha
from .native import START, STOP, cart, code, environment, mesen, run

PAGE = 8192
SAMPLES = range(0x400000,0x7e0000,1024)
# Exercise all four logical pages, even on deliberately narrower boards.
PORTS = [0x20,0x30,0xa0,0xb0]


def pattern(tag):
    return hashlib.shake_256(("8C1-"+tag).encode()).digest(4*PAGE)


def move(bank,x,dest,y,n=PAGE):
    return f"ldx.w #${x:04x}\nldy.w #${y:04x}\nlda.w #${n-1:04x}\nmvn ${bank:02x},${dest:02x}\n"


@lru_cache(None)
def program(stage):
    body = START
    for i in range(4):
        body += move(0x30+i,0x6000,0x7e,PAGE*(1+i))
    if stage in ("fill","rewrite"):
        for i in (range(4) if stage=="fill" else [2]):
            body += move(0xd0,i*PAGE,0x30+i,0x6000)
    for i in range(4):
        body += move(0x20+i,0x6000,0x7f,i*PAGE)
        body += move(0xb0+i,0x6000,0x7f,(4+i)*PAGE)
    # Remaining aliases, first and last words. Distinguish address decode from buffer size.
    ports = [g+i for g in PORTS for i in range(16)]
    for i,k in enumerate(ports):
        for j,x in enumerate((0x6000,0x7ffe)):
            body += f"lda.l ${k:02x}{x:04x}\nsta.l ${0x7ec000+4*i+j*2:06x}\n"
    samples = "".join(f"lda.l ${p:06x}\nsta.l ${0x7ea000+2*i:06x}\n" for i,p in enumerate(SAMPLES))
    tail = move(0x7e,0xa000,0x30,0x6000,len(SAMPLES)*2) if stage=="report" else ""
    if stage=="report":
        # For cores with no memory handles, export ROM words and three full
        # window comparison flags through the only observable bus, save.ram.
        tail += "lda.l $307ffc\ninc a\nsta.l $307ffc\n"
        for i,(a,b) in enumerate(WINDOWS):
            tail += f"""ldx.w #$0000
ldy.w #$0000
Loop{i}:
lda.l ${a:06x},x
cmp.l ${0xd20000+i*65536:06x},x
beq Next{i}
iny
Next{i}:
inx
inx
cpx.w #${b-a:04x}
bne Loop{i}
tya
sta.l ${0x307f00+i*2:06x}
"""
    return {0x8000:code(0x8000,body+"jml $c10000"),0x10000:code(0,samples+tail+STOP),
            0x100000:pattern(stage)}


@lru_cache(None)
def window():
    body = START
    cursor = 0
    for a,b in WINDOWS:
        while a<b:
            n = min(b-a,65536-cursor%65536)
            body += move(a>>16,a&65535,0x7e+(cursor>>16),cursor%65536,n)
            a += n
            cursor += n
    # No stack needed, signature placed beyond the complete copy.
    return {0x8000:code(0x8000,body+STOP.replace("7e1ff0","7ffff0"))}


def board(size):
    require(size in (PAGE,2*PAGE,4*PAGE) and BOARD.count(b"size=0x2000")==1,"Bad board")
    return BOARD.replace(b"size=0x2000",f"size={size:#x}".encode())


def boot(core,mode,image,seed,override=None,keys=None):
    with tempfile.TemporaryDirectory() as tmp:
        p = Path(tmp).resolve()
        (p/"seed").write_bytes(seed)
        (p/"game.sfc").write_bytes(image)
        if keys:
            save(p/"buttons.json",keys)
        if mode=="mesen":
            run(p,read(HERE/"pages.lua"))
            info = dict(core="Mesen",ram=len(seed))
        else:
            if mode in ("metadata","files"):
                (p/"game.bml").write_bytes(board(override or len(seed)))
                (p/"program.rom").write_bytes(image)
            proc = subprocess.run([sys.executable,"-I","-B",HERE/"worker.py",core,mode],
                                  cwd=p,env=environment(p),capture_output=True,timeout=60)
            require(proc.returncode==0,str(proc.returncode)+" "+(proc.stdout+proc.stderr)[-500:].decode(errors="replace"))
            info = read(p/"result.json")
        require((p/"seed").read_bytes()==seed and (p/"game.sfc").read_bytes()==image,"Input modified")
        names = {"files":["save.ram"],"native":["game.srm"]}.get(mode,["boot","boot.srm","reset","reset.srm"])
        if keys:
            names = names[:2]
        return info,{name:(p/name).read_bytes() for name in names}


def after(seed,stage):
    data = bytearray(seed)
    for i in (range(4) if stage=="fill" else [2] if stage=="rewrite" else []):
        start = i*PAGE%len(seed)
        data[start:start+PAGE] = pattern(stage)[i*PAGE:(i+1)*PAGE]
    return bytes(data)


def inspect(memory,image,before,expected):
    require(len(memory)==131072 and memory[0x1ff0:0x1ff2]==b"\xc1\x5a","Incomplete native probe")
    require(memory[PAGE:5*PAGE]==before*(4*PAGE//len(before)), "Read-before-write page mismatch")
    copy = expected*(4*PAGE//len(expected))
    require(memory[65536:]==copy*2, "Decoded page alias or data mismatch")
    edges = b"".join(copy[i:i+2]+copy[i+PAGE-2:i+PAGE] for i in range(0,len(copy),PAGE))
    require(memory[0xc000:0xc100]==edges*16,"Port/boundary mismatch")
    return [p for i,p in enumerate(SAMPLES) if memory[0xa000+2*i:0xa002+2*i]!=image[p:p+2]]


def check(job):
    label,core,mode,size = job
    evidence = dict(mode=mode,size=size,binary=sha(core.read_bytes()),stages={})
    seed = pattern("seed")[:size]
    files = mode in ("files","native")
    for stage in ("fill","rewrite","read","report" if files else "windows"):
        parts = dict(window() if stage=="windows" else program(stage))
        if stage=="report":
            from . import variant
            for i,(a,b) in enumerate(WINDOWS):
                parts[0x120000+i*65536] = variant(3)[a:b]
            seed = bytes(size)
        image = cart(parts,size)
        expected = after(seed,stage)
        info,data = boot(core,mode,image,seed)
        evidence["info"] = info
        if files:
            seed = next(iter(data.values()))
            if stage=="report":
                require(len(seed)==size and seed[0x1ffc:0x1ffe]==b"\x02\x00" and
                        seed[0x1f00:0x1f06]==bytes(6),"File reset or window check")
                evidence["misses"] = {"report":[p for i,p in enumerate(SAMPLES)
                                                if seed[2*i:2*i+2]!=image[p:p+2]]}
            else:
                require(seed==expected, "Board file mismatch")
        else:
            require(info["ram"]==size, "Wrong size")
            for name,prior in (("boot",seed),("reset",expected)):
                require(data[name+".srm"]==expected, stage+" backing store changed")
                if stage=="windows":
                    raw = b"".join(image[a:b] for a,b in WINDOWS)
                    require(data[name][0x1fff0:0x1fff2]==b"\xc1\x5a" and
                            data[name][:len(raw)]==raw, "Candidate MVN mismatch")
                else:
                    bad = inspect(data[name],image,prior,expected)
                    evidence.setdefault("misses",{})[stage+"-"+name] = bad
            seed = data["reset.srm"]
        evidence["stages"][stage] = dict(image=sha(image),files={k:sha(v) for k,v in data.items()})
        save(OUT/"pages"/label/f"{size}.json",evidence)
    return evidence


def cores():
    yield "mesen",mesen(),"mesen"
    require("SFC_CORE" in os.environ,"Set SFC_CORE to Snes9x")
    for var in ("SFC_CORE","BSNES_CORE"):
        if var in os.environ:
            yield var.split("_")[0].lower(),Path(os.environ[var]).resolve(),"auto" if var=="SFC_CORE" else "native"
    acc = Path(os.environ["ACCURACY_CORE"]).resolve()
    for flavor in ("accuracy","balanced","performance"):
        core = acc if flavor=="accuracy" else acc.with_name("bsnes2014_"+flavor+"_libretro"+acc.suffix)
        if flavor!="accuracy" and not core.exists():
            continue
        for mode in ("auto","metadata","files"):
            yield flavor+"-"+mode,core,mode


def verify_map(label,misses):
    # Automatic 2014 map is a deliberate negative control on these builds.
    expected = [p for p in SAMPLES if p>=0x700000 and p%65536<32768] if label.endswith("-auto") else []
    require(misses and all(bad==expected for bad in misses.values()), "Reassess mapper "+label)


def negative():
    # Ask a real loader to reconcile a 32 KiB header with an 8 KiB board.
    core = Path(os.environ["ACCURACY_CORE"]).resolve()
    seed = pattern("seed")
    image = cart(program("fill"),4*PAGE)
    info,data = boot(core,"metadata",image,seed[:PAGE],override=PAGE)
    require(info["ram"]==PAGE and data["boot.srm"]==pattern("fill")[3*PAGE:],
            "Small-board alias not reproduced")
    try:
        inspect(data["boot"],image,seed,pattern("fill"))
    except ValueError as exc:
        require("page mismatch" in str(exc),"Wrong alias failure")
        save(OUT/"negative.json",dict(reason=str(exc),header=4*PAGE,board=info["ram"],image=sha(image)))
        return
    raise ValueError("Accepted mismatched board")


def main():
    negative()
    jobs = [(*c,n*PAGE) for c in cores() for n in (1,2,4)]
    def test(job):
        try:
            item = check(job)
            misses = sorted(set(len(v) for v in item.get("misses",{}).values()))
            print(job[0],job[3],item["info"],"misses",misses,flush=True)
            return item
        except Exception as exc:
            print("ERROR",job[0],job[3],str(exc)[:350],flush=True)
    with ThreadPoolExecutor(4) as pool:
        result = dict(zip([j[0]+"/"+str(j[3]) for j in jobs],pool.map(test,jobs)))
    save(OUT/"pages.json",result)
    require(all(result.values()),"Incomplete SRAM probes")
    for key,item in result.items():
        verify_map(key.split("/")[0],item["misses"])
    print("PASS",len(result),"board/size pairs and undersized board control")


if __name__=="__main__":
    main()
