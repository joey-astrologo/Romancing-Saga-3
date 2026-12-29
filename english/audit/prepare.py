"""Isolate the user-provided reference compilers and historical test inputs."""
import os
from pathlib import Path
import shlex
import shutil
import subprocess
import sys
import tempfile

from tools.cartridge import fixture, require, sha
from .history import ROOT, OUT, REFERENCE, read, emit

REV = "b8eb57dd6e1341a9e07f32f64bff3b5530146ffd"
SCRIPTS = Path(__file__).parent.resolve()
DEFAULT_REFERENCE = ROOT/"private/reference"


def reference_input():
    return Path(os.environ.get("TRANSLATION_REFERENCE") or DEFAULT_REFERENCE).resolve()


def archive_source(source, temp):
    """Read the same commit from a portable private bundle or the original Git tree."""
    bundle = source/"translation.bundle"
    if bundle.exists():
        guarded(source, bundle.name)
        git = temp/"history.git"
        subprocess.run(["git","init","--quiet","--bare",git],check=True)
        subprocess.run(["git","-C",git,"bundle","unbundle",bundle],
                       stdout=subprocess.DEVNULL,check=True)
        source = git
    return subprocess.check_output(["git","-C",source,"archive",REV])


def release_files():
    for row in read(ROOT/"translation/history.json"):
        for pattern in ("RS3-English-{}.sfc","RS3-JP-v1.1-to-English-{}.ips"):
            yield "build/latest-build/"+pattern.format(row["name"])


def support_files():
    return read(ROOT/"translation/reference.json")


def guarded(source, relative):
    name = source/relative
    require(name.is_file() and name.resolve()==name, "Expected private input "+relative)
    return name


def stage(source):
    require(source.is_dir() and source not in OUT.parents and OUT not in source.parents, "Distinct source required")
    require(not REFERENCE.exists(), "Keep the existing reference. Use english-reference to verify it.")
    OUT.mkdir(parents=True,exist_ok=True)
    with tempfile.TemporaryDirectory(dir=OUT) as tmp:
        stage=Path(tmp)/"ref"
        stage.mkdir()
        # Archive only the pinned commit. Run no code from the user's checkout.
        archive=archive_source(source,Path(tmp))
        subprocess.run(["tar","-xf","-","-C",stage],input=archive,check=True)
        (stage/"roms").mkdir()
        (stage/"roms/japanese.smc").write_bytes(fixture())
        for file in release_files():
            (stage/file).parent.mkdir(parents=True,exist_ok=True)
            shutil.copyfile(guarded(source,file),stage/file)
        for file,digest in support_files().items():
            require(file.startswith("work/") and ".." not in Path(file).parts,"Unexpected input")
            data=guarded(source,file).read_bytes()
            require(sha(data)==digest, "Private reference digest "+file)
            (stage/file).parent.mkdir(parents=True,exist_ok=True)
            (stage/file).write_bytes(data)
        stage.rename(REFERENCE)


def isolated_runner(home):
    # Archived tools set HOME for their Lua inputs but do not know about
    # macOS Foundation's separate settings and battery path. Interpose only
    # at MESEN_BIN. Each invocation gets a distinct temporary profile.
    wrapper = Path(home)/"mesen-test"
    binary = Path(os.getenv("MESEN_BIN") or
                  "/Applications/Mesen.app/Contents/MacOS/Mesen").expanduser().resolve()
    command = [sys.executable,"-I","-B","-c","""
import os, runpy, sys, tempfile
from pathlib import Path
helper, root, program = sys.argv[1:4]
profile = Path(tempfile.mkdtemp(dir=root))
env = runpy.run_path(helper)["environment"](profile)
env["HOME"] = os.environ["HOME"]
os.execve(program,[program,*sys.argv[4:]],env)
""",str(ROOT/"tools/mesen.py"),str(Path(home).resolve()),str(binary)]
    wrapper.write_text('#!/bin/sh\nexec '+shlex.join(command)+' "$@"\n')
    wrapper.chmod(0o700)
    return str(wrapper.resolve())


def launch(name,*args):
    require(name in ("reference","trace","early","producers","middle","bridge","collect","labels","rowan","campaign","scenes","business","consumer","systems"),
            "Unrecognized reference job")
    require(REFERENCE.is_dir() and REFERENCE.resolve()==REFERENCE,"Prepare the reference first")
    with tempfile.TemporaryDirectory(dir=OUT) as home:
        env=dict(HOME=home,TMPDIR=home,LANG="en_US.UTF-8",PATH=os.environ["PATH"],
                 PYTHONUNBUFFERED="1",PYTHONNOUSERSITE="1")
        import PIL
        env["PYTHONPATH"]=str(Path(PIL.__file__).resolve().parents[1])
        env["MESEN_BIN"]=isolated_runner(home)
        cmd=[sys.executable,"-B","-c","import runpy, sys; runpy.run_path(sys.argv.pop(1),run_name='__main__')",
             SCRIPTS/(name+".py"),OUT,*args]
        subprocess.run(cmd,cwd=REFERENCE,env=env,check=True)


if __name__=="__main__":
    if sys.argv[1:]==["stage"]:
        stage(reference_input())
    else:
        launch(*sys.argv[1:])
