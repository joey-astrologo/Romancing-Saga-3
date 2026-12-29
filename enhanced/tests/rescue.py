"""Controller-driven rescue, party selection and old/new field comparison."""
from concurrent.futures import ThreadPoolExecutor
from itertools import permutations
from enhanced import rules
from .media import (ERASED, TEST, cold, fixture, inspect, ordinary,
                    packet, page, replace, require, start, word)

PAIRS = list(permutations(range(3),2))


def trapped(src,gold=9876):
    base = page(fixture(),0)
    b = bytearray(inspect(base,0))
    b[0x111:0x113] = gold.to_bytes(2,"little")
    b[0x121:0x12f] = bytes([0,60,8,4,9,9,0xef,3,0xe2,15,0x34,1,0xd8,1])
    b[0x12f:0x161] = b"\xff\0"*25
    b[0x161:0x1ed] = bytes(140)
    b[0x161] = 85
    b[0x168] = 1
    b[0x169] = 0x18
    b[0x1d7] = 74
    b[0x1e5] = 1
    b[0x28d:0x2ad] = bytes([255])*32
    b[0x2b5] = 191
    return replace(ERASED,src,packet(base,src,body=b))


def run(i):
    src,dst = PAIRS[i%6]
    # SFC event 800 preinitializes the other seven heroes. Only the real
    # opening and subsequent appearances qualify for equipment.
    ordinary_page = page(fixture(i),0)
    joined = {2:0x30,7:0x80}.get(i,0x5f)
    require(ordinary_page[0xf73]==joined,"Opening history")
    for n in range(8):
        p = 0xae4+n*32
        require(any(ordinary_page[p+24:p+32])==bool(joined&(1<<n)),"False starter gear")
    seed = trapped(src,20 if not i else 9876)
    w,result = start(i,seed,src,dst)
    child = cold(result,i,dst)
    for memory,compare in ((w,(TEST/f"new{i}").read_bytes()),(child,cold(fixture(i),i))):
        require(memory[0x1fb4]==joined|0x80,"Lost real appearances")
        require(memory[0x1f93]==2 and memory[0x1f95]==(src if memory is w else dst),"Wrong profile page")
        require(word(memory,0xf31a)==(9876 if i else 100),"Wallet")
        stacks = {n:c for n,c in enumerate(memory[0xf36a:0xf46a]) if c}
        require(stacks=={0:99,5:1,7:1,8:9,9:9,20:1,169:1,226:89},f"Goods {i} {stacks}")
        require(memory[0xf50a:0xf52a]==bytes(a|b for a,b in zip(rules.mastery(),compare[0xf50a:0xf52a])),
                "Mastery")
        require(memory[0xf46a:0xf50a]==compare[0xf46a:0xf50a] and memory[0xf532]==compare[0xf532],
                "World flags")
        require(memory[0xf000:0xf300:128]==compare[0xf000:0xf300:128],"Formation")
    require(w[0x1fb0]==1 and w[0x1fb2]==1 and (word(w,0x1fa0),w[0x1fa2],w[0x1fa3])==
            (word(w,0xf31a),len(stacks),sum(bin(v).count("1") for v in rules.mastery())),"Transfer counters")
    (TEST/f"fork{i}").write_bytes(result)
    print("restart",i,src,dst,word(w,0xf31a))


def main():
    with ThreadPoolExecutor(4) as pool:
        list(pool.map(ordinary,range(8)))
        list(pool.map(run,range(8)))


if __name__=="__main__":
    main()
