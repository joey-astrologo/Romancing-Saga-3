"""Cold reloads and original roster commands on synthetic field fixtures."""
from tools import members
from .media import PLUS, TEST, cold, fixture, load_keys, only, page, play, pp, require, route
from .growth import donor, match, profile, template


def command(op,i,k=0):
    # Same queued commands as tests/mesen/recruit.lua. No edits to code, PC,
    # registers, results of the membership routines or cartridge memory.
    return [[0xd6bb,bytes([2,0,0x17,op,255,0]).hex()],[0xef00,bytes([i,k]).hex()]]


def active(w,slot):
    p = 0xf000+128*slot
    return w[p:p+128]


def roster(seed,slot=1):
    # Add a pending member, change a level during this run, dismiss,
    # increment rank, rejoin, then recruit a never-joined member and add
    # a different pending member by the separate set-at-slot command.
    keys = load_keys(slot)|pp.pulse({1570:"select",1700:"up",1750:"a",1910:"a",2030:"a"})
    data = play(2370,keys,[900,960,1080,1120,1280,1370,1490],seed=seed,edits={
        930:command(38,12),1000:[[0xf0a5,"2b"],[0xf098,"01"]],1100:command(39,12),
        1180:[[0xf532,"20"]],1240:command(38,12),1350:command(38,11),1440:command(35,10,3)})
    ram = data["ram"]
    require([w[0xf319] for w in ram.values()]==[1,2,2,1,2,3,4],"Roster changes")
    joined = active(ram[960],1)
    if slot:
        match(joined,profile(page(seed,0),12),"first recruit")
        match(active(ram[1490],3),profile(page(seed,0),10),"set at slot")
        require([i for i,on in enumerate(ram[1490][0x1fc0:0x1fe0]) if on]==[*range(8),10,11,12],
                "Consumption flags")
    else:
        require(joined[37:79]==members.initialize(bytes([255])*128,12,template(12),0)[37:79],
                "Ordinary recruit")
    packed = members.pack(active(ram[1080],1),bytes(48),0)
    require(ram[1120][0xf6b1:0xf6db]==packed[:42],"Dismissal did not rebase the timestamp")
    restored = members.restore(packed,template(12),32)
    after = active(ram[1280],1)
    require(after[20:30]==restored[20:30] and after[37:79]==restored[37:79] and after[37]>=43,
            "Rejoin overwrote new progress")
    virgin = bytearray(members.initialize(bytes([255])*128,11,template(11),32))
    if slot:
        first = members.initialize(bytes(128),11,template(11),48)
        later = members.initialize(bytes(128),11,template(11),80)
        virgin[26:30] = first[26:30]
        virgin[37:49] = later[37:49]
    require(active(ram[1370],2)[20:79]==virgin[20:79],"Outside growth")
    changed = only(seed,data["save"],slot,1)
    w = cold(data["save"],7,slot)
    require(w[0xf319]==4 and w[0x1fc0:0x1fe0]==ram[1490][0x1fc0:0x1fe0],"Lost roster")
    require(active(w,1)[37:49]==after[37:49] and profile(changed,12)[2]==after[37],"Round trip")
    print("PASS cold recruit / dismiss / rejoin",slot)


def limits():
    for i in (0,7):
        seed = donor(i,True)
        n = 6 if i==0 else 1
        w = cold(seed,i)
        require((w[0xf319],w[0xf560])==(n,27-n),"Reserve capacity")
        # The forest enemy can reach Julian just after frame 910. A
        # pending join then stays queued while combat rebuilds party stats.
        # Require the real field dispatch on both sides of the request.
        data = play(900,load_keys(0),[840,900],seed=seed,edits={855:command(38,29 if n==6 else 10)})
        a,b = data["ram"].values()
        require(all(m[0x1300:0x1303]==bytes.fromhex("b100ff") and m[0xd6bb:0xd6be]==bytes([0,0,255])
                    for m in (a,b)) and data["save"]==seed,"Recruitment command outside field")
        if n==6:
            require(a[0xf000:0xf300]==b[0xf000:0xf300] and b[0xf319]==6 and b[0xf560]==21,"Seventh member")
        else:
            require(b[0xf319]==2 and b[0xf560]==25 and b[0xf080]==10,"Full reserve restore")
    print("PASS 6 + 21 and 1 + 26")


def specialties():
    for source,dev in ((fixture(7),False),((TEST/"trained7").read_bytes(),True)):
        for pick in ("up","down"):
            keys = route(0,0,1)[1] | pp.pulse({PLUS+705:pick})
            w = play(PLUS+1140,keys,[PLUS+1090],seed=source)["ram"][PLUS+1090]
            require(w[0xf309]==(8 if pick=="up" else 1) and w[0x1fc0]==1,"Specialty choice")
            if dev:
                match(active(w,0),profile(page(source,0),0),"existing development")
            elif pick=="up":
                require(w[0xf02a:0xf030]==bytes([0,0,0,0,1,0]) and w[0xf01c:0xf01e]==bytes([5,5]),"Guardian start")
            else:
                require(w[0xf025]==3 and w[0xf01a]==6,"Specialty without WP recalculation")
    print("PASS weapon and no-weapon, normal and developed")


def main():
    specialties()
    roster((TEST/"trained-child").read_bytes())
    roster(fixture(7),0)
    limits()


if __name__=="__main__":
    main()
