"""Check the New Game route, visible Mode 5 tilemaps and read-only selection."""
from english.catalog import CATALOG, Font, read
from english.menus import cells
from tools.review.cores import pixels
from .media import (CARRY, ERASED, PICKER, PLAIN, TEST, arrival, fixture, packet,
                    page, play, pp, replace, require, route, word)
from .probe import run
from .rescue import trapped


def tape(seed,keys,marks,held=()):
    buttons = pp.pulse(keys)
    for start,end in held:
        buttons.update(dict.fromkeys(range(start,end),"a"))
    data = play(max(marks),buttons,marks,marks,seed=seed,vram=True)
    require(data["save"]==seed and all(v==seed for v in data["media"].values()),
            "Menu navigation changed the board")
    return data


def line(data,t,y,x,length):
    """Read both halves of each mapped 16x16 cell, including its ink."""
    require(data["frames"][str(t)][:2]==[512,224],"Expected high resolution")
    v = data["vram"][t]
    row = bytearray()
    for column in range(x,x+length):
        for r in (y,y+1):
            tile = word(v,0xb800+64*r+2*column)&1023
            row.extend(v[16*tile:16*tile+32:2])
    return row


def label(data,t,y,x,width,expected,disabled=False):
    row = cells(Font(read(CATALOG/"bold.json")),expected,width,True)
    if disabled:
        row = bytes(b&(0xaa if i%2 else 0x55) for i,b in enumerate(row))
    require(line(data,t,y,x,width)==row,f"Bad menu text at {t}: {expected}")


def controls():
    # Unfinished six-person party, damaged slot and empty slot. Try both
    # invalid choices, confirm the first slot, then cancel from hero setup
    # and take the plain route. Back once more to the untouched title.
    seed = replace(fixture(0),1,b"!"*4096)
    keys = {**PICKER,750:"down",800:"a",900:"down",960:"a",1060:"down",
            1100:"a",1300:"up",1360:"a",1540:"b",1750:"b",1940:"a",
            2130:"b",2330:"b"}
    marks = [500,720,860,1020,1270,1510,1720,1910,2120,2310,2510]
    data = tape(seed,keys,marks)
    ram = data["ram"]
    require([w[0x1fa4] for w in ram.values()]==[1,2,2,2,3,0,2,1,0,1,0],
            "Wrong forward or cancel route")
    require([ram[t][0x6dc] for t in (720,860,1020,1270)]==[1,2,3,1],
            "Invalid selection escaped or wrong cursor")
    for t in (500,1270,1910,2310):
        require(ram[t][0x1fa5]==1,"Default must be No")
    for t,w in ram.items():
        pending = t==1510
        require(w[0x1f93]==int(pending) and w[0x1f95]==(0 if pending else 255),
                f"Stale carry at {t}")
    # The four animated hero sprites occupy x=48..87. Compare all
    # columns to their right, including both text panels and the hand.
    def hero(t):
        rgb = pixels(data,t)
        return [rgb[(y*512+88)*3:(y+1)*512*3] for y in range(224)]
    require(ram[1510][0x600]==ram[2120][0x600]==5 and
            hero(1510)==hero(2120) and data["frames"]["2510"][0]==256,
            "Hero screen or exit mismatch")
    label(data,500,11,10,12,"Start game with previous data?")
    label(data,500,15,15,2,"Yes")
    label(data,500,18,15,2,"No")
    label(data,720,4,11,5,"Select a save")
    label(data,860,18,14,4,"Unavailable")
    # Compare the native empty and populated rows with ordinary Continue.
    resume = tape(seed,{120:"start",340:"a"},[530])
    for y in (11,12,13,14,24,25):
        start = 0xb800+64*y
        require(data["vram"][720][start:start+64]==resume["vram"][530][start:start+64],
                f"Changed slot layout at {y}")
    empty = line(resume,530,24,14,3)
    require(any(empty) and empty==line(data,1020,24,14,3),"Missing Empty")
    label(data,1270,8,19,8,"Load this save data?")
    label(data,1270,12,22,2,"Yes")
    label(data,1270,15,22,2,"No")
    label(data,1270,21,22,3,"Slot 1")
    names = [line(data,1270,2+4*i,6,8) for i in range(6)]
    require(all(map(any,names)) and len(set(map(bytes,names)))==6 and
            names[0][:192]==line(data,720,11,6,6),"Party name rendering")
    print("PASS both defaults, disabled rows, six names, hero cancel and fresh setup")


