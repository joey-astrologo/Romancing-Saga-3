"""Family exceptions, rejected gear, story isolation and three successive starts."""
from enhanced import rules
from . import journal
from tools import members
from .growth import match, profile, template, trained
from .joins import active, command
from .safety import bad_cases
from .media import TEST, cold, fixture, load_keys, page, play, require, route, start, word

DENY = bytes.fromhex("13 16 1b 25 2c 34 41 48 4c 4f 57 66 71 94 b2 b7 bf c7 d7 d8 df ef f0")
KEEP = bytes.fromhex("07 0d 28 4d f1 f2 f3 f4 f5")
CASH = (9876543210).to_bytes(6,"little")
COMBO = bytes.fromhex("8000000181")


def special(black=True):
    t = route(7)[0]
    # Test all 32 bag positions. Use actual save packing, including the
    # two full-byte count islands and the intervening equipment nibbles.
    bag = bytes(v for i in DENY+KEEP for v in (i,99))
    require(len(bag)==64 and not any(map(rules.cap,DENY)),"Item policy")
    edits = [[0xf32a,bag.hex()],[0xf36a+0xe3,"63"],[0xf31a,"1027"],[0xf31c,"5678"],
             [0xf047,"11344d0d6072bfff"],[0xf4ea,"ff"*32],[0xf4dc,"fa"*8],
             [0xf54e,"04"],[0xfa49,"af"*32],[0xfa8b,CASH.hex()],[0xfa97,"ff"*10],
             [0xf329,"13"],[0xfaea,"ff"*4],[0xf532,"10"],[0xf320,"ffff"],
             [0xf52a,COMBO.hex()+"ffffff"],[0xf4d7,"ba"],[0xfade,"ff"*12],
             [0xf36a+0xfe,"5e"],[0xf50a+27,"81"]]
    ids = [22,16,41,32,33,40]+([26] if black else [])
    for k,n in enumerate(ids):
        template_id = 16 if n==41 else n
        row = bytearray(trained(n%27,members.initialize(bytes(128),template_id,template(template_id),0)))
        row[0] = n
        row[37] = n+5
        row[71:79] = bytes.fromhex({
            22:"0affff2f91abc0ff",26:"422fff5391aac0ff",16:"21ffffffbfc0ffff",
            41:"0affff0590c0ffff",32:"19ffffff91aaffff",33:"23ffffff70ffffff",
            40:"0affffff70ffffff"}[n])
        raw = members.pack(row,bytes(48),16)
        edits.append([0xf561+48*(k+7),raw.hex()])
    edits.append([0xf560,bytes([7+len(ids)]).hex()])
    _,seed = start(7,edits={t+310:edits})
    pg = page(seed,0)
    require(profile(pg,22)[2]==27 and profile(pg,26)[1]==(3 if black else 4),"Herman selection")
    require(profile(pg,16)[2]==21 and profile(pg,18)[2]==38 and profile(pg,9)[2]==37,
            "Charl or alias identity")
    require(profile(pg,22)[24]==11 and profile(pg,26)[24]==(0x43 if black else 0) and profile(pg,16)[28]==0,
            "Locked or duplicated equipment")
    require(journal.select(seed)=={0:pg},"Host agreement")
    return seed


def check_field(w,i,loaded=False):
    stocks = {j:n for j,n in enumerate(w[0xf36a:0xf46a]) if n}
    require(all(stocks.get(k)==rules.cap(k) for k in KEEP) and all(k not in stocks for k in DENY)
            and stocks.get(0xfe)==94 and stocks.get(0xe3)==99 and
            all(0<q<=rules.cap(k) for k,q in stocks.items()),f"Goods {stocks}")
    control = cold(fixture(i),i) if loaded else (TEST/f"new{i}").read_bytes()
    for a,b in ((0xf31c,0xf320),(0xf322,0xf32a),(0xf46a,0xf4d7),(0xf4d8,0xf50a),
                (0xf532,0xf54e),(0xf055,0xf057),(0xfaec,0xfaf8),(0xf047,0xf04f)):
        require(w[a:b]==control[a:b],f"Leaked world or equipment at {a:04x}")
    require(w[0xf4d7]==0xb0 and w[0xf320:0xf322]==b"\xff\xe0" and
            w[0xf52a:0xf532]==COMBO[:4]+b"\xc1\0\0\0" and w[0xf525]&0x81==0x81,
            f"Formation and flag carry {w[0xf4d7]} {w[0xf320:0xf322].hex()} {w[0xf525:0xf532].hex()}")
    require(w[0xfade:0xfaec]==b"\xff"*6+bytes(6)+b"\xff"*2,"Known army orders")
    require(w[0xfa8b:0xfa91]==CASH and w[0xfa97:0xfaa0]==bytes(5)+bytes.fromhex("04 fffd03")
            and w[0xf54e]==1,f"Trade {w[0xfa8b:0xfaa0].hex()}")
    require(word(w,0xf31a)==10000,"Gold cap")


def charl_and_black(seed):
    # Distinct profiles for separate SFC records.
    d = play(1420,load_keys(1),[940,1040,1140,1240,1340],seed=seed,edits={
        900:command(38,16),1000:command(38,22),1100:command(35,26,2),
        1200:command(38,39),1300:command(38,32)})
    a,b,c,d,e = d["ram"].values()
    match(active(a,1),profile(page(seed,0),16),"Charl")
    require(0xbf not in active(a,1)[71:79],"Silver Glove")
    match(active(b,2),profile(page(seed,0),22),"Herman")
    require(active(c,2)[37]==31 and c[0x1fc0+22]==c[0x1fc0+26]==1,"Black path")
    match(active(d,3),profile(page(seed,0),18),"Tatyana")
    match(active(e,4),profile(page(seed,0),9),"Young Boy")
    print("PASS Charl, paired identities, locked and duplicate gear")


def reject():
    count = 0
    for label,seed in bad_cases():
        try:
            journal.select(seed)
        except ValueError:
            count += 1
        else:
            raise ValueError("Accepted "+label)
    for seed in (fixture()[:8192],fixture()[:16384],fixture()+b"0"):
        try:
            journal.select(seed)
        except ValueError:
            count += 1
        else:
            raise ValueError("Wrong size")
    print("PASS",count,"host refusals")


def main():
    reject()
    special(False)
    seed = special()
    w,one = start(2,seed,0,1)
    check_field(w,2)
    check_field(cold(one,2,1),2,True)
    (TEST/'carried').write_bytes(one)
    w,two = start(7,one,1,2)
    check_field(w,7)
    check_field(cold(two,7,2),7,True)
    w,three = start(7,two,2,0)
    check_field(w,7)
    check_field(cold(three,7,0),7,True)
    require(profile(journal.select(three)[0],22)[2:24]==profile(page(seed,0),22)[2:24],
            "Pending growth repeated or lost")
    print("PASS three cycles, one full board, no external copy")
    _,single = start(7,seed,0,1)
    charl_and_black(single)


if __name__=="__main__":
    main()
