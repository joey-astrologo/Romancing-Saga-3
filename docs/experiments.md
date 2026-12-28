# Phase 0 experiment notebook

[Results and limitations](feasibility.md) · [Byte accounting](progress.md) · [Proposed build](../DEVELOPMENT.md)

These are disposable checks, independent of the proposed build system. The first uses a private ROM. The second uses only synthetic bytes. Neither experiment requires changing a sibling checkout. Run from this workspace with Bash on macOS. Use Python without optimization so test assertions are active.

## Local environment

Measured on arm64 macOS with Python 3.9.6 for the JP tests, Git, tar, WLA-DX and Mesen. The translation environment includes Pillow. Python 3.11.15 and PyYAML 6.0.2 were used for snes2asm only. The binary hashes identify the tested builds, including Mesen where the app bundle version was uninformative.

| Executable | SHA-256 |
| --- | --- |
| wla-65816 10.7a | `ab566db600f9322872edb5918cf988f2e375aabaae97e8b4664fa3f135a47d2b` |
| wla-spc700 10.7a (Phase 5) | `776606b33d6f715ad5a7aacb33fe95d6ab3391eb00603f053d46ffd861065206` |\n| wlalink 5.22a | `07662c05f43dcb8f4e6a97cc823c8b92f3f25ce3e484b75d5c22269faa6c8041` |
| Mesen | `ce4446a92096a024145e6ed2793cce8b489460bb3ac034cd9d1d77d96109fced` |

## JP archive, link and boot

Run this block as one command. It uses a pinned Git snapshot of the translation's tools and five test modules. The separate event alignment tests depend on other project context and are outside this sample. Override `MESEN_BIN` with an absolute path if needed. A fresh Python temporary directory holds every artifact, including emulator homes and the copied input. It is removed on normal exit or a test failure.

