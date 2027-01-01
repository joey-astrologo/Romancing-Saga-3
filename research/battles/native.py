"""Cold battle probes. All actor and command controls live in disposable WRAM."""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from tempfile import TemporaryDirectory
import json
import subprocess

from research import OUT, checked, require
from tools import persistence
from tools.cartridge import sha
from tools.mesen import environment

ROOT = OUT / "battle-review"
ROM = "build/rs3.sfc"
SEED = "06bf2b473ba0cec624c4d6cfa4cbfa2cf724fab9609c6c4d1f5bbd9b38472ac4"
SPELLS = {"bolt": 0xcd, "sun": 0xc6, "freeze": 0xcf, "thunder": 0xc4}
SKULL = dict(enemy=0x48, level=3, roll=406)
CASES = {
    **{name: dict(enemy=move, rng=20) for name, move in SPELLS.items()},
    "physical": dict(SKULL, rng=20),
    "disabled": dict(enemy=0xcd, rng=20, unarm=True),
    "round": dict(enemy=0xcd, full=True, frames=4270),
    "empty": dict(fp=0, frames=1500),
    "diagnostic": dict(enemy=0xcd, rng=20, bypass=True),
    "twice": dict(enemy=0xcd, rng=20, bypass=True, fp=3, pair=True, frames=2850),
    "group": dict(group=0, enemy=0xcd, rng=20),
    "first": dict(group=0, enemy=0xcd, rng=20, bypass=True),
    "second": dict(group=1, enemy=0xcd, rng=20, bypass=True),
    "reverse": dict(delta=3, frames=1420),
    "crescent": dict(delta=9, frames=1420),
    "gap9": SKULL, "gap8": dict(SKULL, level=4), "next": dict(SKULL, level=4, roll=391),
    "clear": dict(SKULL, guard=0, rng=20),
    "shield": dict(SKULL, guard=228, rng=20),
    "guarder": dict(SKULL, guard=100, rng=20),
    "blade": dict(player=0x25, item=0x13, finish=True, frames=2660),
    "mismatch": dict(player=0x25, item=0x13, slot=1, finish=True, frames=2660),
    "cane": dict(player=0x59, item=0x2f, finish=True, frames=2660),
    "spark": dict(spark=True, slot=1, finish=True, frames=2750),
    "stale": dict(spark=True, slot=0, finish=True, frames=2750),
    "escape": dict(frames=2150),
    "loss": dict(wipe=1, frames=2300), "ko": dict(wipe=2, frames=2300),
    "slam": dict(player=0x52, item=0x40, frames=2700),
    "fire": dict(player=0xb6, kind=1, frames=2800),
    "wall20": dict(formation=7, wall=True, fp=4, proficiency=20, frames=2700),
    "wall21": dict(formation=7, wall=True, fp=4, proficiency=21, frames=2700),
}
PHOTOS = {"bolt": (1420, 1726), "disabled": (1726,), "diagnostic": (1845, 1890),
          "first": (1845,), "second": (1845,), "empty": (1420,), "reverse": (1390,), "crescent": (1390,)}
WORMHOLE = set(SPELLS) | {"disabled", "physical", "round", "empty", "diagnostic", "twice",
                          "group", "first", "second"}


def extended_seed():
    report = OUT / "quest-review/report.json"
    require(report.exists(), "Generate the disposable 8I2 starts first (make phase8i2)")
    folder = Path(json.loads(report.read_text())["folder"])
    src = (folder / "15-charl.command").resolve(strict=True).with_name("seed.srm")
    raw = src.read_bytes()
    require(sha(raw) == SEED, "Expected the unmodified start 15 seed")
    return raw


def private_seed():
    from enhanced.tests import media

    raw = extended_seed()
    body = media.inspect(media.page(raw, 0), 0)
    # Replace the extended header with the original first-slot checksum.
    slot = persistence.checksum(body, 0).to_bytes(2, "little") + body[2:]
    require(len(slot) == 2730, "Wrong original slot size")
    return (b"\xff\x00" + slot).ljust(8192, b"\xff")


def script(name, options, *, steps=None, photos=None, extra="", observer="round.lua", slot=0):
    from enhanced.tests import probe
    from research.maze.trials import buttons

    keys = "1460:1580:30a"
    if name in WORMHOLE or options.get("wall"):
        keys = "1370down " + keys
    elif options.get("wipe"):
        keys = "1400:1920:30a"
    elif name == "escape":
        keys = "1370r 1460a"
    if steps is not None:
        keys = steps
    if photos is None:
        photos = PHOTOS.get(name, ())
    fields = [f"{k}={json.dumps(v)}" for k, v in options.items()]
    fields.append("photos={" + ",".join(f"[{p}]=true" for p in photos) + "}")
    return "\n".join([Path("tests/mesen/routes.lua").read_text(),
                      "local keys=" + probe.lua(buttons(keys,slot=slot)),
                      "local case={" + ",".join(fields) + "}",
                      extra, Path(__file__).with_name(observer).read_text()])


def replay(name, rom, seed, folder, *, setup=None, **route):
    from PIL import Image
    from research.maze.playtest import PROFILE, mesen

    options = {"frames": 2400, **(CASES[name] if setup is None else setup)}
    with TemporaryDirectory() as home:
        temp = Path(home)
        env = environment(temp, RS3_SURVEY_ROUTE=name, TMPDIR=home)
        cart, lua = temp/"case.sfc", temp/"case.lua"
        cart.write_bytes(rom)
        save = temp/PROFILE/"Saves/case.srm"
        save.parent.mkdir(exist_ok=True)
        save.write_bytes(seed)
        lua.write_text(script(name, options, **route))
        proc = subprocess.run([mesen(), "--testrunner", "--timeout=55", cart, lua],
                              env=env, cwd=temp, capture_output=True, timeout=75)
        trace = temp/"survey.tsv"
        lines = trace.read_text().splitlines() if trace.exists() else []
        require(proc.returncode == 0 and lines and lines[-1] == f"DONE {options['frames']} {name}",
                f"Unfinished {name} {proc.returncode} {proc.stdout[-300:]} {proc.stderr[-300:]}")
        require(save.read_bytes() == seed and cart.read_bytes() == rom, f"Media changed in {name}")
    photos, log = [], []
    for line in lines:
        if line.startswith("screen "):
            _, frame, label, data = line.split()
            require(frame == label, "Screen frame changed")
            photos.append(int(frame))
            size = (512,478) if len(data)==512*478*6 else (256,239)
            require(len(data)==size[0]*size[1]*6, f"Unexpected frame size in {name}")
            Image.frombytes("RGB", size, bytes.fromhex(data)).save(folder/f"{name}-{frame}.png")
        else:
            log.append(line)
    require(tuple(photos) == route.get("photos", PHOTOS.get(name, ())), f"Missing captures in {name}")
    (folder/f"{name}.txt").write_text("\n".join(log) + "\n")
    print("Captured", name, flush=True)
    return log


def capture(names, folder=ROOT):
    folder.mkdir(exist_ok=True, parents=True)
    rom, seed = checked(ROM).read_bytes(), private_seed()
    with ThreadPoolExecutor(3) as pool:
        jobs = {name: pool.submit(replay, name, rom, seed, folder) for name in names}
        return {name: job.result() for name, job in jobs.items()}
