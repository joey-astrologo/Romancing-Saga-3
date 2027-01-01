"""Build, exercise and export fresh private battle sessions. No release targets."""
import json
import os
from pathlib import Path
from tempfile import TemporaryDirectory, mkdtemp

from research import OUT, require
from tools.cartridge import sha
from . import audit, native, prototype, trials, verify

HOME = OUT/"battle-playtest"
LAUNCHERS = {"spells":"01-Wormhole.command", "physical":"02-No-spell.command",
             "delta":"03-Reverse-Delta.command"}


def export(images, seed):
    from enhanced.tests import media
    from research.maze import playtest, starts

    body = media.inspect(media.page(seed,0),0)
    xy = tuple(body[-768:-766])
    start = starts.Start(769,*xy,0)
    ports = playtest.controllers()
    root = playtest.ROOT
    require(root.resolve()==Path.cwd()/root,"Unexpected session root")
    root.mkdir(parents=True,exist_ok=True)
    folder = Path(mkdtemp(prefix="battles-",dir=root)).resolve()
    for key,filename in LAUNCHERS.items():
        path = playtest.export(key,images[key],seed,xy,episode=start,ports=ports)
        link = folder/filename
        link.symlink_to(os.path.relpath(path,folder))
        profile = path.parent/"profile"/playtest.PROFILE
        snes = json.loads((profile/"settings.json").read_text()).get("Snes",{})
        saves = list((profile/"Saves").glob("*.srm"))
        require(link.resolve(strict=True)==path and os.access(path,os.X_OK)
                and len(saves)==1 and saves[0].read_bytes()==seed
                and saves[0].with_suffix(".sfc").name==(path.parent.name+".sfc")
                and (path.parent/(path.parent.name+".sfc")).read_bytes()==images[key]
                and all(snes[k]==v for k,v in ports.items()), f"Private profile mismatch for {key}")
    return folder,sorted(ports)


def main():
    os.umask(0o077)
    base = prototype.baseline()
    rom, edits = prototype.link(base)
    evidence = audit.audit()
    eligible = prototype.eligibility(rom)
    require(eligible==evidence["managed_candidates"], "Enemy filters diverged")
    seed = native.extended_seed()
    print("Private 8I3b",sha(rom),flush=True)
    with TemporaryDirectory() as tmp:
        stage = Path(tmp)
        images,logs = trials.capture(rom,seed,stage,base)
        results = verify.verify(logs,eligible)
        folder,ports = export(images,seed)
        report = dict(rom=sha(rom),base=sha(base),edits=edits,seed=sha(seed),folder=str(folder),
                      ports=ports,launchers=LAUNCHERS,practice={k:sha(v) for k,v in images.items()},
                      setups=trials.SETUPS,observed=results,
                      traces={k:sha((stage/f"{k}.txt").read_bytes()) for k in logs})
        from .guide import render
        (stage/"report.json").write_text(json.dumps(report,indent=2)+"\n")
        (stage/"index.html").write_text(render(report))
        HOME.mkdir(parents=True,exist_ok=True)
        for data in sorted(stage.iterdir(),key=lambda p:p.name=="index.html"):
            (HOME/data.name).write_bytes(data.read_bytes())
    print(f"Verified {len(results)} cases. Continue with slot 1.")
    print(folder)
    print((HOME/"index.html").resolve())


if __name__=="__main__":
    main()
