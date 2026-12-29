"""Repeat a cold and warm production link without research or any old outputs."""
import os
from pathlib import Path
from shlex import quote
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory

from tools.cartridge import input_path, require, verify
from enhanced import ROOT, OUT
from enhanced.build import MANIFEST, inputs, verify_outputs


def run(folder):
    source = input_path()
    verify(source.read_bytes())
    project = folder/"new project"
    project.mkdir()
    for name in ("src","tools","analysis","english","translation","enhanced"):
        shutil.copytree(ROOT/name, project/name,
                        ignore=shutil.ignore_patterns("__pycache__","*.pyc","tests"))
    for name in ("Makefile","linkfile"):
        shutil.copyfile(ROOT/name, project/name)
    # Input allowlist deliberately excludes all references, prior builds and saves.
    private = Path("private/english")
    for sub in ("catalog","resources"):
        start = ROOT/private/sub
        for f in start.rglob("*.json"):
            dst = project/private/sub/f.relative_to(start)
            dst.parent.mkdir(parents=True,exist_ok=True)
            shutil.copyfile(f,dst)
    for name in ("edits.json","resources-edits.json"):
        p = ROOT/private/name
        if p.exists():
            shutil.copyfile(p,project/private/name)
    env = dict.fromkeys(("HOME","TMPDIR","XDG_CACHE_HOME","XDG_CONFIG_HOME","XDG_DATA_HOME"),str(folder))
    env.update(PATH=os.environ["PATH"],ROM=str(source),PYTHONNOUSERSITE="1")
    reference = verify_outputs(OUT,inputs())
    for stage in ("cold","warm"):
        subprocess.run(["make","enhanced","PYTHON="+quote(sys.executable)],cwd=project,env=env,check=True)
        for name in [MANIFEST,*reference["files"]]:
            require((project/"build/enhanced"/name).read_bytes()==(OUT/name).read_bytes(),
                    "Mismatch on "+stage+" build of "+name)
        print("PASS isolated",stage,"link and all Enhanced artifacts")


if __name__=="__main__":
    with TemporaryDirectory() as temp:
        run(Path(temp))
