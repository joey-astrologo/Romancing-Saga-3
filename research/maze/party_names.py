"""One bounded English name correction for the base, Enhanced and quest builds."""
from functools import lru_cache
from pathlib import Path
import re
from struct import unpack_from

from english.assembler import assemble
from english.lettering import paint
from english.resources import changes, sources
from research import require
from . import dialogue

PUB_MEMBER = 0x691059
RESERVE = 0x541000
LIMIT = 0x541a00
LABEL = "English party names"
HOOKS = (
    (0x237a5,"2200f8ff","Measure","entries_c2_0237A5"),
    (0x237cb,"22c090d8","Draw","entries_c2_0237CB"),
    (0x691018,"5cb11169","DreamRoster","inline_69_691018"),
)


def roster_reader(stock):
    # B2E skips the leader. B2F includes slot zero. Each row returns
    # immediately after 39 nn, which supplies the live slot to DreamRoster.
    for first,slots in ((0x3cc63f,range(1,6)),(0x3cc66f,range(6))):
        for i,slot in enumerate(slots):
            p = first+9*i
            require(stock[p:p+2]==bytes((0x39,slot)),"Dream party row changed")
    entry = bytes.fromhex("bd00f029ff00c92a00b0ea0a0a0a0aaaa57bdf0a1269")
    require(stock[PUB_MEMBER:PUB_MEMBER+len(entry)]==entry,"English member reader changed")
    return PUB_MEMBER


@lru_cache(None)
def program():
    data,_,symbols = assemble(Path(__file__).with_suffix(".asm"),["-D",f"PubMember={PUB_MEMBER}"])
    entries = {name:0x540000+int(pc,16) for pc,name in re.findall(r"^00:([0-9a-fA-F]+) (\w+)",symbols,re.M)}
    require(entries["Measure"]==RESERVE and RESERVE+len(data)<=LIMIT and
            all(RESERVE<=entries[name]<RESERVE+len(data) for _,_,name,_ in HOOKS),"Name code extent")
    return data,entries


def names(stock):
    # Use the SFC name range, excluding the unrelated record at index 41.
    # Compare the actual pub masks with the English menu labels.
    s = sources(changes())["labels"]["menu"]
    cast = dict(s["cast"])
    require(sorted(cast)==list(range(8,33)) and len(s["aliases"])==8,"Roster extent")
    labels = ["Julian","Ellen","Sarah","Thomas","Khalid","Mikhail","Monika","Katarina"]
    labels += [cast[i] for i in range(8,33)]+s["aliases"]
    for i,label in enumerate(labels):
        at = 0x691200+i*16
        key,p,end,n,pad = unpack_from("<8s4H",stock,at)
        p += 0x690000
        require(key==stock[0x3d1480+i*8:0x3d1488+i*8] and end==0xd56d+len(key.rstrip(b"P"))
                and not pad and 1<=n<=5 and p+64*n<=0x6a0000 and
                stock[p:p+64*n]==paint(dialogue.font(),"name",16*n,0,label),f"Name art {i} {label}")
    return labels


def edits(stock,ledger):
    roster_reader(stock)
    names(stock)
    owners = {(a,b,name,kind) for a,b,name,kind,*_ in ledger}
    data,entries = program()
    require((RESERVE,LIMIT,"Reserve_tavern_84c_541000","padding") in owners and
            stock[RESERVE:LIMIT]==bytes(LIMIT-RESERVE),"Name code reserve changed")
    result = {RESERVE:data}
    for p,original,name,owner in HOOKS:
        old = bytes.fromhex(original)
        require((p,p+4,owner,"assembly") in owners and stock[p:p+4]==old,f"Changed name hook {name}")
        result[p] = old[:1]+entries[name].to_bytes(3,"little")
    return result


def install(cart,ledger):
    plan = edits(cart.stock,ledger)
    for p,data in plan.items():
        q = p+len(data)
        require(cart.image[p:q]==cart.stock[p:q] and all(q+2<=a or p>=b+2 for a,b,_ in cart.writes),
                "Name patch overlap")
    for p,data in plan.items():
        q = p+len(data)
        cart.image[p:q] = data
        cart.writes.append((p,q,LABEL))


def audit(stock,raw,writes,ledger):
    plan = edits(stock,ledger)
    require([(a,b) for a,b,k in writes if k==LABEL]==[(a,a+len(d)) for a,d in plan.items()]
            and all(raw[a:a+len(d)]==d for a,d in plan.items()),"Name code changed")
    return {f"{a:06X}":len(d) for a,d in plan.items()}
