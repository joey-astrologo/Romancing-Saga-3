"""Preview and prune only recognized link products and disposable replay caches."""
import json
import os
from pathlib import Path
import re
import sys

from .. import build
from ..cartridge import ledger, require


def cache_entries(base, replay):
    require(base.resolve() == base, f"Unexpected link {base}")
    if not base.is_dir():
        return
    for folder in sorted(base.iterdir()):
        if not re.fullmatch("[0-9a-f]{64}", folder.name):
            continue
        require(folder.is_dir() and not folder.is_symlink(), f"Unexpected cache entry {folder}")
        receipt = folder / ("meta.json" if replay else "receipt.json")
        require(receipt.is_file() and not receipt.is_symlink(), f"Missing cache receipt {receipt}")
        record = json.loads(receipt.read_text())
        if replay:
            blobs = set(record["blobs"])
            require(record["cache"] == folder.name and "save" in blobs and
                    all(re.fullmatch(r"save|(?:v?ram|video)\d+", k) for k in blobs),
                    f"Invalid cache receipt {receipt}")
        else:
            blobs = {"code.bin"}
            require("source" in record and "sha256" in record, f"Invalid object receipt {receipt}")
        expected = blobs | {receipt.name}
        require({p.name for p in folder.iterdir()} == expected, f"Unexpected cache contents {folder}")
        yield from (folder / name for name in sorted(expected))


def plan(root, action):
    require(action in ("clean", "clean-tests", "clean-all"), "Unknown cleanup command")
    out = root / "build"
    require(out.resolve() == out, "Refusing redirected build/")
    paths = []
    if action != "clean-tests":
        spans = ledger(root / "analysis/ownership.json")
        names = build.products(spans) + [
            "manifest.json", "progress.json", "progress.md", "english/english/rs3.sfc",
            "english/english/rs3-en.bps", "english/english/manifest.json",
            "english/private/rs3-en.bps", "english/private/checks.json",
        ]
        paths.extend(out / name for name in names)
        paths.extend(cache_entries(out / "english/objects", False))
    if action != "clean":
        paths.extend(cache_entries(out / "english/replays", True))
    result = []
    for path in paths:
        require(out in path.parents and path.resolve() == path and not path.is_symlink(),
                f"Unsafe cleanup path {path}")
        if path.exists():
            require(path.is_file(), f"Expected ordinary file {path}")
            result.append(path)
    return result


def run(root, action, apply):
    paths = plan(root, action)
    size = sum(p.stat().st_size for p in paths)
    print(f"{action} {'apply' if apply else 'preview'}: {len(paths)} files, {size:,} logical bytes")
    if not apply:
        print("To apply, repeat with APPLY=1. Never run alongside another build or test.")
        return
    for path in paths:
        path.unlink()
    for folder in {p.parent for p in paths if p.parent.parent.name in ("objects", "replays")}:
        folder.rmdir()


if __name__ == "__main__":
    try:
        with build.exclusive():
            run(build.ROOT, sys.argv[1], os.environ.get("APPLY") == "1")
    except (OSError, ValueError, KeyError) as exc:
        sys.exit(f"ERROR: {exc}")