```bash
python3 -B - <<'PY'
import hashlib, os, subprocess, tempfile
from pathlib import Path

repo = Path("../romancing saga 3").resolve()
source = repo / "roms/Romancing SaGa 3 (V1.1) (J).smc"
rev = "b8eb57dd6e1341a9e07f32f64bff3b5530146ffd"
digest = "3efa91f18cc6cd012bc213ff421813c113df51e62f68180cc54c782f21616897"
mesen = os.getenv("MESEN_BIN", "/Applications/Mesen.app/Contents/MacOS/Mesen")
original = source.read_bytes()
if len(original) != 4194304 or hashlib.sha256(original).hexdigest() != digest:
    raise SystemExit("Expected headerless Japanese Rev 1")
modules = "rebuild extended rows tail menu_context".split()
tests = [f"tests/test_event_{name}.py" for name in modules]
with tempfile.TemporaryDirectory() as temp:
    root = Path(temp).resolve()
    def run(*args, **kw):
        subprocess.run(args, cwd=root, check=True, **kw)
    archive = subprocess.check_output(["git", "-C", repo, "archive", rev, "tools", *tests])
    run("tar", "-xf", "-", input=archive)
    (root / "roms").mkdir()
    (root / "roms/input.sfc").write_bytes(original)
    run("python3", "-B", "-m", "unittest", "discover", "-s", "tests", "-p", "test_event*.py")
    (root / "trial.py").write_text(r"""
from tools import event_rebuild as ev, sfc
import json, struct, hashlib
from pathlib import Path
rom=Path('roms/input.sfc').read_bytes()
assert hashlib.sha256(rom).hexdigest()==sfc.SHA256
from tools import sprite_streams
streams=list(sprite_streams.streams(rom))
print('sprites',len(streams),sum(b-a for _,a,b,_ in streams))
data=json.loads(json.dumps(ev.extract(rom,extended=True)))
rebuilt,stats=ev.reinsert(rom,data,extended=True)
print({k:v for k,v in stats.items() if k not in ('alternate_edges','row_limits','unresolved_loops')})
print('fixed',sum(row[2]*row[3] for row in sfc.FIXED))
ptr=struct.unpack_from('<71H',rom,0x3d9800)
print('battle',ptr==tuple(sorted(ptr)),[i for i in range(70) if ptr[i]==ptr[i+1]],hex(ptr[50]),hex(ptr[-1]))
lines=['''.HIROM
.FASTROM
.MEMORYMAP
DEFAULTSLOT 0
SLOTSIZE $10000
SLOT 0 $0000
.ENDME
.BANKSIZE $10000
.ROMBANKS 64
.EMPTYFILL $FF
.BASE $C0''']
for i in range(64):
    start=i*65536
    lines.extend([f'.BANK {i} SLOT 0','.ORG 0'])
    def raw(a,b):
        if b>a: lines.append(f'.INCBIN "roms/input.sfc" SKIP {start+a} READ {b-a}')
    if not i:
        raw(0,0xff00)
        lines.extend(['ResetProbe:','sei','clc','xce','jml $c00000','NmiProbe:','jml [$1300]','IrqProbe:','jml [$1303]'])
        raw(0xff0d,65536)
    elif start in sfc.BANKS:
        n=2048+stats['banks'][sfc.BANKS.index(start)]['bytes']
        Path(f'event{i}.bin').write_bytes(rebuilt[start:start+n])
        lines.append(f'.INCBIN "event{i}.bin"')
        raw(n,65536)
        tail=rom[start+n:start+65536]
        print('end, consecutive FF',hex(start+n),len(tail)-len(tail.lstrip(bytes([255]))))
    else: raw(0,65536)
Path('trial.asm').write_text('\n'.join(lines)+'\n')
Path('linkfile').write_text('[objects]\ntrial.o\n')
""")
    run("python3", "-B", "trial.py")
    run("wla-65816", "-o", "trial.o", "trial.asm")
    run("wlalink", "-S", "linkfile", "probe.sfc")
    run("cmp", "roms/input.sfc", "probe.sfc")
    rebuilt = (root / "probe.sfc").read_bytes()
    print(hashlib.sha256(rebuilt).hexdigest())
    print((root / "probe.sym").read_text().split("[definitions]")[0])
    lua = root / "smoke.lua"
    lua.write_text(r"""
local out=assert(io.open(os.getenv("HOME").."/observed.txt","w"))
local frames,seen=0,{}
for _,addr in ipairs({0xff00,0xff02,0xff03,0xc00000,0xff07,0xff0a,0xc0ff00}) do
  emu.addMemoryCallback(function()
    seen[addr]=(seen[addr] or 0)+1
    if seen[addr]==1 then
      local s=emu.getState()
      out:write(string.format("%06X %02X:%04X P=%02X DB=%02X D=%04X frame=%d E=%s\n",addr,s["cpu.k"],s["cpu.pc"],s["cpu.ps"],s["cpu.dbr"],s["cpu.d"],frames,tostring(s["cpu.emulationMode"])))
      out:flush()
    end
  end,emu.callbackType.exec,addr,addr,emu.cpuType.snes,emu.memType.snesMemory)
end
emu.addEventCallback(function()
  frames=frames+1
  if frames==180 then
    out:write("done\n")
    out:close()
    emu.stop((seen[0xff00]==1 and seen[0xc00000] and seen[0xff07]) and 0 or 1)
  end
end,emu.eventType.endFrame)
""")
    traces = []
    for number, image in enumerate((original, rebuilt, rebuilt)):
        home = root / str(number)
        home.mkdir()
        cart = home / "cart.sfc"
        cart.write_bytes(image)
        subprocess.run([mesen, "--testrunner", "--timeout=20", cart, lua],
                       cwd=home, env=dict(os.environ, HOME=str(home)), timeout=45, check=True)
        assert cart.read_bytes() == original
        trace = (home / "observed.txt").read_text()
        assert trace.endswith("done\n")
        print(number, trace)
        traces.append(trace)
    assert len(set(traces)) == 1, "Inspect differing cold-boot observations"
assert source.read_bytes() == original
PY
```

Expect 31 passing tests, 256 sprite streams, 2,725 decoded and 347 empty entries, and a matching SHA-256. The assembler accepted `jml [$1300]` for the long indirect transfer. The spelling `jmp [$1300]` produced a syntax error with this version. The generated event binaries contain only reserialized tables and bodies. Their untouched bank tails remain input slices. This harness models the preliminary experiment, including its reliance on raw bytes.

