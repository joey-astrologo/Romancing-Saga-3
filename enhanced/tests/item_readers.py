"""Positive consumer controls on disposable images and two real forest commands."""
from concurrent.futures import ThreadPoolExecutor

from tools.review.cores import pixels
from english import journeys
from .accessory_play import BONUS, EQUIP, ITEMS, grant, menu
from .availability import bag
from .media import fixture, load_keys, ordinary_play, play, pp, require
from .probe import image


def variant(source,kind):
    rom = bytearray(source)
    if kind=="unused":
        for a,b in ((0x440000,0x441000),(0x4415a0,0x442000),(0x442e00,0x445f00)):
            rom[a:b] = bytes(x^0xa5 for x in rom[a:b])
    elif kind=="text":
        rom[0x442000:0x442e00] = bytes(3584)
    elif kind=="stat":
        rom[0x441000+(246-96)*9+7] = 0
    for p in (0xffdc,0x40ffdc):
        total = sum(rom)&65535
        rom[p:p+4] = (total^65535).to_bytes(2,"little")+total.to_bytes(2,"little")
    return bytes(rom)


def menu_controls(seed):
    raw = image()
    frames = (1080,1620,1890,2160,2430,2520,2610)
    def replay(kind):
        d = play(2710,menu(EQUIP),frames,frames,seed=seed,raw=variant(raw,kind))
        w = d["ram"][2610]
        require(d["save"]==seed and w[0xf04b:0xf04f]==ITEMS,"Control did not equip")
        for j,t in enumerate(frames[1:5]):
            require(d["ram"][t][0x675:0x678]==bytes([68+4*j,66,90]),"Wrong help row")
        return d["video"],w[0x3d88:0x3d8f]
    control,stats = replay("linked")
    require(stats==BONUS and replay("unused")==(control,stats),"Read from held mirror")
    for kind in ("stat","text"):
        shots,values = replay(kind)
        changed = [t for t in frames if shots[t]!=control[t]]
        if kind=="stat":
            require(changed==[2610] and values==BONUS[:5]+bytes(2),f"Stat control {changed}")
        else:
            require(changed==list(frames[1:6]) and values==stats,f"Text control {changed}")
    print("PASS 44 mirror perturbations, visible help and status controls")


def inventory():
    # Navigate past the new items to a field item and an original
    # three-line row, then back. No stack may be consumed in this test.
    stacks = bag([(i,2) for i in (*ITEMS,228,3,211)])
    frames = (1350,1440,1530,1620,1710,1800,1890)
    seed = fixture()
    d = play(2050,menu("down down down a down down down down down up"),frames,frames,
             seed=seed,edits={830:[[0xf32a,stacks.hex()]]})
    # The left portrait animates independently. Compare every visible
    # pixel in the item pane, including the cursor and help background.
    def pane(t):
        w,h,*_ = d["frames"][str(t)]
        require((w,h)==(512,224),"Inventory geometry")
        data = pixels(d,t)
        return b"".join(data[3*(y*w+256):3*(y+1)*w] for y in range(h))
    panes = [pane(t) for t in frames]
    require(all(w[0xf32a:0xf36a]==stacks for w in d["ram"].values()) and
            len(set(panes))==6 and panes[4]==panes[6] and
            d["save"]==seed,"Bag redraw or state")
    print("PASS inventory names, highlight and help transitions")


def forest(weapon):
    # The forest formation actually has Khalid first in combat despite
    # him being fifth in the field. Assign inventory, skill IDs and points
    # before the encounter, then make the choice entirely by controller.
    gear = [[0xf04b,"f6f7f8f9"],[0xf037,"15111312"],[0xf24b,"f6f7f8f9"],
            [0xf01a,"1e1e1e1e"],[0xf247,"08ffffff"],[0xf237,"15111312"],
            [0xf21a,"1e1e1e1e"],[0xf23f,"abacaaffffffffff"]]
    # After the New Game question the roaming encounter happens sooner.
    # Stop the archived D-pad sequence on the magic or weapon command
    # before directional repeat changes Khalid's selection.
    stop = 10950 if weapon else 10540
    key = {f:v for f,v in journeys.keys(0).items() if f<stop}
    key.update(pp.pulse({t:"a" for t in range(stop+100,11900,30)}))
    before,after = stop+50,11800
    result = ordinary_play(11900,key,[before,after],edits={9220:gear})
    b,a = (result["ram"][t] for t in (before,after))
    require(b[0x2280]==4 and b[0x22cb:0x22cf]==ITEMS and b[0x229a:0x229e]==bytes([30])*4 and
            (b[0x942],b[0x93b])==((21,3) if weapon else (172,2)) and
            a[0x229a:0x229e]==bytes([27,30,30,30] if weapon else [30,30,28,30]),
            "Battle display and charge")
    print("PASS Khalid",b[0x942],b[0x93b],a[0x229a:0x229e].hex())


def main():
    journeys.stage()
    with ThreadPoolExecutor(3) as pool:
        jobs = [pool.submit(forest,wp) for wp in (False,True)]
        jobs.append(pool.submit(inventory))
        menu_controls(grant())
        for job in jobs:
            job.result()


if __name__=="__main__":
    main()
