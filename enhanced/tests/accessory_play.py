"""8F2. Controlled grants in WRAM only. Exercise actual menus and save on every board."""
from concurrent.futures import ThreadPoolExecutor

from enhanced import ROOT
from research.c1.pages import cores
from .availability import bag, count
from .joins import command
from .media import (cold, fixture, inspect, load_keys, only, play, pp, require, route,
                    select, start)
from .probe import image, run

ITEMS = bytes(range(246,250))
STORE = bytes(range(1,5))
EMPTY = b"\xff"*4
PICK = "a a down down down down a a"
EQUIP = PICK+" down a a down a a down a a b b up a a a a"
BONUS = bytes([5,5,0,0,5,5,0])


def menu(tape,first=1020):
    return load_keys(0)|pp.pulse({890:"select",**{first+90*i:v for i,v in enumerate(tape.split())}})


def grant():
    _,seed = start(7,edits={route(7)[0]+310:[[0xf04b,EMPTY.hex()],
             [0xf32a,bag([(i,1) for i in ITEMS]).hex()],[0xf460,STORE.hex()]]})
    w = cold(seed,7)
    require(w[0xf460:0xf464]==STORE and w[0xf04b:0xf04f]==EMPTY and
            all(count(w,i)==1 for i in ITEMS),"Missing grant")
    return seed


def vault(seed):
    # Open the original warehouse service via the same request fixture as
    # tests/mesen/extra_menus.lua. Only the controller moves the necklace.
    body = """
local staged=false
hook(0xc53000,function()
    if frame<830 or staged then return end
    staged=true
    emu.write(0x600,7,emu.memType.snesWorkRam)
    emu.write(0x601,0,emu.memType.snesWorkRam)
end)
"""
    obs = 'if n==990 or n==1350 or n==1800 then record("item",hex(0xf32a,8),hex(0xf460,4)) end'
    keys = menu("a a a b down a a a b b",1040)
    rows,out = run("accessoryVault",2200,keys,body,seed=seed,observe=obs)
    require([row[2:] for row in rows]==[["F601F701F801F901","01020304"],
                ["F701F801F901FF00","02020304"],["F701F801F901F601","01020304"]]
            and out==seed,"Warehouse deposit and withdrawal")
    print("PASS vault controller exchange")


def mesen(seed,keys):
    src = (ROOT/"research/c1/monitor.lua").read_text()
    body = src[:src.index("local function note")]+src[src.index("local nmi,"):]
    body += """
local armor,text,bad=0,0,0
hook(0x440000,function(a)
    if a>=0x441000 and a<0x4415a0 then armor=armor+1
    elseif a>=0x442000 and a<0x442e00 then text=text+1
    else bad=bad+1 end
end,0x445eff,emu.callbackType.read)
hook(0x440000,function() bad=bad+1 end,0x445eff)
"""
    obs = 'if n==2610 then record("status",hex(0x3d88,7)) end'
    finish = 'record("hits",armor,text,bad,nmi,launch)'
    rows,out = run("accessoryMenu",3400,keys,body,seed=seed,observe=obs,finish=finish)
    hits, = [[int(x,16) for x in row[2:]] for row in rows if row[0]=="hits"]
    require(min(hits[:2]+hits[3:])>0 and not hits[2] and
            not any(r[0]=="auditChannel" and int(r[5],16)==0x44 for r in rows)
            and [bytes.fromhex(r[2]) for r in rows if r[0]=="status"]==[BONUS],
            f"Unexpected access {rows[:4]}")
    print("PASS armor, tiles, foreign accesses, NMI, transfers",hits)
    return out


def equipped(seed,loader):
    name,core,mode = loader
    keys = menu(EQUIP)
    if name=="mesen":
        out = mesen(seed,keys)
    else:
        out = play(3400,keys,seed=seed,core=core,mode=None if mode=="auto" else mode)["save"]
    inspect(only(seed,out,0,1),0,1)
    check = cold(out,7)
    require(check[0xf04b:0xf04f]==ITEMS and check[0xf460:0xf464]==STORE and
            not any(count(check,i) for i in ITEMS),f"Cold equipment on {name}")
    print("PASS equip four, save and cold reload",name)
    return out


def remove(seed):
    frames = [1620,1710,1980,2070]
    d = play(2300,menu(PICK+" a up a b b"),frames,seed=seed)
    m = d["ram"]
    require(m[1710][0xf04b]==246 and not count(m[1710],246) and
            m[1980][0xf04b:0xf04f]==EMPTY and count(m[1980],246)==1 and
            not any(m[2070][0x3d88:0x3d8f]) and d["save"]==seed,"Remove without saving")
    print("PASS remove, stat recomputation and no autosave")


def inheritance(seed):
    # Equipped, stored, carried in the bag and dismissed. Add a second
    # character through the real roster service and save with the pad.
    keys = load_keys(0)|pp.pulse({1530:"select",1660:"up",1710:"a",1860:"a",1970:"a"})
    d = play(2290,keys,[1000,1120,1360],seed=seed,edits={
        930:command(38,12),1030:[[0xf0cb,ITEMS.hex()],[0xf32a,bag([(i,1) for i in ITEMS]).hex()]],
        1220:command(39,12)})
    require([w[0xf319] for w in d["ram"].values()]==[2,2,1] and d["save"]!=seed,
            "Member did not join, depart and save")
    parent = d["save"]
    w = cold(parent,7)
    require(w[0xf04b:0xf04f]==ITEMS and w[0xf460:0xf464]==STORE and
            all(count(w,i)==1 for i in ITEMS),"Member inventory after dismissal")
    child,board = start(7,parent,0,1)
    require(select(board)[0]==select(parent)[0],"Parent changed")
    for m in (child,cold(board,7,1)):
        require(m[0xf460:0xf464]==bytes([4,5,6,7]) and
                not any(i in m[0xf04b:0xf04f] or count(m,i) for i in ITEMS),
                f"Equipped/reserve/bag/storage transfer {m[0xf460:0xf464].hex()}")
    grand,_ = start(7,board,1,1)
    require(grand[0xf460:0xf464]==bytes([4,5,6,7]),"Gear duplicated at second restart")
    print("PASS active, reserve, bag and store, two generations")


def main():
    rom = image()
    require(rom[0x3e9764:0x3e976c]==bytes(8) and rom[0x3e9b44:0x3e9b4c]==b"\x0a\0"*4,
            "Field use or item valuation")
    seed = grant()
    loaders = [c for c in cores() if not c[0].endswith("-auto")]
    require(len(loaders)==9,"Missing loader")
    with ThreadPoolExecutor(4) as pool:
        jobs = [pool.submit(fn,seed) for fn in (remove,vault)]
        ports = [pool.submit(equipped,seed,entry) for entry in loaders]
        jobs.append(pool.submit(inheritance,ports[0].result()))
        for j in jobs+ports:
            j.result()


if __name__=="__main__":
    main()
