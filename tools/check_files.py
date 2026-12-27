"""Check the Git index (or an uninitialized workspace) for private payloads."""
import json
import re
from pathlib import Path
import subprocess

from .cartridge import SHA256, partition, require, sha


ROOT = Path(__file__).resolve().parents[1]
LOCAL = {"roms", "build", "private", "work", "generated", "local", "traces",
         "captures", "__pycache__", ".venv", ".git"}
TEXT = {".asm", ".md", ".py", ".json", ".lua"}


def check(name, data):
    require(name.parts[0] not in LOCAL, f"Private directory staged: {name}")
    require(name.suffix in TEXT or str(name) in {".gitignore", "Makefile", "linkfile"},
            f"Unexpected file type: {name}")
    ownership = name == Path("analysis/ownership.json")
    require(sha(data) != SHA256 and len(data) <= (2097152 if ownership else 262144), f"ROM or large payload: {name}")
    require(b"\0" not in data and not data.startswith((b"PK\x03\x04", b"7z\xbc\xaf")),
            f"Binary or archive: {name}")
    text = data.decode("utf-8")
    require(not re.search(r"[A-Za-z0-9+/]{1024}", text), f"Possible embedded dump: {name}")
    if ownership:
        # Large ledgers are permitted only in the canonical claim format.
        rows = json.loads(text)
        partition(rows)
        for row in rows:
            require(all(re.fullmatch("[0-9A-F]{6}", row[k]) for k in ("start", "end"))
                    and re.fullmatch(r"[a-zA-Z_]\w{0,79}", row.get("name", "Raw"))
                    and re.fullmatch(r"(?:(?:code|data)/)?[a-z_0-9]{1,70}\.asm", row.get("source", "opaque.asm")),
                    "Unexpected ownership field")
        expected = "[\n"+",\n".join("  "+json.dumps(r, separators=(",", ":")) for r in rows)+"\n]\n"
        require(expected == text, "Unexpected ownership syntax")
    if name.suffix == ".asm":
        if name == Path("src/wram.asm"):
            # A direct-page offset on a symbol emits no bytes. Only permit
            # single constant definitions and comments in this file.
            for line in text.splitlines():
                code = line.partition(";")[0].strip()
                require(not code or re.fullmatch(r"\.DEFINE +\w+\s+\$[0-9A-Fa-f]{2,6}", code),
                        "Unexpected WRAM definition")
            return
        require(not re.search(r"(?im)^\s*\.incbin\b", text) and
                len(re.findall(r"\$[\da-fA-F]{2}\b", text)) < 512,
                f"Review binary inclusion or literal dump: {name}")


def sources():
    if (ROOT / ".git").exists():
        names = subprocess.check_output(["git", "ls-files", "-z"], cwd=ROOT)
        for name in names.decode().split("\0"):
            if name:
                yield Path(name), subprocess.check_output(["git", "show", ":" + name], cwd=ROOT)
    else:
        for path in ROOT.rglob("*"):
            name = path.relative_to(ROOT)
            if set(name.parts) & LOCAL or path.name == ".DS_Store":
                continue
            require(not path.is_symlink(), f"Unexpected symlink: {name}")
            if path.is_file():
                yield name, path.read_bytes()


if __name__ == "__main__":
    for name, data in sources():
        check(name, data)
    print("PASS source file checks")
