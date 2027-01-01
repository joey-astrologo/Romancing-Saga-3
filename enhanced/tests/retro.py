"""Isolated playback with a strict 32 KiB board, parallel to the stock worker."""
import os
from pathlib import Path
import subprocess
import sys
import tempfile

from english.build import encoded, read
from tools.review import cores
from tools.cartridge import require, sha
from enhanced import MEDIA
from enhanced.build import BML
from .probe import image, ERASED

WORKER = Path(__file__).with_name("worker.py")


def play(end,buttons,marks=(),photos=(),*,seed=ERASED,raw=None,edits=None,core=None,mode=None,field=None,
         audio=False,vram=False,controller=None):
    raw = image() if raw is None else raw
    core = Path(core or cores.library()).resolve()
    require(core.is_file() and len(seed)==MEDIA and len(raw)==8388608 and
            0<end<=300000 and all(1<=t<=end for t in (*marks,*photos)),"Bad Enhanced replay")
    request = dict(end=end,buttons={n:1<<cores.KEYS.index(k) for n,k in buttons.items() if 0<=n<end},
                   snapshots=sorted(marks),pictures=sorted(photos),options={},board=mode,
                   fixtures=edits or {},field=field,audio=audio)
    worker = WORKER
    if controller:
        worker,request["controller"] = controller
    with tempfile.TemporaryDirectory() as temp:
        home = Path(temp).resolve()
        env = dict.fromkeys(("HOME","TMPDIR","XDG_CONFIG_HOME","XDG_DATA_HOME","XDG_CACHE_HOME"),str(home))
        env["PATH"] = os.defpath
        for name,data in (("seed",seed),("game.sfc",raw),("request.json",encoded(request))):
            (home/name).write_bytes(data)
        if mode in ("metadata","files"):
            (home/"game.bml").write_bytes(BML)
            (home/"program.rom").write_bytes(raw)
        result = subprocess.run([sys.executable,"-I","-B",worker,core],env=env,cwd=home,
                                stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=600)
        require(result.returncode==0,result.stdout[-1200:].decode(errors="replace"))
        require((home/"game.sfc").read_bytes()==raw and (home/"seed").read_bytes()==seed,"Changed input")
        report = read(home/"response.json")
        report.update(binary=sha(core.read_bytes()),rom=sha(raw),request=sha(encoded(request)),
                      save=(home/"result.srm").read_bytes())
        for field,prefix,times in (("ram","memory",marks),("video","frame",photos),("media","save",marks)):
            report[field] = {f:(home/f"{prefix}{f}").read_bytes() for f in times}
        if vram:
            report["vram"] = {f:(home/f"vram{f}").read_bytes() for f in marks}
        require(len(report["save"])==MEDIA,"Truncated file")
        return report
