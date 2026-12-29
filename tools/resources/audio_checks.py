"""Private IPL comparisons against both cartridges. Only driver events leave Mesen."""
import json
import os
from pathlib import Path
import subprocess
import tempfile

from tools.mesen import environment

from ..cartridge import require, sha, verify
from ..spc import program, walk, vector
from . import audio

ROOT = Path(__file__).resolve().parents[2]
SCRIPT = ROOT/"tests/mesen/spc.lua"


def observe(image,folder,refresh):
    exe = Path(os.getenv("MESEN_BIN") or "/Applications/Mesen.app/Contents/MacOS/Mesen").expanduser().resolve()
    key = [sha(f.read_bytes()) for f in (SCRIPT,exe,Path(__file__))]+[sha(image)]
    folder.mkdir(parents=True,exist_ok=True)
    meta,data = folder/"run.json",folder/"visit"
    if not refresh and meta.exists() and data.exists() and json.loads(meta.read_text())==[key,sha(data.read_bytes())]:
        return data.read_text()
    with tempfile.TemporaryDirectory() as tmp:
        home = Path(tmp).resolve()
        cart = home/"boot.sfc"
        cart.write_bytes(image)
        with (folder/"mesen.log").open("wb") as log:
            subprocess.run([exe,"--testrunner","--timeout=90",cart,SCRIPT],cwd=home,
                           env=environment(home),stdout=log,stderr=subprocess.STDOUT,
                           timeout=110,check=True)
        require(cart.read_bytes()==image,"SPC test cartridge changed")
        data.write_bytes((home/"visit").read_bytes())
    meta.write_text(json.dumps([key,sha(data.read_bytes())])+"\n")
    return data.read_text()


def reconcile(image,trace):
    lines = trace.splitlines()
    require(lines[0]=="entry 32" and lines[-1]=="end 3600","Missing SPC frames")
    for i,(p,dst) in enumerate(zip(audio.BOOT,audio.DEST)):
        n = vector(image,audio.BANK+p)
        require(lines[i+1]==f"block {p:04X} {dst:04X} {n:04X} 0",f"IPL block {i} mismatch")
    code = walk(program(image))
    seen,patches,writes = set(),[],set()
    for line in lines[7:-1]:
        op,pc,*args = line.split()
        p = int(pc,16)
        if op=="write":
            writes.add(p)
        elif op=="patch":
            patches.append(p)
        else:
            require(op=="pc" and p in code and p not in seen and
                    args==[f"{code[p].op:02X}"],f"SPC trace disagreement {pc}")
            seen.add(p)
    require(patches==[0xEC,0x3F] and writes=={p+d for p in (0x11BC,0x11C4,0x11CA,0x12A1,0x12A9)
                                            for d in (0,1)},"Unexpected transfer patches")
    require(len(seen)==2063,"Changed SPC execution coverage")
    return dict(frames=3600,first=32,starts=len(seen),operand_writes=len(writes),uploads=6,
                upload_bytes=sum(vector(image,audio.BANK+p) for p in audio.BOOT),
                coverage=sha(json.dumps(sorted(seen)).encode()))


def check(image,output,refresh=False):
    verify(image)
    linked = (output/"rs3.sfc").read_bytes()
    verify(linked)
    folder = output/"resources/spc"
    a,b = (observe(cart,folder/tag,refresh) for cart,tag in ((image,"original"),(linked,"rebuilt")))
    # Timer phasing can reorder first hits. Check both opcode sets and the
    # ordered transfer handshake independently, not the interleaving of PCs.
    report = reconcile(image,a)
    require(reconcile(linked,b)==report,"SPC upload or coverage disagreement")
    report["blocks"] = audio.inventory(image)
    (folder/"report.json").write_text(json.dumps(report,sort_keys=True,indent=2)+"\n")
    print(f"PASS six IPL uploads, {report['upload_bytes']} bytes, {report['starts']} SPC starts, both paths")


if __name__=="__main__":
    from ..cartridge import fixture
    check(fixture(),ROOT/"build")
