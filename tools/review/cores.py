"""Drive one isolated, explicitly selected libretro core per replay."""
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile

from ..cartridge import require, sha, verify

WORKER = Path(__file__).with_name("retro_worker.py")
KEYS = "b y select start up down left right a x l r".split()


def library():
    path = os.getenv("SFC_CORE")
    require(path, "Set SFC_CORE to a trusted local Snes9x libretro library")
    core = Path(path).expanduser().resolve()
    require(core.is_file(), "Missing SFC_CORE")
    return core


def run(image, end, buttons=None, snapshots=(), pictures=(), *, sram=None, options=None, core=None):
    verify(image)
    if sram is None:
        sram = bytes([255])*8192
    core = core or library()
    require(len(sram)==8192 and 0<end<=100000 and
            all(1<=f<=end for f in (*snapshots,*pictures)), "Replay bounds")
    keys = {t:1<<KEYS.index(name) for t,name in (buttons or {}).items()}
    require(all(0<=t<end for t in keys), "Input outside scenario")
    plan = dict(end=end,buttons=keys,snapshots=sorted(snapshots),pictures=sorted(pictures),options=options or {})
    with tempfile.TemporaryDirectory() as tmp:
        home = Path(tmp).resolve()
        cart = home/"game.sfc"
        cart.write_bytes(image)
        (home/"seed").write_bytes(sram)
        (home/"request.json").write_text(json.dumps(plan))
        env = dict(HOME=str(home), TMPDIR=str(home), XDG_CONFIG_HOME=str(home), XDG_DATA_HOME=str(home),
                   XDG_CACHE_HOME=str(home),PATH=os.defpath)
        p = subprocess.run([sys.executable,"-B","-I",WORKER,core],env=env,cwd=home,timeout=300,
                           stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
        require(p.returncode==0, f"Core failed ({p.returncode}) {p.stdout[-800:].decode(errors='replace')}")
        result = json.loads((home/"response.json").read_text())
        require(cart.read_bytes()==image and (home/"seed").read_bytes()==sram,"Changed replay input")
        result.update(binary=sha(core.read_bytes()),rom=sha(image))
        result["ram"] = {n:(home/f"memory{n}").read_bytes() for n in snapshots}
        result["vram"] = {n:(home/f"vram{n}").read_bytes() for n in snapshots if (home/f"vram{n}").exists()}
        result["video"] = {n:(home/f"frame{n}").read_bytes() for n in pictures}
        result["save"] = (home/"result.srm").read_bytes()
        return result


def pixels(result,t):
    """Normalize software frames to packed RGB5. Retain every visible pixel."""
    w,h,pitch,fmt = result["frames"][str(t)]
    data = result["video"][t]
    require(w in (256,512) and h in (224,239,240,448,478) and len(data)==pitch*h and
            fmt in (0,1,2) and w*(4 if fmt==1 else 2)<=pitch, "Unexpected video geometry")
    buf = bytearray()
    for y in range(h):
        row = memoryview(data)[y*pitch:(y+1)*pitch].cast("I" if fmt==1 else "H")
        for v in row[:w]:
            if fmt==1:
                buf.extend((v>>19&31,v>>11&31,v>>3&31))
            else:
                buf.extend((v>>(11 if fmt==2 else 10)&31,v>>(6 if fmt==2 else 5)&31,v&31))
    return bytes(buf)
