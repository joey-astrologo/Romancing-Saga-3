"""Local private inputs and portable backups. No sibling lookup or game execution."""
import hashlib
import json
import os
from pathlib import Path
import shutil
import stat
import subprocess
import sys
import tempfile
import zipfile

from ..cartridge import require, verify

ROOT = Path(__file__).resolve().parents[2]
PRIVATE = ROOT / "private"
DEFAULT = ROOT / "local/backups/rs3-private.zip"
CHUNK = 1024 * 1024
RECORDED = ("remaster/", "reference/", "research/", "roms/comparison/")


def digest(path):
    result = hashlib.sha256()
    with path.open("rb") as stream:
        for data in iter(lambda: stream.read(CHUNK), b""):
            result.update(data)
    return result.hexdigest()


def inventory(root):
    require(root.is_dir() and root.resolve() == root, f"Expected private directory {root}")
    result = {}

    def fail(error):
        raise error

    for base, dirs, files in os.walk(root, onerror=fail):
        for item in dirs + files:
            path = Path(base) / item
            require(not path.is_symlink(), f"Unexpected link {path}")
        for item in files:
            path = Path(base) / item
            require(path.is_file(), f"Unexpected file type {path}")
            if item != ".DS_Store":
                result[path.relative_to(root).as_posix()] = digest(path)
    return result


def check(root):
    from english.catalog import fingerprint
    from english.resources import inventory as resources
    from english.audit import prepare, history

    hashes = inventory(root)
    jp = (root / "roms/rs3-jp-v1.1.sfc").read_bytes()
    verify(jp)
    fingerprint(root / "english/catalog")
    resources(root / "english/resources")
    for filename in ("edits.json", "resources-edits.json"):
        edits = root / "english" / filename
        if edits.exists():
            require(isinstance(history.read(edits), list), f"Expected list in {edits}")
    print("Verified Japanese ROM and English source bundle")
    reference = root / "reference"
    if reference.exists():
        with tempfile.TemporaryDirectory() as tmp:
            prepare.archive_source(reference, Path(tmp))
        expected = prepare.support_files()
        expected.update({"work/" + k: v for k, v in
                         history.read(ROOT / "translation/fixtures.json").items()})
        for name, value in expected.items():
            require(hashes.get("reference/" + name) == value, "Reference mismatch " + name)
        releases = history.read(ROOT / "translation/history.json")
        for row in releases:
            history.snapshot(reference / "build/latest-build", row, jp)
        print(f"Verified pinned history, {len(releases)} releases and {len(expected)} inputs")
    fixed = {k: v for k, v in hashes.items() if k.startswith(RECORDED)}
    if fixed or "inputs.json" in hashes:
        recorded = history.read(root / "inputs.json")
        require(fixed == recorded, "Private reference or research inventory changed")
        print(f"Verified {len(recorded)} recorded reference and research files")
    print(f"Checked {len(hashes)} private files")
    return hashes


def sidecar(path):
    return path.with_name(path.name + ".sha256")


def write_backup(root, target, hashes):
    """Publish a new archive only after re-reading and comparing every member."""
    require(root not in target.resolve().parents, "Place backups outside private/")
    require(not target.exists() and not sidecar(target).exists(), "Choose an unused BACKUP path")
    target.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=target.parent) as tmp:
        archive = Path(tmp) / "backup.zip"
        with zipfile.ZipFile(archive, "x", compresslevel=1) as z:
            for name in sorted(hashes):
                path = root / name
                require(path.resolve() == path, f"Unexpected link {path}")
                method = zipfile.ZIP_STORED if path.suffix in {".zip", ".png", ".z", ".bundle"} else zipfile.ZIP_DEFLATED
                z.write(path, "private/" + name, compress_type=method)
            z.writestr("SHA256.json", json.dumps(hashes, sort_keys=True))
        require(read_archive(archive) == hashes, "Backup verification failed")
        checksum = digest(archive)
        # Exclusive publication protects earlier backups even with two simultaneous runs.
        try:
            os.link(archive, target)
        except OSError:
            # Some removable volumes do not support hard links.
            with archive.open("rb") as src, target.open("xb") as dst:
                shutil.copyfileobj(src, dst, CHUNK)
            require(digest(target) == checksum, "Published copy differs")
        with sidecar(target).open("x") as stream:
            stream.write(f"{checksum}  {target.name}\n")
    print(f"Verified {target} ({target.stat().st_size:,} bytes)\nSHA-256 {checksum}")


def read_archive(path, destination=None):
    """Only materialize ordinary files inside a new staging directory."""
    with zipfile.ZipFile(path) as z:
        require(z.getinfo("SHA256.json").file_size <= 16 * 1024**2, "Oversized file list")
        expected = json.loads(z.read("SHA256.json"))
        require(isinstance(expected, dict) and expected, "Missing file list")
        names = {"private/" + key for key in expected} | {"SHA256.json"}
        require(len(z.infolist()) == len(names) and set(z.namelist()) == names,
                "Duplicate, missing or unexpected members")
        for name, checksum in expected.items():
            info = z.getinfo("private/" + name)
            require(all(part not in ("", ".", "..") for part in name.split("/"))
                    and "\\" not in name and ":" not in name
                    and stat.S_IFMT(info.external_attr >> 16) in (0, stat.S_IFREG),
                    f"Unsafe archive member {name}")
            h = hashlib.sha256()
            with z.open(info) as src:
                if destination is not None:
                    output = destination / name
                    output.parent.mkdir(parents=True, exist_ok=True)
                    with output.open("xb") as dst:
                        for chunk in iter(lambda: src.read(CHUNK), b""):
                            h.update(chunk)
                            dst.write(chunk)
                else:
                    for chunk in iter(lambda: src.read(CHUNK), b""):
                        h.update(chunk)
            require(h.hexdigest() == checksum, f"Changed member {name}")
    return expected


def restore(root, archive):
    require(not root.exists() and not root.is_symlink(), "Restore into a checkout without private/")
    expected_sum = sidecar(archive).read_text().split(maxsplit=1)
    require(expected_sum and expected_sum[0] == digest(archive),
            "Archive checksum mismatch")
    with tempfile.TemporaryDirectory(dir=root.parent) as tmp:
        stage = Path(tmp).resolve() / "private"
        expected = read_archive(archive, stage)
        require(check(stage) == expected, "Restored files differ")
        require(not root.exists() and not root.is_symlink(), "Destination now exists")
        stage.rename(root)
    print(f"Restored {root}")


def disk_usage():
    for name in ("private", "build", "local"):
        path = ROOT / name
        if path.is_dir():
            subprocess.run(["du", "-h", "-d", "1", name], cwd=ROOT, check=True)


def main(action):
    os.umask(0o077)
    archive = Path(os.environ.get("BACKUP") or DEFAULT).expanduser().absolute()
    if action == "private-check":
        check(PRIVATE)
    elif action == "private-backup":
        write_backup(PRIVATE, archive, check(PRIVATE))
    elif action == "private-restore":
        restore(PRIVATE, archive)
    elif action == "disk-usage":
        disk_usage()
    else:
        raise ValueError(action)


if __name__ == "__main__":
    try:
        main(sys.argv[1])
    except (OSError, ValueError, KeyError, zipfile.BadZipFile, subprocess.CalledProcessError) as exc:
        sys.exit(f"ERROR: {exc}")
