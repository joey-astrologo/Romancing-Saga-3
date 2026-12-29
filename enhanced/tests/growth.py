"""Profile vs compact reference, all leaders, death, growth and first joins."""
from concurrent.futures import ThreadPoolExecutor
from functools import lru_cache
from tools import members
from tools.cartridge import sha
from .media import ACTORS, TEST, cold, page, require, route, start, word
from .probe import image


@lru_cache(None)
def template(i):
    return members.template(image(),i)


def profile(pg,i):
    p = 0xae4+32*i
    return pg[p:p+32]


def trained(i,member):
    """Depleted points, dead members, four separate elemental exclusions."""
    row = bytearray(member)
    row[20:25] = bytes.fromhex("0000e70300")
    row[26:30] = bytes([0,156+i,1,106+i])
    row[37:49] = bytes([20+i,25,38,40,36,0,0,0,0,0,0,18])
    elem = i%4
    row[42+elem] = 21
    row[46+i%2] = 19
    first = 170+7*elem
    second = 198+7*(i%2)
    row[63:71] = bytes([first,first+1,first+6,second,second+2,second+6,255,255])
    row[55:63] = bytes([100,101])+bytes([255])*6
    return bytes(row)


def eligible(row):
    return bytes(v for v in row[63:71] if v!=255 and v not in (176,183,190,197)).ljust(8,b"\xff")


def donor(i,full=False):
    # Modify generated WRAM only, after entering the save screen, then let
    # the unmodified game writer produce its own compact data and profiles.
    w = (TEST/f"new{i}").read_bytes()
    size = w[0xf319]
    ids = list(w[0xf000:0xf000+size*128:128])
    edits = [[0xf532,"30"]]
    expected = {}
    for k,n in enumerate(ids):
        p = 0xf000+k*128
        rec = trained(n,w[p:p+128])
        edits.append([p,rec.hex()])
        expected[n] = rec,1
    total = 27 if full else 10
    numbers = [n for n in [*range(8),10,12,8,9,11,*range(13,26),28] if n not in ids][:total-size]
    for k,n in enumerate(numbers):
        initial = members.initialize(bytes(128),n,template(n),0)
        rec = trained(n,initial)
        when = (0,16,32,48,255)[k%5]
        item = members.pack(rec,bytes(48),when)
        edits.append([0xf561+48*k,item.hex()])
        old = bytearray(members.restore(item,template(n),max(48,when)))
        # Keep only growth within a learned school. Ordinary reserve growth
        # can award a conflicting template school that packing would lose.
        for j in range(42,48):
            if not rec[j]:
                old[j] = 0
        expected[n] = old,3
    edits.append([0xf560,bytes([len(numbers)]).hex()])
    t = route(i)[0]
    _,seed = start(i,edits={t+310:edits})
    raw = page(seed,0)
    for n,(r,kind) in expected.items():
        p = profile(raw,n)
        lv = bytes(min(v,50) for v in r[37:49])
        require(p[:2]==bytes([n,kind]) and p[2:14]==lv and p[14:16]==r[27:30:2]
                and p[16:24]==eligible(r),f"Projection {i} {n} {p.hex()} vs {lv.hex()} {eligible(r).hex()}")
    for n in set(range(32))-expected.keys():
        p = profile(raw,n)
        if n==27:
            require(p[1:]==bytes(31),"Unsupported template")
            continue
        r = members.initialize(bytes(128),n,template(n),48)
        require(p[1]==4 and p[2:14]==r[37:49] and p[14:16]==r[27:30:2] and
                not any(p[24:]),f"Dormant development {n} {p.hex()} {r[37:49].hex()}")
    print("trained",i,len(expected),sha(seed)[:16])
    return seed


def match(live,p,tag):
    require(live[37:49]==p[2:14] and live[26:30]==p[14:15]*2+p[15:16]*2 and live[63:71]==p[16:24],
            f"Profile {tag} {live[26:30].hex()} {live[37:49].hex()} {live[63:71].hex()} {p.hex()}")
    require(live[24]==live[25]>0 and word(live,20)==word(live,22)<999,"HP/LP")


def pair(job):
    old,i,seed = job
    n = ACTORS[i]
    w,out = start(i,seed,0,1)
    pg = page(seed,0)
    child = page(out,1)
    fresh = (TEST/f"new{i}").read_bytes()
    again = cold(out,i,1)
    for state in (w,again):
        require(state[0x1fc0:0x1fc8]==bytes([1])*8 and not any(state[0x1fc8:0x1fe0]),"Join history")
        require(state[0xf308:0xf30a]==fresh[0xf308:0xf30a] and state[0xf014:0xf01a]==fresh[0xf014:0xf01a]
                and state[0xf050:0xf057]==fresh[0xf050:0xf057],"Fresh leader")
        for k in range(state[0xf319]):
            a = 0xf000+k*128
            p = profile(pg,state[a])
            match(state[a:a+128],p,(old,i,k))
            require(state[a+55:a+63]==fresh[a+55:a+63],"Equipped tech leaked")
    for j in (*range(8),10,12):
        require(profile(pg,j)[2:24]==profile(child,j)[2:24],f"Pending or bench drift {old} {i} {j}")
    require(child[0xf04:0xf24]==w[0x1fc0:0x1fe0],"First join persistence")
    print("pair",old,i,n,sha(child)[:16])
    return out


def main():
    with ThreadPoolExecutor(5) as pool:
        donors = list(pool.map(donor,range(8)))
        for i,s in enumerate(donors):
            (TEST/f"trained{i}").write_bytes(s)
        jobs = [(j,i,s) for j,s in enumerate(donors) for i in range(8)]
        results = list(pool.map(pair,jobs))
    (TEST/"trained-child").write_bytes(results[-1])
    print("PASS 64 leader pairs")


if __name__=="__main__":
    main()
