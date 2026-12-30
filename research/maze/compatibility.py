"""Isolated v5 controls on Mesen and Snes9x. Never take user media as input."""
from struct import unpack_from

from enhanced.tests import retro
from enhanced.tests.boards import save_keys
from research import require
from . import allrooms,board,field,ground,traverse
from .field import probe,media
from .ground import HUB,IDS,STARTS


def status(ram):
    return (int.from_bytes(ram[0x1300:0x1303],"little"),unpack_from("<H",ram,0xd0a7)[0],
            *unpack_from("<HH",ram,0xd9aa),ram[0x76],ram[0x1f80])


def continue_on(raw,data,slot,number,pos):
    check = retro.play(960,media.load_keys(slot),[900],seed=data,raw=raw)
    require(check['save']==data and status(check['ram'][900])==
            (0xff00b1,number,pos[0]*8,pos[1]*8,0,slot),"Cold Continue on alternate core")
    return check["binary"]


def controls(grounds,ext,donor):
    raw = ext.raw
    hub = traverse.seed(grounds[HUB],donor)
    log = {}
    for name in (HUB,allrooms.ROOMS[15],allrooms.WOOD):
        xy = grounds[name].check(STARTS[name])
        seed = traverse.seed(grounds[name],donor)
        # Mesen creates slot 2. Snes9x reloads it and creates its next generation.
        _,written = probe.run("atlas-exchange-"+name,1650,save_keys(0,1),seed=seed,raw=raw,
                              refresh=field.COLD)
        media.only(seed,written,1)
        traverse.snapshot(written,1,IDS[name],xy)
        binary = continue_on(raw,written,1,IDS[name],xy)
        again = retro.play(1650,save_keys(1),seed=written,raw=raw)["save"]
        page = media.only(written,again,1,1)
        require(media.select(again)[1]==page,"Committed generation")
        media.inspect(page,1,1)
        row,check = probe.run("atlas-import-"+name,960,media.load_keys(1),raw=raw,seed=again,
            refresh=field.COLD,observe='if n==900 then record("loaded",w(0xd0a7),w(0xd9aa),w(0xd9ac),b(0x1f80)) end')
        require(check==again and len(row)==1 and tuple(int(v,16) for v in row[0][2:])==
                (IDS[name],xy[0]*8,xy[1]*8,1),"Cross-core exchange")
        log[name] = [probe.sha(written),probe.sha(again)]

    for invalid in (ground.BASE+len(IDS),0x8380,0xffff):
        bad = board.donor(donor,invalid,6,56)
        continue_on(raw,bad,0,IDS[HUB],STARTS[HUB])
    print("PASS alternate core, journal exchange and missing rooms",flush=True)
    keys = media.load_keys(0)
    keys.update(dict.fromkeys(range(910,937),"up"))
    keys[1150] = "a"
    keys[1520] = "down"
    result = retro.play(1860,keys,[960,1390,1860],seed=hub,raw=raw)
    require(result["save"]==hub and [status(ram)[1:5] for ram in result["ram"].values()]==
            [(896,256,184,1),(897,240,616,0),(896,256,192,0)],"Alternate core VM round trip")

    # A page with a foreign schema is unsupported even with a valid CRC.
    foreign = bytearray(media.page(hub,0))
    foreign[4] = 255
    torn = bytes(foreign[:-1])+b'\0'
    for page in (media.seal(foreign),torn):
        invalid = media.replace(hub,0,page)
        question = media.pp.pulse({**media.NEW,520:"up",570:"down",620:"y"})
        result = retro.play(710,question,[710],seed=invalid,raw=raw)
        w = result['ram'][710]
        require(result["save"]==invalid and w[0x1fa4:0x1fa6]==bytes([1,1])
                and w[0x1fab]==2 and not w[0x1f93],"Invalid donor accepted")
    failed = media.replace(hub,0,b'!'*4096,1)
    continue_on(raw,failed,0,IDS[HUB],STARTS[HUB])
    blocked = retro.play(1650,save_keys(),[1640],seed=failed,raw=raw)
    require(blocked["save"]==failed and blocked["ram"][1640][0x1f9f]==1,
            "Degraded slot overwritten")
    rescued = retro.play(1650,save_keys(0,2),seed=failed,raw=raw)['save']
    media.only(failed,rescued,2)
    continue_on(raw,rescued,2,IDS[HUB],STARTS[HUB])
    # A fresh NG+ started from a dungeon donor must arrive in normal Julian's
    # opening. Only normal map snapshots go back to the unmodified reader.
    t,keys = media.route(0,0,1)
    _,fresh = probe.run("atlas-plus-donor",t+600,keys,seed=hub,raw=raw,refresh=field.COLD)
    body = media.inspect(media.only(hub,fresh,1),1,0,True)
    require(body[261:264]==bytes([80,80,2]) and body[-768:-766]==bytes([12,58]),"NG+ map leaked")
    plain = media.replace(donor,1,media.page(fresh,1))
    continue_on(ext.stock,plain,1,592,(12,58))
    print("PASS torn, foreign, degraded, rescue and NG+ donor",flush=True)
    return dict(snes9x=binary,exchange=log,plus=probe.sha(fresh),rescue=probe.sha(rescued))


if __name__=="__main__":
    grounds,_,_,ext = allrooms.build()
    print(controls(grounds,ext,field.julian()))
