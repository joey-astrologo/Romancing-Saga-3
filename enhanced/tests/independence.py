"""Full boards, mixed ordinary/NG+ overwrites and delayed joins after reuse."""
from concurrent.futures import ThreadPoolExecutor
from itertools import product
from .boards import save_keys
from .growth import match, profile
from .joins import active, command
from .media import (ERASED, TEST, cold, fixture, inspect, load_keys, only, packet,
                    page, play, pp, replace, require, route, select, start, word)


def full(src):
    plain = page(fixture(),0)
    trained = page((TEST/"trained7").read_bytes(),0)
    seed = ERASED
    for i in range(3):
        side = i%2
        seed = replace(seed,i,packet(plain,i,65534),1-side)
        seed = replace(seed,i,packet(trained if i==src else plain,i,65535),side)
    return seed


def overwrite(seed,src,dst):
    old = select(seed)
    side = int(page(seed,dst)==old[dst])
    data = play(1810,save_keys(src,dst),[1800],seed=seed)
    updated = data["save"]
    pg = only(seed,updated,dst,side)
    inspect(pg,dst,(word(old[dst],8)+1)&65535,bool(old[src][7]))
    require(select(updated)[dst]==pg and data["ram"][1800][0x1f95]==dst,"Live source switch")
    return updated


def pair(job):
    src,dst = job
    seed = full(src)
    baseline = profile(select(seed)[src],12)
    _,out = start(7,seed,src,dst)
    pg = select(out)[dst]
    require(word(pg,8)==0 and profile(pg,12)[:24]==baseline[:24] and not pg[0xf04+12],
            "Pending or generation wrap")
    # Use actual Save twice. Overwrite the old donor with an unrelated
    # ordinary game or, on a self-restart, retire the former backup.
    other = next(i for i in range(3) if i not in (src,dst))
    if src!=dst:
        out = overwrite(out,other,src)
        out = overwrite(out,other,src)
        ordinary = profile(select(seed)[other],12)
        require(ordinary[1]==4 and ordinary[2:24]!=baseline[2:24] and
                all(profile(page(out,src,s),12)==ordinary and page(out,src,s)[7]==0
                    for s in (0,1)),"Former development survived in the overwritten slot")
    out = overwrite(out,dst,dst)
    require(all(page(out,dst,s)[7]==1 for s in (0,1)),"Former backup survived")
    w = cold(out,7,dst)
    require(w[0x1f95]==dst and w[0x1f93]==2,"Indirect load")
    result = play(1100,load_keys(dst),[1050],seed=out,edits={950:command(38,12)})
    w = result["ram"][1050]
    require(w[0x1fcc]==1 and result["save"]==out,"Unexpected write or missing merge")
    match(active(w,1),baseline,"after source replacement")
    print("PASS independent",src,dst)


def cancel():
    seed = full(0)
    t,keys = route(7,0,0,{0,1,2})
    keys = {f:b for f,b in keys.items() if f<t+400} | pp.pulse({t+450:"b"})
    result = play(t+630,keys,[t+410,t+612],seed=seed)
    require(result["save"]==seed and result["ram"][t+410][0x1f93]==2,
            "Cancellation or selection wrote media")
    print("PASS occupied source cancel")


def backup():
    seed = full(0)
    before = select(seed)[0]
    _,fresh = start(7,seed,0,0)
    require(page(fresh,0)==before and cold(fresh,7)[0x1f93]==2,"Automatic backup")
    # The original title can move its cursor on X. The old shortcut
    # sequence now reaches the New Game question with No selected.
    keys = pp.pulse({120:"start",310:"x",420:"y",545:"a",700:"y"})
    data = play(970,keys,[380,500,970],seed=fresh)
    require(data["save"]==fresh and all(data["ram"][t][0x1fa4]==0 for t in (380,500))
            and data["ram"][970][0x1fa4:0x1fa6]==bytes([1,1])
            and not data["ram"][970][0x1f93],"Exposed rollback")
    # Spoil the new commit. Continue can still load the older ordinary run.
    damaged = replace(fresh,0,page(fresh,0,1)[:-1]+bytes(1),1)
    require(not cold(damaged,7)[0x1f93],"Fallback to previous ordinary page")
    print("PASS private backup, inert undo inputs and automatic recovery")


def continuous():
    # One boot, no reloads. Save to B, A, A, C after selecting A on a
    # full board. Retire both former source pages before a late arrival.
    seed = full(0)
    baseline = profile(select(seed)[0],12)
    t,keys = route(7,0,1,{0,1,2})
    for offset in (0,900,1800,2700):
        actions = {680:"b",760:"b"}
        if offset:
            actions.update({60:"select",190:"up",240:"a",360:"a",430:"a",
                            465:"a",490:"a",570:"a"})
        if offset in (900,2700):
            actions[317] = "up"
        keys |= pp.pulse({t+offset+f:key for f,key in actions.items()})
    marks = [t+f for f in (610,1510,2410,3310,3730)]
    data = play(t+3790,keys,marks,seed=seed,edits={t+3650:command(38,12)})
    before = seed
    for mark,dst in zip(marks,(1,0,0,2)):
        w = data["ram"][mark]
        after = data["media"][mark]
        old = select(before)[dst]
        new = only(before,after,dst,int(page(before,dst)==old))
        inspect(new,dst,(word(old,8)+1)&65535,True)
        require(select(after)[dst]==new and w[0x1f95]==dst and not w[0x1f9f] and
                profile(new,12)[:24]==baseline[:24] and not new[0xf04+12],
                "Live pending profile")
        before = after
    last = data["ram"][marks[-1]]
    require(all(page(before,0,s)[7]==1 for s in (0,1)) and data["save"]==before and
            last[0x1fcc]==1 and last[0x1f95]==2,"Live rebind or donor retirement")
    match(active(last,1),baseline,"uninterrupted session")
    print("PASS four consecutive saves across all slots and delayed join without reboot")


def main():
    with ThreadPoolExecutor(4) as pool:
        checks = [pool.submit(f) for f in (cancel,backup,continuous)]
        list(pool.map(pair,product(range(3),repeat=2)))
        for f in checks:
            f.result()


if __name__=="__main__":
    main()
