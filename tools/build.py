"""Local matching build. Only verified link products are published under build/."""
import argparse
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import time

from . import data
from .audit import audit, summary
from .cartridge import BANK, SHA256, SIZE, compare, input_path, ledger, require, sha, verify

ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "build"
PINS = {"wla-spc700": "10.7a", "wla-65816": "10.7a", "wlalink": "5.22a"}


def dump(data):
    return json.dumps(data, indent=2, sort_keys=True) + "\n"


def toolchain():
    tools = {}
    for name, version in PINS.items():
        executable = shutil.which(name)
        require(executable, f"Missing {name} {version} on PATH")
        banner = subprocess.run([executable], stdout=subprocess.PIPE,
                                stderr=subprocess.STDOUT, text=True).stdout
        require(re.search(r"\$VER: " + re.escape(f"{name} {version}") + r"\s", banner),
                f"Expected {name} {version}, check PATH")
        tools[name] = dict(version=version, sha256=sha(Path(executable).read_bytes()))
    return tools


def inputs():
    paths = [ROOT / "analysis/ownership.json", ROOT / "linkfile",
             ROOT / "analysis/pilot-glyphs.json", ROOT / "analysis/japanese.json", *sorted((ROOT / "src").rglob("*.asm")),
             *sorted((ROOT / "tools").rglob("*.py"))]
    return {p.relative_to(ROOT).as_posix(): sha(p.read_bytes()) for p in paths}


def binary_source(spans, source):
    lines = ['.INCLUDE "rominfo.asm"']
    if source == "data.asm":
        lines.append('.INCLUDE "resources.asm"')
    if source == "resources.asm":
        lines.clear()
    for s in spans:
        if s.source == source:
            lines.extend([f".BANK {s.start // BANK} SLOT 0", f".ORG ${s.start % BANK:04X}",
                          f'.SECTION "{s.name}" FORCE'])
            if s.kind != "opaque":
                lines.append(s.name + ":")
            lines.append(f'.INCBIN "{s.name}.bin"')
            if s.kind != "opaque":
                lines.append(s.name + "End:")
            lines.append(".ENDS")
    return "\n".join(lines) + "\n"


def assemble(stage, spans, rom, meta, previous):
    # Cache the last verified objects only. Main depends on reviewed assembly.
    # The opaque object depends on the exact slice boundaries and verified input.
    keys = {}
    files = meta["inputs"]
    for name in ("main", "opaque", "data"):
        source = name + ".asm"
        obj = name + ".o"
        depends = {p: h for p, h in files.items()
                   if not p.startswith("src/") or name == "main" or p == "src/rominfo.asm"
                   or (name == "data" and p.startswith("src/spc/"))}
        key = sha(dump([SHA256, meta["tools"], depends, sha((stage / source).read_bytes())]).encode())
        keys[obj] = key
        cached = [obj, *data.ARTIFACTS] if name == "data" else [obj]
        if (previous.get("keys", {}).get(obj) == key and all(
                (OUTPUT / p).is_file() and sha((OUTPUT / p).read_bytes()) ==
                previous.get("artifacts", {}).get(p) for p in cached)):
            for p in cached:
                shutil.copyfile(OUTPUT / p, stage / p)
            print(f"  {obj} reused")
            continue
        if name == "data":
            data.generate(stage, spans, rom)
        if name == "opaque":
            for s in spans:
                if s.kind == "opaque":
                    (stage / (s.name + ".bin")).write_bytes(rom[s.start:s.end])
        flags = ["-i"] if name == "main" else []
        subprocess.run(["wla-65816", *flags, "-o", obj, source], cwd=stage, check=True)
        print(f"  {obj} assembled")
    meta["keys"] = keys


def reports(stage, report):
    (stage / "progress.json").write_text(dump(report))
    (stage / "progress.md").write_text(summary(report))
    c = report["bytes"]
    print(f"PASS {SIZE:,} bytes, {len(report['owners'])} owners, 64 banks, SHA-256 {SHA256}")
    print(f"  VM {c['events']:,} | event ends {c['ends']:,} | names {c['names']:,} | teams {c['teams']} | battle index {c['battle']}")
    print(f"  65816 {c['cpu']:,} bytes, {report['instructions']:,} starts | tables {c['table']:,} | header {c['header']} | vectors {c['vectors']} | SPC {c['spc']:,} + {c['spc_table']:,} | resources {c['resource']:,} | replicas {c['replica']:,} | opaque {c['opaque']:,}")


def read_manifest():
    path = OUTPUT / "manifest.json"
    if path.is_file():
        try:
            return json.loads(path.read_text())
        except json.JSONDecodeError:
            # A partial manifest is never a cache hit.
            pass
    return {}


def progress(meta, spans):
    manifest = read_manifest()
    require(manifest and all(manifest.get(k) == v for k, v in meta.items()),
            "Missing or stale build. Run make match with the verified ROM")
    for name, digest in manifest["artifacts"].items():
        require(sha((OUTPUT / name).read_bytes()) == digest, f"Stale build artifact {name}")
    reports(OUTPUT, audit(OUTPUT, spans))


