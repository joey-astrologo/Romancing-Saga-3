"""Rebuild in an empty project tree with an external fixture and isolated tools."""
import argparse
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile

from ..cartridge import require, sha, verify, input_path

ROOT = Path(__file__).resolve().parents[2]
PINS = ("wla-65816", "wla-spc700", "wlalink")


def normalized(name, data):
    """Exclude exactly the date comment in a WLALINK listing. Retain the banner."""
    if not name.endswith(".lst"):
        return data
    banner, stamp, rest = data.split(b"\n", 2)
    require(banner.startswith(b"; WLALINK ($VER:") and
            re.fullmatch(rb"; \d{4}-\d\d-\d\d \d\d:\d\d:\d\d", stamp),
            f"Unexpected listing header {name}")
    return banner+b"\n"+rest


def manifest(folder):
    m = json.loads((folder/"manifest.json").read_text())
    require(m.keys() == {"artifacts","keys","tools","inputs","rom"} and
            set(m["tools"]) == set(PINS) and set(m["keys"]) == {"opaque.o","main.o","data.o"},
            "Manifest schema changed")
    for name, digest in m["artifacts"].items():
        raw = (folder/name).read_bytes()
        require(sha(raw) == digest, f"Stale artifact {name}")
        m["artifacts"][name] = sha(normalized(name, raw))
    return m


def compare(old, new, full):
    m, n = manifest(old), manifest(new)
    require(m["rom"] == n["rom"] and m["inputs"] == n["inputs"], "Input mismatch")
    for key in m["artifacts"].keys() | n["artifacts"].keys():
        require(m["artifacts"].get(key) == n["artifacts"].get(key), f"Non-reproducible {key}")
    if m["tools"] == n["tools"]:
        require(m["keys"] == n["keys"], "Unexpected cache-key change")
    else:
        for k in PINS:
            require(m["tools"][k]["version"] == n["tools"][k]["version"], f"Wrong version {k}")
    names = ["progress.md", "progress.json"]
    if full:
        names.extend(["integration/coverage.md", "resources/coverage.md",
                      "resources/inventory.json", "resources/references.json", "resources/queue.json"])
        left, right = [json.loads((folder/"resources/accounting.json").read_text()) for folder in (old,new)]
        for d in (left, right):
            d.pop("evidence")  # Includes hashes of the individual captures.
        require(left == right, "Accounting delta, review live coverage and family checks")
    folders = list((new/"resources/extract").iterdir())
    require(len(folders) == 1, "Expected one fresh export")
    exported = sorted(f.relative_to(new) for f in folders[0].glob("*.json"))
    require(exported and exported == sorted(f.relative_to(old) for f in
            (old/"resources/extract"/folders[0].name).glob("*.json")), "Different export populations")
    for name in names+exported:
        require((old/name).read_bytes() == (new/name).read_bytes(), f"Different output {name}")
    return dict(files=len(m["artifacts"]), families=len(exported), tools=n["tools"],
                reference=m["tools"], full=full, rom=n["rom"])


def copy_captures(source,dest):
    """Transfer only keyed replay inputs. No links, objects, listings or reports."""
    require(source.is_dir() and source!=dest and source not in dest.parents,
            "Invalid REVIEW_CAPTURE_CACHE")
    count = 0
    for receipt in sorted(source.rglob("run.json")):
        directory = receipt.parent
        parts = directory.relative_to(source).parts
        if not parts or parts[0]=="phase6":
            continue
        if not (directory/"survey.tsv").is_file() or not (directory/"mesen.log").is_file():
            continue
        target = dest.joinpath(*parts)
        target.mkdir(parents=True,exist_ok=True)
        for filename in ("survey.tsv","mesen.log","state.mss","run.json"):
            item = directory/filename
            if item.is_file():
                require(item.resolve()==item,"Unexpected symlink in seeded captures")
                shutil.copyfile(item,target/filename)
        count += 1
    require(count,"No replay inputs in REVIEW_CAPTURE_CACHE")
    return count


def run(root, folder, full, python, tool_dir):
    original = input_path()
    data = original.read_bytes()
    verify(data)
    project = folder/"isolated project"
    project.mkdir()
    for name in ("src","analysis","tools","tests"):
        shutil.copytree(root/name, project/name, ignore=shutil.ignore_patterns("__pycache__","*.pyc"))
    for name in ("Makefile","linkfile"):
        shutil.copyfile(root/name,project/name)
    source = os.getenv("REVIEW_CAPTURE_CACHE")
    seeded = copy_captures(Path(source).expanduser().resolve(),project/"build") if source and full else 0
    for name in ("home","tmp","bin"):
        (folder/name).mkdir()
    stock = folder/"stock.sfc"
    stock.write_bytes(data)
    for name in PINS:
        exe = shutil.which(name, path=tool_dir)
        require(exe, f"Missing clean-room {name}")
        shutil.copy2(exe, folder/"bin"/name)
    # Make and Python are absolute. The standard build cannot find an emulator
    # through PATH. The full regression gets a separate explicit executable.
    env = dict(HOME=str(folder/"home"), TMPDIR=str(folder/"tmp"),
               PATH=str(folder/"bin")+os.pathsep+os.defpath, LANG="en_US.UTF-8",
               ROM=str(stock), PYTHONNOUSERSITE="1", PYTHONUNBUFFERED="1")
    if full and os.getenv("MESEN_BIN"):
        env["MESEN_BIN"] = str(Path(os.environ["MESEN_BIN"]).expanduser().resolve())
    # Make deduplicates the match prerequisite within a single invocation.
    # Force an independent second invocation to test object reuse.
    for args, cold, warm in [(["regression" if full else "match"], 3, 0),
                             (["repack","accounting" if full else "progress"], 0, 6 if full else 3)]:
        proc = subprocess.run([shutil.which("make"),"PYTHON="+python,*args], cwd=project,
                              env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
        require(proc.returncode==0, "Isolated verification failed\n"+proc.stdout[-2000:])
        require(proc.stdout.count(".o assembled") == cold and proc.stdout.count(".o reused") == warm,
                f"Unexpected object reuse in {args}\n"+proc.stdout[-1200:])
    require(stock.read_bytes() == original.read_bytes() == data == (project/"build/rs3.sfc").read_bytes(),
            "Isolation check changed cartridge bytes")
    result = compare(root/"build",project/"build",full)
    result["supplied_captures"] = seeded
    result["python"] = subprocess.check_output([python,"--version"], env=env, text=True).strip()
    return result


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--full",action="store_true")
    opts = p.parse_args()
    python = shutil.which(os.getenv("REVIEW_PYTHON") or sys.executable)
    require(python, "Missing review Python")
    with tempfile.TemporaryDirectory() as tmp:
        result = run(ROOT,Path(tmp).resolve(),opts.full,python,os.getenv("REVIEW_BIN") or None)
    out = ROOT/"build/phase6"
    out.mkdir(exist_ok=True)
    (out/("second.json" if opts.full else "clean.json")).write_text(json.dumps(result,indent=2,sort_keys=True)+"\n")
    print(f"PASS isolated build, symbols, {result['files']} artifacts and {result['families']} exports")
