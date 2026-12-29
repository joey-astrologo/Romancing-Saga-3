"""Exercise original subroutines from a private WLA-DX test cartridge in Mesen."""
import json
import os
from pathlib import Path
import subprocess
import tempfile

from tools.mesen import environment

from ..cartridge import SIZE, require, sha, verify

ROOT = Path(__file__).resolve().parents[2]
LUA = ROOT/"tests/mesen/resource_probe.lua"
# Only the reset jump and the specified test bank window can differ from input.
RESET = 0xFF00


def window(bank):
    # C1's effect readers start at A9F4, but the lower half is also mapped.
    # Keep C2:6586, C2:A85B, C2:B77B and C2:E0D8 reachable for the parameter and reward checks.
    return {0xC0:0x6800,0xC1:0x4000,0xC2:0x6800,0xC3:0xC000,0xC5:0x0000,0xEA:0xC000}.get(bank,0x8000)


def harness(bank, cases, origin=None):
    """A case supplies reviewed function setup, output WRAM, VRAM or CGRAM offset and byte count."""
    origin = window(bank) if origin is None else origin
    require(origin%256==0 and 0<=origin<=0xC000,"Unaligned or cross-bank probe")
    lines = ['.INCLUDE "rominfo.asm"', '.BANK 0 SLOT 0', '.ORG $FF00',
             'jml.l TestStart', f'.BANK {bank-192} SLOT 0', f'.ORG ${origin:04X}', 'TestStart:',
             'sei', 'clc', 'xce', 'cld', 'rep #$30', 'ldx.w #$1FFF', 'txs']
    for asm, offset, size in cases:
        limit = 0x20000 if offset<0x20000 else 0x30000 if offset<0x30000 else 0x30200
        require(0 <= offset < offset+size <= limit and 1 <= size <= 65535, "Invalid probe output")
        lines.extend(['rep #$30', 'lda.w #$0000', 'tcd', asm,
                      'rep #$30', f'lda.w #${offset >> 16:04X}', f'ldx.w #${offset & 65535:04X}',
                      f'ldy.w #${size:04X}', 'jsr.w TestSnapshot'])
    lines.extend(['jmp.w TestStop', f'.ORG ${origin+0x3FF0:04X}', 'TestSnapshot:', 'rts', 'TestStop:', 'bra TestStop'])
    return "\n".join(lines)+"\n"


def test_image(home, image, bank, source, origin=None):
    origin = window(bank) if origin is None else origin
    (home/"rominfo.asm").write_bytes((ROOT/"src/rominfo.asm").read_bytes())
    (home/"probe.asm").write_text(source)
    (home/"linkfile").write_text("[objects]\nprobe.o\n")
    subprocess.run(["wla-65816", "-o", "probe.o", "probe.asm"], cwd=home, check=True)
    subprocess.run(["wlalink", "linkfile", "harness.sfc"], cwd=home, check=True)
    patch = (home/"harness.sfc").read_bytes()
    destination = (bank-192)*65536+origin
    require(0xC0 <= bank <= 0xFF and len(image) == len(patch) == SIZE and
            patch[RESET:RESET+4] == bytes((0x5C,0,origin>>8,bank)) and
            patch[destination+0x3FF0:destination+0x3FF4] == bytes.fromhex("60 80 fe ff"),
            "Bad probe placement")
    result = bytearray(image)
    for p, n in ((RESET, 4), (destination, 0x4000)):
        result[p:p+n] = patch[p:p+n]
    return bytes(result)


def execute(image, bank, cases, folder, refresh=False, edits=(), *, origin=None):
    origin = window(bank) if origin is None else origin
    verify(image)
    variant = bytearray(image)
    for p, old, new in edits:
        require(0 <= p < SIZE and image[p] == variant[p] == old != new, "Invalid private probe edit")
        variant[p] = new
    source = harness(bank, cases, origin)
    exe = Path(os.getenv("MESEN_BIN") or "/Applications/Mesen.app/Contents/MacOS/Mesen").expanduser().resolve()
    key = {str(p.name):sha(p.read_bytes()) for p in (LUA, exe, Path(__file__), ROOT/"src/rominfo.asm")}
    key.update(image=sha(variant), harness=sha(source.encode()))
    folder.mkdir(exist_ok=True, parents=True)
    meta, data = folder/"run.json", folder/"snapshot.bin"
    if not refresh and meta.exists() and data.exists():
        record = json.loads(meta.read_text())
        if record.get("key") == key and record.get("output") == sha(data.read_bytes()):
            return data.read_bytes()
    with tempfile.TemporaryDirectory() as tmp:
        home = Path(tmp).resolve()
        test = test_image(home, variant, bank, source, origin)
        require(all(test[p] == new for p, _, new in edits), "Harness collision")
        cart = home/"probe.sfc"
        cart.write_bytes(test)
        with (folder/"mesen.log").open("wb") as log:
            subprocess.run([exe, "--testrunner", "--timeout=75", cart, LUA], cwd=home,
                           env=environment(home, PROBE_BANK=str(bank), PROBE_WINDOW=str(origin)),
                           stdout=log, stderr=subprocess.STDOUT, timeout=100, check=True)
        require(cart.read_bytes() == test, "Probe changed on disk")
        snapshot = (home/"snapshot.bin").read_bytes()
        require(len(snapshot) == sum(n for _, _, n in cases), "Incomplete memory probe")
        data.write_bytes(snapshot)
        meta.write_text(json.dumps(dict(key=key, output=sha(snapshot)), sort_keys=True)+"\n")
        return snapshot
