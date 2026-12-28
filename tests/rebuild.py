"""Private regression. Mutate only fresh copies of inputs and source."""
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import time


ROOT = Path(__file__).resolve().parents[1]
EXPECTED = "3efa91f18cc6cd012bc213ff421813c113df51e62f68180cc54c782f21616897"


def check(ok, message):
    if not ok:
        raise ValueError(message)


def project(path):
    path.mkdir()
    for directory in ("src", "analysis", "tools"):
        shutil.copytree(ROOT / directory, path / directory)
    shutil.copyfile(ROOT / "linkfile", path / "linkfile")
    return path


def invoke(path, rom, action="match", fail=None):
    start = time.perf_counter()
    run = subprocess.run([sys.executable, "-B", "-m", "tools.build", action],
                         env=dict(os.environ, ROM=str(rom)), cwd=path,
                         stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, timeout=90)
    if fail:
        check(run.returncode != 0 and fail in run.stdout, f"Expected {fail}: {run.stdout}")
    else:
        check(run.returncode == 0, run.stdout)
        print(f"  {path.name} {action} {time.perf_counter()-start:.3f}s")
    return run.stdout


def main():
    original = Path(os.environ["ROM"]).expanduser().resolve()
    data = original.read_bytes()
    check(hashlib.sha256(data).hexdigest() == EXPECTED, "Wrong input")
    with tempfile.TemporaryDirectory() as temp:
        tmp = Path(temp)
        first, other = project(tmp / "first build"), project(tmp / "second build")
        rom = tmp / "private input.sfc"
        for altered, reason in [(bytes(512)+data, "headerless"), (data[:-1], "headerless"),
                                (data+data, "headerless"), (data[:0xFFDB]+b"\0"+data[0xFFDC:], "SHA-256"),
                                (bytes([data[0]^1])+data[1:], "SHA-256")]:
            rom.write_bytes(altered)
            invoke(first, rom, fail=reason)
            check(not (first / "build").exists(), "Rejected input reached extraction")
        rom.write_bytes(data)
        out = first / "build"
        for path in (first, other):
            check(invoke(path, rom).count(".o assembled") == 3, "Expected cold assembly")
            check((path / "build/rs3.sfc").read_bytes() == data, "Cold build differs")
        check(invoke(first, rom).count(".o reused") == 3, "Expected warm cache")
        for artifact in ("rs3.sfc", "rs3.sym", "archive.json", "data.json", "resources.json", "resource-report.json", "pilot.json", "progress.json", "progress.md"):
            check((out / artifact).read_bytes() == (other / "build" / artifact).read_bytes(),
                  f"Unstable output {artifact}")
        invoke(first, rom, "progress")
        # Reports can be regenerated. Missing inputs to the audit cannot.
        (out / "progress.md").unlink()
        invoke(first, rom, "progress")
        check((out/"progress.md").read_bytes()==(other/"build/progress.md").read_bytes(),
              "Progress repair failed")
        (out / "code/entry.lst").unlink()
        invoke(first, rom, "progress", fail="Stale build artifact code/entry.lst")
        check(invoke(first,rom).count(".o reused")==3, "Missing listing caused needless reassembly")
        note = first/"tools/review/__init__.py"
        note.write_text(note.read_text()+"\n# private tool annotation\n")
        invoke(first,rom,"progress")
        dependency = first/"tools/menu_phase.py"
        baseline_source = dependency.read_bytes()
        dependency.write_bytes(baseline_source+b"\n# changed menu verification\n")
        invoke(first,rom,"progress",fail="stale build")
        dependency.write_bytes(baseline_source)
        receipt = out/"manifest.json"
        saved = receipt.read_bytes()
        for bad in (b"[]", b"{", b'{"artifacts":{}}'):
            receipt.write_bytes(bad)
            invoke(first,rom,"progress",fail="stale build")
        receipt.write_bytes(saved)
        (out / "archive.json").write_text("{}")
        invoke(first, rom, "progress", fail="Stale build artifact")
        check("data.o assembled" in invoke(first, rom), "Corrupt archive reused")
        check((out / "archive.json").read_bytes() == (other / "build/archive.json").read_bytes(),
              "Archive regeneration failed")
        (out / "rs3.sym").write_text("stale")
        invoke(first, rom, "progress", fail="Stale build artifact")
        (out / "opaque.o").write_bytes(b"invalid cache")
        check("opaque.o assembled" in invoke(first, rom), "Corrupt object was reused")

        baseline = json.loads((out / "progress.json").read_text())["bytes"]
        entry = first / "src/code/entry.asm"
        stock = entry.read_text()
        entry.write_text(stock.replace("jml InitializeWorkRam", "jml $C00001"))
        invoke(first, rom, "progress", fail="stale build")
        invoke(first, rom, fail="Mismatch at 00FF04 (C0:FF04) in ResetEntry")
        check((out / "rs3.sfc").read_bytes() == data, "Failed build replaced verified ROM")
        entry.write_text(stock.replace("    sei", "    .DB $78"))
        check("opaque.o reused" in invoke(first, rom), "Unrelated object rebuilt")
        counts = json.loads((out / "progress.json").read_text())["bytes"]
        check(counts == dict(baseline, cpu=baseline["cpu"]-1, opaque=baseline["opaque"]+1), "Raw directive got code credit")
        entry.write_text(stock)

        # Removing only the final FF still links identically due to EMPTYFILL.
        # The independent section audit must catch it after the byte comparison.
        vectors = first / "src/data/vectors.asm"
        prefix, sep, comment = vectors.read_text().rpartition(".DW $FFFF")
        check(sep and "IRQ/BRK" in comment, "Final vector fixture changed")
        vectors.write_text(prefix + ".DB $FF" + comment)
        invoke(first, rom, fail="wrong size: CpuVectors")
        check(rom.read_bytes() == data, "Test input changed")
    check(original.read_bytes() == data, "Private input changed")
    print("PASS two cold builds, warm match, invalid inputs, stale artifacts, "
          "missing listing, bad receipts, cache recovery, operand mismatch, raw substitution and missing FF")


if __name__ == "__main__":
    main()