The counter starts at zero and increments at end of frame. First hits on all three runs were as follows. P, DBR and D are hexadecimal. E is the separate emulation flag.

| Bank:PC | Frame counter | E | P | DBR | D |
| --- | ---: | --- | --- | --- | --- |
| 00:FF00 | 0 | true | 34 | 00 | 0000 |
| 00:FF02 | 0 | true | 34 | 00 | 0000 |
| 00:FF03 | 0 | false | 35 | 00 | 0000 |
| C0:0000 | 0 | false | 35 | 00 | 0000 |
| 00:FF07 | 59 | false | 25 | 7E | 0000 |

No hit on 00:FF0A or C0:FF00 in this window. If cold starts vary on another installation, retain the differing observations and compare emulator version and power-on settings. Do not update the baseline silently.

## Synthetic snes2asm test

Use a disposable folder and the pinned public checkout below. This separate experiment needs network access for the tool and dependency unless already cached. The command constructs a new blank image with a small test program. It never opens RS3. Run with Python 3.11 on the command path.

```bash
(
set -eu
lab=$(mktemp -d)
echo "Synthetic test folder: $lab"
cd "$lab"
git clone -q https://github.com/nathancassano/snes2asm.git snes-tool
git -C snes-tool checkout -q --detach 04023b0b589042b212f30c92ec7acf6e6bd010e4
python3.11 -m pip install --only-binary=:all: --target ./dependencies PyYAML==6.0.2
export PYTHONPATH="$PWD/snes-tool:$PWD/dependencies"
python3.11 -B - <<'PY'
import struct
from pathlib import Path
a=bytearray([255])*4194304
a[0xffb0:0xffc0]=b'01TEST'+bytes(10)
a[0xffc0:0xffdc]=b'PHASE ZERO'.ljust(21)+bytes.fromhex('31 02 0c 03 00 33 01')
a[0xff00:0xff06]=bytes.fromhex('18 fb 5c 00 00 c0')
a[0xff10]=0x40
a[0:8]=bytes.fromhex('c2 30 a9 34 12 e2 20 db')
for offset in [0xffe4,0xffe6,0xffe8,0xffea,0xffee,0xfff4,0xfff8,0xfffa,0xfffe]:
 struct.pack_into('<H',a,offset,0xff10)
struct.pack_into('<H',a,0xfffc,0xff00)
a[0xffdc:0xffe0]=bytes.fromhex('ff ff 00 00')
cs=sum(a)&65535
struct.pack_into('<HH',a,0xffdc,cs^65535,cs)
Path('synthetic.sfc').write_bytes(a)
from snes2asm.cartridge import Cartridge
cart=Cartridge({})
cart.open('synthetic.sfc')
for addr in [0xff00,0xc0ff00,0xc00000,0xc00001,0xfd1480,0xffffff,0x7e0000,0x802100]:
 print(hex(addr),hex(cart.index(addr)))
PY
python3.11 -B -c 'import snes2asm; snes2asm.main()' synthetic.sfc -o output
)
```

The final command is **expected to fail on this revision**. The CLI recognized HiROM and followed a reset transfer to C0:0000. The address translator returned the exclusive end of the array, and the recursive scan raised `IndexError` in `find_valid_code_recursive`. The scratch folder contains synthetic data only and may be discarded.

| Input bus | Expected file offset | Observed result |
| --- | --- | --- |
| 00:FF00 | 00FF00 | 00FF00 |
| C0:FF00 | 00FF00 | rejected |
| C0:0000 | 000000 | 400000 |
| C0:0001 | 000001 | rejected |
| FD:1480 | 3D1480 | rejected |
| FF:FFFF | 3FFFFF | rejected |
| 7E:0000 | reject WRAM | rejected |
| 80:2100 | reject I/O | 002100 |

The [pinned mapper](https://github.com/nathancassano/snes2asm/blob/04023b0b589042b212f30c92ec7acf6e6bd010e4/snes2asm/cartridge.py#L101-L120) builds a mask of `7FFFFF` for this size and accepts equality with the array length. A future evaluation should test both bus classification and the upper bound before measuring code discovery. An alternate bank-scan mode would test a different algorithm.