def match(rom, meta, spans):
    OUTPUT.mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(dir=OUTPUT) as tmp:
        stage = Path(tmp)
        before = time.perf_counter()
        for source in (ROOT / "src").rglob("*.asm"):
            target = stage / source.relative_to(ROOT / "src")
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(source, target)
        for source in ("opaque.asm", "data.asm", "resources.asm"):
            (stage / source).write_text(binary_source(spans, source))
        shutil.copyfile(ROOT / "linkfile", stage / "linkfile")
        assemble(stage, spans, rom, meta, read_manifest())
        assembled = time.perf_counter()
        subprocess.run(["wlalink", "-i", "-S", "linkfile", "rs3.sfc"], cwd=stage, check=True)
        linked = time.perf_counter()
        compare(rom, (stage / "rs3.sfc").read_bytes(), spans)
        result = audit(stage, spans)
        require(inputs() == meta["inputs"], "Source changed during build")
        # Ignore WLA's timestamp only for reproducible reports. Listings remain verbatim.
        artifacts = ["main.o", "opaque.o", "data.o", "data.asm", "resources.asm", *data.ARTIFACTS, "rs3.sfc", "rs3.sym", "opaque.asm"]
        for s in sorted({s.source for s in spans if s.source not in ("opaque.asm", "data.asm", "resources.asm")}):
            artifacts.extend([s, str(Path(s).with_suffix(".lst"))])
        meta["artifacts"] = {p: sha((stage / p).read_bytes()) for p in artifacts}
        (stage / "manifest.json").write_text(dump(meta))
        reports(stage, result)
        for path in [*artifacts, "progress.json", "progress.md", "manifest.json"]:
            dest = OUTPUT / path
            dest.parent.mkdir(parents=True, exist_ok=True)
            os.replace(stage / path, dest)
        print(f"  stage/assemble {assembled-before:.3f}s | link {linked-assembled:.3f}s | "
              f"compare/audit/publish {time.perf_counter()-linked:.3f}s")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("action", choices=["verify", "match", "progress", "smoke", "analyze", "edit-proof", "survey", "opening", "interrupts", "controls", "actions", "vm", "dialogue", "menus", "field", "characters", "combat", "persistence", "special", "story", "reach", "integration", "discover", "accounting", "regression"])
    action = parser.parse_args().action
    start = time.perf_counter()
    if action != "progress":
        source = input_path()
        rom = source.read_bytes()
        verify(rom)
    spans = ledger(ROOT / "analysis/ownership.json")
    meta = dict(inputs=inputs(), tools=toolchain(), rom=SHA256)
    if action == "progress":
        progress(meta, spans)
        return
    print(f"Verified headerless JP Rev 1, FastROM HiROM, SHA-256 {SHA256}")
    versions = ", ".join(f"{tool} {version}" for tool, version in PINS.items())
    print(f"  {versions} | verification {time.perf_counter()-start:.3f}s")
    if action != "verify":
        match(rom, meta, spans)
    if action in ("survey", "regression"):
        from .survey import survey
        survey(ROOT, OUTPUT, rom, spans, refresh=action == "regression")
    if action in ("opening", "regression"):
        from .survey import opening
        opening(ROOT, OUTPUT, rom, spans)
    if action in ("interrupts", "discover", "regression"):
        from .interrupts import check
        check(ROOT, OUTPUT, rom, spans, refresh=action == "regression")
    if action in ("controls", "regression"):
        from .controls import check
        check(ROOT, OUTPUT, rom, refresh=action == "regression")
    if action in ("actions", "regression"):
        from .actions import check
        check(ROOT, OUTPUT, rom, refresh=action == "regression")
    if action in ("vm", "regression"):
        from .vm import check
        check(ROOT, OUTPUT, rom, refresh=action == "regression")
    if action in ("dialogue", "regression"):
        from .dialogue import check
        check(ROOT, OUTPUT, rom)
    if action in ("menus", "regression"):
        from .menus import check
        check(ROOT, OUTPUT, rom, spans)
    if action in ("field", "regression"):
        from .field import check
        check(ROOT, OUTPUT, rom, spans)
    if action in ("characters", "regression"):
        from .characters import check
        check(ROOT, OUTPUT, rom, spans)
    if action in ("combat", "regression"):
        from .combat import check
        check(ROOT, OUTPUT, rom, spans)
    if action in ("persistence", "regression"):
        from .persistence import check
        check(ROOT, OUTPUT, rom, spans)
    if action in ("special", "regression"):
        from .special import check
        check(ROOT, OUTPUT, rom, spans)
    if action in ("story", "regression"):
        from .story import check
        check(ROOT, OUTPUT, rom, spans)
    if action in ("reach", "regression"):
        from .reach import check
        check(ROOT, OUTPUT, rom, spans)
    if action == "regression":
        from .resources.runtime import check_all
        check_all(rom, OUTPUT, refresh=True)
    if action in ("discover", "regression"):
        from .resources import discovery
        discovery.check(ROOT, OUTPUT, rom, spans)
    if action in ("integration", "regression"):
        from .integration import check
        check(ROOT, OUTPUT, rom, spans, strict=action == "regression")
    if action in ("accounting", "regression"):
        from .resources import accounting
        accounting.check(ROOT, OUTPUT, rom, spans, fresh=action == "regression")
    if action in ("smoke", "regression"):
        from .smoke import boot
        boot(rom, OUTPUT, ROOT / "tests/mesen/boot.lua")
    if action in ("analyze", "regression"):
        from .pilot import analyze
        analyze(ROOT, OUTPUT, rom, refresh=action == "regression")
    if action in ("edit-proof", "regression"):
        from .proof import prove
        prove(ROOT, OUTPUT, rom, refresh=True)
    require(sha(source.read_bytes()) == SHA256, "Input changed during run")


if __name__ == "__main__":
    try:
        main()
    except (ValueError, OSError, subprocess.SubprocessError, KeyError) as exc:
        sys.exit(f"ERROR: {exc}")