def choices():
    blank = tape(ERASED,{120:"start",260:"a",390:"up",480:"a"},[440,630])
    label(blank,440,15,15,2,"Yes",disabled=True)
    label(blank,440,23,12,7,"No usable save data.")
    require(blank["ram"][630][0x600]==5,"Fresh start blocked")
    # Continue may use the older page after a torn write. NG+ may not.
    seed = replace(fixture(7),0,b"!"*4096,1)
    for i in (1,2):
        seed = replace(seed,i,packet(page(fixture(0),0),i))
    keys = {**PICKER,820:"a",1070:"b",1270:"a",1500:"a",1700:"down",1760:"a"}
    data = tape(seed,keys,[720,1000,1240,1450,1660,1960],[(820,990)])
    label(data,720,12,14,4,"Unavailable")
    for t in (720,1240,1660):
        w = data["ram"][t]
        require(w[0x1fa4]==2 and w[0x6dc]==2,"Cursor after No or B")
    for t,slot in ((1000,2),(1450,2),(1960,3)):
        w = data["ram"][t]
        require(w[0x1fa4:0x1fa7]==bytes([3,1,slot-1]) and not w[0x1f93],
                "Held A or Back accepted a selection")
        label(data,t,21,22,3,f"Slot {slot}")
    print("PASS blank, recoverable and healthy rows, held A, party cancellation and reselection")


def abandon():
    # Confirm a save with distinctive gold and goods, back out of character
    # setup, then start the same protagonist normally in this very boot.
    seed = trapped(0)
    t,ordinary = route(7)
    delay = 1650-380  # Move the ordinary No press to the second question.
    keys = pp.pulse({**CARRY,1250:"b",1450:"b",1650:"a"})
    keys.update({f+delay:k for f,k in ordinary.items() if f>=300+PLAIN})
    end = t+delay
    data = play(end,keys,[1220,end],seed=seed)
    w = data["ram"][end]
    arrival(w,7)
    fresh = (TEST/"new7").read_bytes()
    require(data["ram"][1220][0x1f93]==1 and not w[0x1f93] and w[0x1f95]==255
            and data["save"]==seed and word(w,0xf31a)==100
            and w[0xf36a:0xf46a]==fresh[0xf36a:0xf46a],"Cancelled save affected opening")
    print("PASS cancelled inheritance, ordinary wallet and storage on arrival")


def watch():
    # Catch even a transient write or an accidental Continue before the
    # first in-game save. Register only after the disposable board is seeded.
    body = """
emu.addMemoryCallback(function(a) record("write",a) end,
    emu.callbackType.write,0,32767,emu.cpuType.snes,sram)
hook(0xc5eeb4,function() record("load") end)
"""
    # Slot 1 actually has two generations, so a regression that exposes
    # rollback could replace Julian with Katarina here.
    seed = replace(fixture(7),0,packet(page(fixture(0),0),g=1),1)
    seed = replace(seed,1,b"!"*4096)
    keys = {**CARRY,735:"y",960:"y",1250:"b",1450:"b",1650:"b",1880:"x",1970:"y"}
    rows,out = run("newGame",2100,pp.pulse(keys),body,(720,1000,1220,1830),
                   'record("end",b(0x1fa4),b(0x1f93))',seed,
                   observe='if n==1000 or n==1220 then record("step",b(0x1fa4),b(0x1f93)) end')
    require(rows==[["step","1000","3","0"],["step","1220","0","1"],
                   ["end","2100","0","0"]] and out==seed,
            f"Unexpected load, write or pending session {rows[:3]}")
    print("PASS no SRAM stores or Continue calls when selecting and backing out")


if __name__=="__main__":
    controls()
    choices()
    abandon()
    watch()
