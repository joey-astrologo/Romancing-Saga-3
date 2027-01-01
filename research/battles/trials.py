"""Controlled battles on the game candidate and input-only practice sessions."""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from research import require
from . import native, prototype

DRILLS = ("spells","physical","delta")
KEYS = "1370down 1460:1580:30a"
PHOTOS = {"spells":(1425,1890,2350,3525), "physical":(1425,2620,3525), "delta":(1425,2190,3525)}
CONTROLS = ("gap8","gap9","next","shield","guarder","clear","escape","blade","wall20","wall21","fire")
CASES = {
    "reverse":dict(delta=3,frames=1420),
    "crescent":dict(delta=9,frames=1420),
    "none":dict(fp=0,frames=1620),
    "one":dict(fp=1,frames=1620),
    "short":dict(missing=True,frames=1620),
    "locked":dict(locked=True,frames=1420),
    **{name:dict(enemy=move) for name, move in native.SPELLS.items()},
    "inactive":dict(unarm=True),
    "excluded":dict(enemy=0xc2),
    "first":dict(group=0),
    "second":dict(group=1),
    "removed":dict(group=0,removed=True),
    "fallen":dict(group=0,defeated=True),
    "alone":dict(defeated=True),
    "twice":dict(pair=True,fp=3,frames=2820),
    "spent":dict(pair=True,full=True,frames=4050),
    "recovery":dict(pair=True,full=True,enemy=0x48,frames=4400),
    "basic":dict(waiver=1),
    "spark-free":dict(waiver=2),
}
SETUPS = {name:dict({"frames":2560,"fp":2,"rng":20,"enemy":0xcd,"proto":True},**extra)
          for name,extra in CASES.items()}


def without_rings(seed):
    from research.maze.visits import revise

    def remove(body):
        for p in range(41,41+6*41,41):
            require(body[p]==0xf7,"Expected Mage Ring")
            body[p] = 0xff
    return revise(seed,remove)


def capture(rom, seed, folder, baseline):
    images = {key:prototype.drill(rom,key) for key in DRILLS}
    lab, labels = prototype.matrix(rom)
    observer = Path(__file__).with_name("observe.lua").read_text()
    with ThreadPoolExecutor(3) as pool:
        def submit(key,raw,battery=seed,**route):
            return pool.submit(native.replay,key,raw,battery,folder,**route)
        jobs = {"matrix":submit("matrix",lab,setup=dict(frames=1240,**labels),
                                observer="matrix.lua",steps="",photos=())}
        for key,image in images.items():
            jobs[key] = submit(key,image,setup=dict(frames=3670),observer="drill.lua",
                               steps=KEYS+" 3500a",photos=PHOTOS[key])
        for key,cfg in SETUPS.items():
            jobs[key] = submit(key,rom,setup=cfg,extra=observer,steps=KEYS,photos=())
        for key in CONTROLS:
            jobs[key] = submit(key,rom,setup=dict(native.CASES[key],proto=True))
        opts = dict(native.CASES["fire"],proto=True)
        jobs["fire-control"] = submit("fire-control",baseline,setup=opts)
        jobs["fire-bare"] = submit("fire-bare",rom,without_rings(seed),setup=opts)
    return images,{name:job.result() for name,job in jobs.items()}
