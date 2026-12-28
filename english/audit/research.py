"""Reproduce the original research database in a fresh copy of the pinned tools."""
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

from tools.cartridge import SHA256, require
from tools.review.storage import PRIVATE, digest
from .history import read
from .prepare import archive_source, guarded


def rebuild():
    reference = PRIVATE / "reference"
    report = read(guarded(reference, "work/report.json"))
    with tempfile.TemporaryDirectory() as temp:
        home = Path(temp).resolve()
        project = home / "translation"
        project.mkdir()
        subprocess.run(["tar", "-xf", "-", "-C", project], check=True,
                       input=archive_source(reference, home))
        for name, row in report["inputs"].items():
            path = Path(name)
            require(path.parts[0] == "roms" and ".." not in path.parts, "Unexpected input path")
            if path.parts[1] == "remaster":
                source = path.relative_to("roms")
            elif row["sha256"] == SHA256:
                source = "roms/rs3-jp-v1.1.sfc"
            else:
                source = Path("roms/comparison") / path.name
            dest = project / path
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(guarded(PRIVATE, str(source)), dest)
            require(digest(dest) == row["sha256"], "Changed research input " + name)
        env = dict(HOME=temp, TMPDIR=temp, PATH=os.defpath, PYTHONNOUSERSITE="1")
        subprocess.run([sys.executable, "-B", "-m", "tools.build"], cwd=project, env=env, check=True)
        for name in ("work/rs3.sqlite", "work/report.json"):
            require(digest(project / name) == digest(guarded(reference, name)), "Changed " + name)
        print("PASS original research database and report reproduced byte for byte")


if __name__ == "__main__":
    rebuild()
