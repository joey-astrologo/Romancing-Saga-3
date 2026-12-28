"""Variant-aware controller replays via the existing isolated libretro worker."""
import os
from pathlib import Path
import subprocess
import sys
import tempfile

from tools.cartridge import require, sha
from tools.review import cores, platforms
from .build import OUT, encoded, read, shared
from .layout import validate


BOARD=b"""cartridge region=NTSC
  rom name=program.rom size=0x800000
  ram name=save.ram size=0x2000
  map id=rom address=00-3f:8000-ffff base=0x400000
  map id=rom address=40-7d:0000-ffff base=0x400000
  map id=rom address=80-bf:8000-ffff mask=0xc00000
  map id=rom address=c0-ff:0000-ffff mask=0xc00000
  map id=ram address=20-3f,a0-bf:6000-7fff mask=0xe000
"""


def run(image, end, buttons, marks, photos, *, seed=None, library=None, board=None):
    core = Path(library or cores.library()).resolve()
    require(core.is_file() and 0 < end <= 300000, "Invalid replay")
    require(all(1 <= n <= end for n in (*marks,*photos)) and all(0<=n<end for n in buttons),
            "Frame outside replay")
    if seed is None:
        seed = bytes([255])*8192
    require(len(seed)==8192, "Save size")
    keys = {n:1<<cores.KEYS.index(key) for n,key in buttons.items()}
    request = dict(end=end,buttons=keys,snapshots=sorted(marks),pictures=sorted(photos),options={})
    with tempfile.TemporaryDirectory() as tmp:
        home = Path(tmp).resolve()
        env = dict.fromkeys(("HOME","TMPDIR","XDG_CONFIG_HOME","XDG_DATA_HOME","XDG_CACHE_HOME"),str(home))
        env["PATH"] = os.defpath
        for name,data in (("seed",seed),("game.sfc",image),("request.json",encoded(request))):
            (home/name).write_bytes(data)
        if board:
            require(len(image)==8388608,"Expected ExHiROM")
            request["board"]=board
            (home/"request.json").write_bytes(encoded(request))
            (home/"game.bml").write_bytes(BOARD)
            (home/"program.rom").write_bytes(image)
        result = subprocess.run([sys.executable,"-I","-B",cores.WORKER,core],env=env,cwd=home,
                                stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=600)
        require(result.returncode==0,result.stdout[-1200:].decode(errors="replace"))
        require((home/"game.sfc").read_bytes()==image and (home/"seed").read_bytes()==seed,
                "Input changed during replay")
        if board:
            require((home/"program.rom").read_bytes()==image and (home/"game.bml").read_bytes()==BOARD,
                    "Board bundle changed")
        report = read(home/"response.json")
        report.update(binary=sha(core.read_bytes()),rom=sha(image),request=sha(encoded(request)),
                      save=(home/"result.srm").read_bytes())
        for field,prefix,times in (("ram","memory",marks),("video","frame",photos),("vram","vram",marks)):
            report[field] = {f:(home/f"{prefix}{f}").read_bytes() for f in times
                             if field!="vram" or (home/f"vram{f}").exists()}
        return report


def fingerprint(data):
    evidence = dict(data)
    evidence["save"] = sha(data["save"])
    for field in ("ram","video","vram"):
        evidence[field] = {f:sha(blob) for f,blob in data[field].items()}
    return evidence


def test_layout():
    stock = shared()
    image = (OUT/"mapping/rs3.sfc").read_bytes()
    validate(image,stock)
    end = 9880
    times = (60,180,600,3000,7800,8120,end)
    keys = platforms.buttons(7,7800,end)
    first,second = [run(game,end,keys,times,times) for game in (stock,image)]
    require(first["save"][:2]==b"\xff\x02", "Room route failed")
    for i in range(3):
        platforms.ex.stored(first["save"],i)
    platforms.field(first,7800,"room")
    for field in ("save","ram","video","vram"):
        require(first[field]==second[field],"Expanded mapping changed "+field)
    evidence = [fingerprint(data) for data in (first,second)]
    (OUT/"mapping/play.json").write_bytes(encoded(evidence))
    print("PASS",first["core"],end,"controller frames, room, menu, three saves and",len(times),"snapshots")


if __name__=="__main__":
    test_layout()
