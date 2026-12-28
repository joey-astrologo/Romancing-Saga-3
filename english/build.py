"""Link the English variant against a separately verified Japanese assembly."""
from collections import Counter
import json
import os
from pathlib import Path
import sys
import tempfile

from tools.cartridge import SIZE, require, sha, verify
from .layout import Layout, TOTAL, validate

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT/"build/english"


def read(file):
    return json.loads(file.read_text(encoding="utf8"))


def encoded(obj):
    return (json.dumps(obj,sort_keys=True,separators=(",",":"))+"\n").encode()


def protected():
    for pc,n,kind,*_ in read(ROOT/"analysis/dispositions.json")["intervals"]:
        if kind == "audio":
            pos = int(pc.replace(":",""),16)-0xC00000
            yield pos,pos+n
    for row in read(ROOT/"analysis/ownership.json"):
        if row["kind"] in ("spc","spc_table","vectors"):
            yield int(row["start"],16),int(row["end"],16)


def shared():
    stock = (ROOT/"build/rs3.sfc").read_bytes()
    verify(stock)
    return stock


def inputs(profile):
    if profile=="english":
        from .resources import dependencies
        return dict(dependencies(),stock=sha(shared()),
                    dispositions=sha((ROOT/"analysis/dispositions.json").read_bytes()),
                    ownership=sha((ROOT/"analysis/ownership.json").read_bytes()))
    files = ["analysis/ownership.json","analysis/dispositions.json",
             "english/layout.py","english/build.py","build/rs3.sfc"]
    require(profile=="mapping","Unknown language profile")
    return {name:sha((ROOT/name).read_bytes()) for name in sorted(files)}


def audit(stock,image,ledger):
    validate(image,stock)
    cursor = 0
    totals = Counter()
    for start,end,name,kind,source,digest in ledger:
        require(cursor==start<end<=TOTAL and start>>16==(end-1)>>16, "Missing owner or overlap")
        part = image[start:end]
        require(sha(part)==digest, f"Changed section {name}")
        if kind=="shared":
            require(source==start%SIZE and part==stock[source:source+len(part)],"Shared range mismatch")
        totals[name if kind=="shared" else kind] += end-start
        cursor=end
    require(cursor==TOTAL,"Incomplete manifest")
    for a,b in protected():
        require(0<=a<b<=SIZE and image[a:b]==stock[a:b],f"Protected data {a:06X}")
    return dict(totals)


def compose(profile,stock):
    layout = Layout(stock,protected())
    if profile=="english":
        from .catalog import overrides
        from .resources import link,changes
        from tools.build import toolchain
        return link(layout,overrides(),changes(),toolchain())
    require(profile=="mapping","Unknown profile")
    return layout.link()


def check(profile,stock,deps):
    folder = OUT/profile
    manifest = read(folder/"manifest.json")
    image = (folder/"rs3.sfc").read_bytes()
    require(manifest["profile"]==profile and manifest["inputs"]==deps and
            manifest["sha256"]==sha(image),"Stale or damaged English build")
    require(audit(stock,image,manifest["ledger"])==manifest["sizes"],"Accounting mismatch")
    return manifest


def build(profile,mode):
    require(mode in ("fresh","link","check","compare"),"Invalid operation")
    stock = shared()
    deps = inputs(profile)
    folder = OUT/profile
    if mode in ("check","compare") or (mode=="link" and (folder/"manifest.json").exists()
                                       and read(folder/"manifest.json")["inputs"]==deps):
        manifest = check(profile,stock,deps)
        if mode=="compare":
            image,ledger = compose(profile,stock)
            require(ledger==manifest["ledger"] and image==(folder/"rs3.sfc").read_bytes(),
                    "Independent link differs")
        phase = "Verified"
    else:
        image,ledger = compose(profile,stock)
        manifest = dict(profile=profile,inputs=deps,sha256=sha(image),ledger=ledger,
                        sizes=audit(stock,image,ledger))
        folder.mkdir(exist_ok=True,parents=True)
        with tempfile.TemporaryDirectory(dir=folder) as tmp:
            files = {"rs3.sfc":image,"manifest.json":encoded(manifest)}
            for name,data in files.items():
                (Path(tmp)/name).write_bytes(data)
            require(deps==inputs(profile),"Changed source during link")
            for name in files:
                os.replace(Path(tmp)/name,folder/name)
        check(profile,stock,deps)
        phase = "Linked"
    print(phase,profile,manifest["sha256"],manifest["sizes"])


if __name__=="__main__":
    build(*sys.argv[1:])
