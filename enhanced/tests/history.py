"""Herman conversion, template growth, repeated saves and full storage."""
from concurrent.futures import ThreadPoolExecutor
from tools import members
from .boards import save_keys
from .growth import match,profile,template
from .joins import active,command
from .media import TEST,cold,fixture,load_keys,play,pp,require,route,select,start
from .probe import image


def conversion():
    # Execute the actual suffix of 61E through the normal event interpreter,
    # starting after the party search and cutscene compute EF03. Black is
    # written *over* Herman in the same member slot. Change equipment and
    # one ability on either side, then use the ordinary Save controller.
    require(image()[0x3bad96:0x3bada7]==bytes.fromhex("40001a4f45000340009b4f55034f450003"),
            "61E moved")
    keys = load_keys(0)|pp.pulse({1570:"select",1700:"up",1750:"a",1910:"a",2030:"a"})
    edits = {930:command(38,22),
             980:[[0xf0a5,"27"],[0xf0c7,"42"],[0xef03,"80f0"],
                  [0x76,"010096adfba7ad"],[0xd51b,"1e06"]],
             1080:[[0xf0a5,"2f"],[0xf0c7,"11"]]}
    data = play(2370,keys,[960,1040,1340],seed=fixture(7),edits=edits)
    require([active(w,1)[0] for w in data["ram"].values()]==[22,26,26],"Herman transformation")
    seed = data["save"]
    p = select(seed)[0]
    require(profile(p,22)[1:3]==bytes([5,39]) and profile(p,26)[2]==47,"Changed form levels")
    again = play(1760,save_keys(0,0),seed=seed)["save"]
    q = select(again)[0]
    require(q!=p and profile(p,22)==profile(q,22) and profile(q,26)==profile(p,26),"History reload")
    w,out = start(7,again,0,0)
    for n,c in ((0x42,1),(0x11,1),(0x53,2)):
        require(w[0xf36a+n]==c,"Former and current gear")
    row = profile(select(out)[0],22)
    require(row[1]==3 and row[24]==0x30 and 0x43 not in row[24:],"Herman loadout reset")
    require(not any(profile(select(out)[0],26)[24:]),"Black has no reset loadout")
    d = play(1060,load_keys(0),[1000],seed=out,edits={930:command(38,22)})
    match(active(d["ram"][1000],1),row,"post-transformation Herman")
    print("PASS 61E, former and current equipment, reload, self restart and rejoin")


def full():
    # Fill every representable item count including the very last high
    # nibble. Inventory and storage are distinct, both are at capacity.
    t = route(7)[0]
    counts = bytes(99 if i<8 or i>=224 else 9 for i in range(255))+bytes(1)
    bag = bytes(v for i in range(32) for v in (i,99))
    _,seed = start(7,edits={t+310:[[0xf36a,counts.hex()],[0xf32a,bag.hex()]]})
    require(cold(seed,7)[0xf36a:0xf46a]==counts,"Full normal storage lost")
    w,out = start(7,seed,0,0)
    omitted = {19,22,27,37,44,52,65,72,76,79,87,102,113,148,178,183,191,199,
               215,216,223,239,240,238,*range(250,254)}
    expected = bytes(0 if i in omitted else 9 if 246<=i<=249 else n for i,n in enumerate(counts))
    for state in (w,cold(out,7)):
        require(state[0xf36a:0xf46a]==expected and state[0x1f93]==2,"Full transfer")
    require(w[0x1fa2]==227 and w[0x1fb0],"Transfer saturation")
    print("PASS all 256 counts, 32 full stacks, 23 exclusions, 227 carried IDs")


def growth():
    seed = (TEST/"trained7").read_bytes()
    source = profile(select(seed)[0],11)
    t = route(7,0,1)[0]
    _,one = start(7,seed,0,1,edits={t+310:[[0xf532,"20"]]})
    # A record with no former appearance accrues two increments at 32.
    # No further point recalculation or duplicate catch-up on Save.
    def expected(rank):
        return members.initialize(bytes(128),11,template(11),rank)[37:49]
    def check(data,steps):
        p = select(data)[1]
        row = profile(p,11)
        require(row[2:14]==expected(48+16*steps) and row[14:16]==source[14:16]
                and row[1]==4 and not p[0xf04+11] and not any(row[24:]),
                f"Pending rank {steps} {row.hex()}")
    check(one,2)
    two = play(1800,save_keys(1,1),seed=one)["save"]
    require(two!=one,"Missing consecutive save")
    check(two,2)
    three = play(1800,save_keys(1,1),seed=two,edits={860:[[0xf532,"30"]]})["save"]
    check(three,3)
    d = play(1060,load_keys(1),[1000],seed=three,edits={930:command(38,11)})
    match(active(d["ram"][1000],1),profile(select(three)[1],11),"delayed growth")
    _,four = start(7,three,1,1)
    check(four,3)
    print("PASS unjoined catch-up, repeated save, further rank, cold recruit, another restart")


def main():
    with ThreadPoolExecutor(3) as pool:
        for job in [pool.submit(f) for f in (conversion,full,growth)]:
            job.result()


if __name__=="__main__":
    main()
