"""Independent clean link with only the attested local input bundle."""
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
from tools.cartridge import fixture,require,sha
from .build import ROOT,OUT,read,encoded


def clean(python,binaries):
    local=ROOT/"local"
    local.mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(dir=local)as tmp:
        root=Path(tmp)
        for name in ("analysis","src","tools","english","translation","private/english"):
            source=ROOT/name
            shutil.copytree(source,root/name,ignore=shutil.ignore_patterns("audit","__pycache__","tests","*.sfc","*.ips"))
        for name in ("Makefile","linkfile"):
            shutil.copyfile(ROOT/name,root/name)
        (root/"stock.sfc").write_bytes(fixture())
        require(not (root/"english/audit").exists()and not (root/"build").exists(),"Dirty clean build")
        env=dict(PATH=binaries+os.pathsep+"/usr/bin:/bin:/usr/sbin:/sbin",HOME=tmp,TMPDIR=tmp,
                 PYTHONNOUSERSITE="1",LANG="C",ROM=str(root/"stock.sfc"))
        proofs=[]
        for mode in ("english","english","english-check"):
            subprocess.run(["make",mode,"PYTHON="+python],cwd=root,env=env,check=True)
            for name in ("rs3.sfc","english/english/rs3.sfc","english/english/rs3-en.bps"):
                output=(root/"build"/name).read_bytes()
                require(output==(ROOT/"build"/name).read_bytes(),"Independent build differs at "+name)
            folder=root/"build/english/english"
            m=read(folder/"manifest.json")
            proofs.append([m["sha256"],sha(encoded(m["ledger"])),m["inputs"]["compiler"]])
        require(proofs[0]==proofs[1]==proofs[2],"Isolated changes")
        main=read(OUT/"english/manifest.json")
        require(sha(encoded(main["ledger"]))==proofs[0][1],"Independent owners")
        return dict(sha256=proofs[0][0],ledger=proofs[0][1],compiler=proofs[0][2])


if __name__=="__main__":
    runs=[clean(sys.executable,os.environ["PATH"])]
    if os.environ.get("REVIEW_BIN"):
        runs.append(clean(os.environ["REVIEW_PYTHON"],os.environ["REVIEW_BIN"]))
        require(runs[0]["compiler"]!=runs[1]["compiler"],"Expected different toolchains")
    (OUT/"isolated.json").write_bytes(encoded(runs))
    print("Isolated builds",len(runs),runs[0]["sha256"])
