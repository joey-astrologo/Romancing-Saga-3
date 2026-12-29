"""Exercise the actual first-use and overwrite tile transfers on disposable media."""
from functools import partial

from english.menu_checks import controller
from .boards import save_keys
from .first_use import OPEN, RANDOM, T
from .media import ordinary_play, play, pp, require, start
from .probe import ERASED, image


def first_use(rom, slot):
    # The prompt occupies rows 11/13, 17/19 or 23/25. Empty straddles
    # the two lines and must return intact on cancel.
    keys = OPEN | pp.pulse({T+550:"b"})
    if slot:
        keys.update(pp.pulse({T+316:"down" if slot==1 else "up"}))
    at = T+510
    end = T+720
    result = play(end,keys,[at,end],seed=RANDOM,vram=True)
    v = result["vram"][at]
    w = result["ram"][at]
    p = 0xbb1c+slot*6*64
    require(w[0x1fb5]==w[0x648]==1 and w[0x6dc]==slot+1,"Wrong first-use row or default")
    require(v[0x3b80:0x3e80:2]==rom[0x4d3b80:0x4d3d00],"Partial first-use warning")
    require(v[p:p+6]==v[p+64:p+70]==bytes.fromhex("0020")*3,"Clipped Empty")
    back = result["vram"][end]
    require(back[p:p+6]==bytes.fromhex("9423 9823 9c23") and
            back[p+64:p+70]==bytes.fromhex("9623 9a23 9e23"),"Empty did not return")
    require(result["media"][at]==result["save"]==RANDOM,"Write without consent")


def overwrite(rom):
    _,seed = start(7)
    keys = {n:k for n,k in save_keys().items() if n<1300} | pp.pulse({1420:"b"})
    result = play(1550,keys,[1380],seed=seed,vram=True)
    w = result["ram"][1380]
    v = result["vram"][1380]
    require(w[0x1fb5]==w[0x648]==0 and result["save"]==seed,"Ordinary overwrite/cancel")
    # The English twelve-cell question is a separate, indexed dictionary.
    tiles = bytearray()
    for p in range(0x16b938,0x16b950,2):
        a = 0x160000+int.from_bytes(rom[p:p+2],"little")
        tiles.extend(rom[a:a+32])
    require(v[0x3b80:0x3e80:2]==tiles,"Unexpected overwrite warning")


if __name__=="__main__":
    raw = image()
    controller(partial(ordinary_play,vram=True),raw,ERASED)
    for i in range(3):
        first_use(raw,i)
    overwrite(raw)
    print("PASS all first-use rows, whole warnings, ordinary overwrite and cancellation")
