"""Controller exchange between independent frontends, cold processes only."""
from concurrent.futures import ThreadPoolExecutor
from research.c1.pages import cores
from tools.cartridge import sha
from .media import (TEST, cold, fixture, inspect, load_keys, only, page, play,
                    pp, require)
from .probe import run


def save_keys(slot=0,target=None):
    keys = {890:"select",1020:"up",1070:"a",1220:"a",1330:"a",1410:"a"}
    if target is not None and slot!=target:
        keys[1170] = "down" if (target-slot)%3==1 else "up"
    return load_keys(slot)|pp.pulse(keys)


def exchange(loader):
    name,core,mode = loader
    seed = fixture()
    def boot(s,keys,suffix):
        if name=="mesen":
            return run("board"+suffix,1650,keys,seed=s)[1]
        return play(1650,keys,seed=s,core=core,mode=None if mode=="auto" else mode)["save"]
    backup = boot(seed,save_keys(),"first")
    b = inspect(only(seed,backup,0,1),0,1)
    require(b[2]==7,"Wrong leader")
    cold(backup,7)
    again = boot(backup,save_keys(),"next")
    inspect(only(backup,again,0),0,2)
    cold(again,7)
    family = (TEST/"fork7").read_bytes()
    child = boot(family,save_keys(2),"child")
    carried = inspect(only(family,child,2,1),2,1,True)
    require(carried[0x111:0x113]==(9876).to_bytes(2,"little"),"Lost gold")
    cold(child,7,2)
    print(name,sha(core.read_bytes())[:12],sha(backup),sha(again),sha(child))
    return name


def main():
    jobs = [entry for entry in cores() if not entry[0].endswith("-auto")]
    with ThreadPoolExecutor(3) as pool:
        results = list(pool.map(exchange,jobs))
    require(len(results)==9,"Incomplete loader list")


if __name__=="__main__":
    main()
