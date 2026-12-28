"""Check both the Git index and local source tree for private payloads."""
import io
import json
import os
import re
from pathlib import Path
import subprocess

from .opcodes import OPS
from .cartridge import SHA256, partition, require, sha


ROOT = Path(__file__).resolve().parents[1]
LOCAL = {"roms", "build", "private", "work", "generated", "local", "traces",
         "captures", "__pycache__", ".venv", ".git"}
TEXT = {".asm", ".md", ".py", ".json", ".lua"}
# Only the five reviewed README images from the translation project.
SCREENSHOTS = {
    "screenshots/army-battle.png": "32b5e5bd1a6edb3ab0496d4c9f856e8f3bba0998092975a4739bf49176182d48",
    "screenshots/battle.png": "ff972924a5a7b38b453f602f9b9b46b10aeddf888ce5ea0a6a74c7ce3ac44d94",
    "screenshots/business.png": "fbb90f792541d6e8fcb9f6ff12de51566c242ff968dd0d99ee43ee646d4d8b28",
    "screenshots/character-select.png": "05619074bff509e7c491a647eee48f4b735164a6f6821c003ff38ca180ffdca1",
    "screenshots/story-dialogue.png": "896c34484618a40957ac7355930db94e5cf8e0155fd0c693b2eec984c42cf3c4",
}


def literal_count(text):
    # Only discount complete, single-operand CPU instructions. Counts in
    # directives, comments and unrecognized lines remain subject to the guard.
    count = len(re.findall(r"\$[\da-fA-F]{2}\b", text))
    if count < 512:
        return count
    byte_ops = {op.split()[0] for op in OPS.values() if op.endswith((" m", " x", " dp", " mask"))}
    for line in text.splitlines():
        match = re.fullmatch(r"\s*([a-z]{3})(?:\.b)? +#?\$[\da-fA-F]{2}\s*", line)
        if match and match[1] in byte_ops:
            count -= 1
    return count


def check(name, data):
    require(name.parts[0] not in LOCAL, f"Private directory staged: {name}")
    if name.as_posix() in SCREENSHOTS:
        require(sha(data) == SCREENSHOTS[name.as_posix()], f"Unreviewed screenshot: {name}")
        return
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
                literal_count(text) < 512,
                f"Review binary inclusion or literal dump: {name}")


def staged(rows):
    """Use one Git process for the index. Check the blob ID, type and framing."""
    items = []
    for entry in rows.split(b"\0"):
        if not entry:
            continue
        meta, name = entry.split(b"\t",1)
        mode,oid,stage = meta.split()
        require(mode in (b"100644",b"100755") and stage==b"0","Unexpected Git entry")
        items.append((Path(name.decode()),oid))
    result = subprocess.check_output(["git","cat-file","--batch"],cwd=ROOT,
                                     input=b"".join(oid+b"\n" for name,oid in items))
    blobs = io.BytesIO(result)
    for name,oid in items:
        token,kind,size = blobs.readline().split()
        require(token==oid and kind==b"blob" and size.isdigit(),f"Unexpected index blob {name}")
        payload = blobs.read(int(size))
        require(len(payload)==int(size) and blobs.read(1)==b"\n",f"Incomplete index blob {name}")
        yield name,payload
    require(not blobs.read(1),"Unexpected bytes in Git batch")


def sources():
    if (ROOT / ".git").exists():
        yield from staged(subprocess.check_output(["git","ls-files","-s","-z"],cwd=ROOT))

    def failed(exc):
        raise exc
    for parent,dirs,files in os.walk(ROOT,onerror=failed):
        dirs[:] = sorted(set(dirs)-LOCAL)
        for part in dirs+sorted(files):
            path = Path(parent)/part
            name = path.relative_to(ROOT)
            if part in LOCAL or part==".DS_Store":
                continue
            require(not path.is_symlink(), f"Unexpected symlink: {name}")
            if part in files:
                require(path.is_file(), f"Not an ordinary file: {name}")
                yield name,path.read_bytes()


if __name__ == "__main__":
    for name, data in sources():
        check(name, data)
    print("PASS source file checks")
