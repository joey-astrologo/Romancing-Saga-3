"""Independent opt-in link. Never reads an English ROM, patch or research result."""
import os
from pathlib import Path
import sys
from tempfile import TemporaryDirectory

from english import build, patch
from english.build import encoded, read
from english.replay import BOARD
from tools.cartridge import SHA256, fixture, require, sha, verify
from . import HERE, ROOT, OUT, NAME, ROM, PATCH, MEDIA, ENGLISH, LEDGER, START, STOP, ITEM_START, ITEM_STOP
from . import assembly, layout, rules

BML = BOARD.replace(b"size=0x2000",b"size=0x8000")
MANIFEST = "manifest.json"


def inputs():
    payloads = {str(p.relative_to(ROOT)):sha(p.read_bytes()) for p in HERE.rglob("*")
                if p.suffix in (".asm",".py",".json") and "tests" not in p.relative_to(HERE).parts}
    return dict(english=build.inputs("english"),enhanced=payloads)


def apply(clean,bps,target):
    verify(clean)
    require(patch.apply(clean,bps)==target,"Enhanced patch round trip")


def link(deps):
    stock = build.shared()
    rules.verify(stock)
    clean = fixture()
    require(stock==clean,"Rebuild the matching Japanese link")
    parts,english = layout.sections(stock)
    disabled,original = layout.Planner(parts).link(False)
    require(disabled==english and sha(encoded(original))==LEDGER,"Feature-off mismatch")
    plan = layout.Planner(parts)
    listing = assembly.install(plan,stock)
    image,ledger = plan.link()
    layout.audit(image,ledger,english,plan.changes)
    bps = patch.encode(clean,image)
    apply(clean,bps,image)
    used = sum(r["end"]-r["start"] for r in plan.changes if START<=r["start"]<STOP)
    outputs = {ROM:image,PATCH:bps,NAME+".sym":assembly.symbols(plan),
               NAME+".lst":listing.encode(),"board/program.rom":image,"board/"+NAME+".bml":BML}
    manifest = dict(profile="enhanced",features=assembly.FEATURES,schema=assembly.SCHEMA,
                    media=MEDIA,namespace=NAME,source=SHA256,control=ENGLISH,disabled=sha(disabled),
                    inputs=deps,ledger=ledger,changes=plan.changes,sha256=sha(image),
                    window=[START,STOP],used=used,item_window=[ITEM_START,ITEM_STOP],
                    item_bytes=sum(r["end"]-r["start"] for r in plan.changes
                                   if ITEM_START<=r["start"]<ITEM_STOP),symbols=plan.symbols,
                    files={k:sha(v) for k,v in outputs.items()})
    return {**outputs,MANIFEST:encoded(manifest)}


def verify_outputs(folder,deps):
    meta = read(folder/MANIFEST)
    require(meta["inputs"]==deps and meta["profile"]=="enhanced" and
            meta["disabled"]==ENGLISH and meta["source"]==SHA256 and
            meta["sha256"]==meta["files"][ROM],"Stale Enhanced build")
    require(set(meta["files"])=={ROM,PATCH,NAME+".sym",NAME+".lst","board/program.rom",
                                 "board/"+NAME+".bml"},"Unexpected artifact")
    for k,digest in meta["files"].items():
        require(sha((folder/k).read_bytes())==digest,"Changed output "+k)
    apply(fixture(),(folder/PATCH).read_bytes(),(folder/ROM).read_bytes())
    return meta


def publish(folder,files,deps):
    folder.mkdir(parents=True,exist_ok=True)
    with TemporaryDirectory(dir=folder) as tmp:
        for name,data in files.items():
            p = Path(tmp)/name
            p.parent.mkdir(parents=True,exist_ok=True)
            p.write_bytes(data)
        verify_outputs(Path(tmp),deps)
        require(deps==inputs(),"Concurrent input change")
        for name in files:
            target = folder/name
            require(target.resolve().is_relative_to(folder.resolve()),"Output outside private root")
            target.parent.mkdir(parents=True,exist_ok=True)
            if not target.exists() or target.read_bytes()!=files[name]:
                os.replace(Path(tmp)/name,target)


def main(mode):
    require(mode in ("link","check"),"Unknown build mode")
    require(OUT.resolve()==OUT,"Expected a private local directory")
    deps = inputs()
    if mode=="link":
        publish(OUT,link(deps),deps)
    else:
        # Reconstruct and compare in an empty isolated destination, without
        # replacing any existing result when an output is stale or incomplete.
        verify_outputs(OUT,deps)
        with TemporaryDirectory() as tmp:
            fresh = Path(tmp)
            files = link(deps)
            publish(fresh,files,deps)
            for k in files:
                require((fresh/k).read_bytes()==(OUT/k).read_bytes(),"Nondeterministic "+k)
    meta = verify_outputs(OUT,deps)
    print("PASS Enhanced",mode,meta["sha256"],meta["features"],meta["used"],"of",STOP-START,
          "bytes, feature-off English equal, BPS verified")


if __name__=="__main__":
    main(*sys.argv[1:])
