"""Optional, read-only Phase 8 investigations. No build imports this package."""
import json
from hashlib import sha256
from pathlib import Path

from tools.cartridge import SHA256, require

OUT = Path("build/phase8")
PRIVATE = Path("private")
PIN = {
    "build/rs3.sfc": SHA256,
    "build/english/english/rs3.sfc": "11c9050306e47da1ecaae01da2ef6250f3a7f4a986344b81db8b36e13af174e0",
    "private/remaster/Managed/Assembly-CSharp.dll": "475ec7b92a82b4b2f1bf745e13e696d87cf24585ece1b4dfc202d3354283b44f",
    "private/reference/work/rs3.sqlite": "a75c6abd6d2b5a612c860ba8b0531cbdbf1f5dd965c0a9d3eaec4612cd90f68d",
    "private/remaster/StreamingAssets/data.idx": "109e57c9c55d109bbb0a38467a718e4579bff5a4626be7d22b989ed31e358c15",
    "private/remaster/StreamingAssets/data.bin": "7b3746422a5634d95bab3e8968266c822ab9f277841ec02dd617da78c14dfdd8",
}


def checked(path):
    path = Path(path)
    h = sha256()
    with path.open("rb") as stream:
        for block in iter(lambda: stream.read(1 << 20), b""):
            h.update(block)
    require(h.hexdigest() == PIN[str(path)], f"Wrong research input {path}")
    return path


def write(name, data):
    OUT.mkdir(exist_ok=True, parents=True)
    path = OUT / (name + ".json")
    path.write_text(json.dumps(data, ensure_ascii=False, sort_keys=True, indent=2) + "\n")
