"""Independent 32 KiB save assertions. Fixtures derived from disposable runs."""
from struct import pack
from zlib import crc32

from research.c2.model import offset, word, PAGE, HEADER, CHECK, BASE, TAG
from tools import persistence
from tools.cartridge import require
from tools.review import platforms as pp, exchange as ex
from english.exchange import ACTORS, WHEN, ALT
from enhanced.assembly import SCHEMA
from .probe import TEST, ERASED
from .retro import play
from .journal import select


def page(seed,i,side=0):
    p = offset(i,side)
    return seed[p:p+PAGE]


def replace(seed,i,raw,side=0):
    p = offset(i,side)
    require(len(raw)==PAGE and len(seed)==32768,"Wrong extent")
    return seed[:p]+bytes(raw)+seed[p+PAGE:]


def packet(raw,i=0,g=0,plus=False,body=None):
    out = bytearray(raw)
    out[:28] = pack("<4s4B6H2BHI",b"RS3N",SCHEMA,1,i,int(plus),
                    g,g^65535,HEADER,BASE,1056,246,255,33,0,0)
    if body is not None:
        out[HEADER:HEADER+BASE] = body
    out[HEADER:HEADER+2] = pack("<H",persistence.checksum(out[HEADER:HEADER+BASE],i))
    return seal(out)


def seal(out):
    require(len(out)==PAGE,"Bad extent")
    return bytes(out[:CHECK])+pack("<I",crc32(out[:CHECK]))+TAG


def inspect(raw,i,g=0,plus=False):
    require(raw==packet(raw,i,g,plus) and raw[:4]==b"RS3N" and not any(raw[28:58]),
            f"Journal {i} {g} {plus} {raw[:30].hex()}")
    return raw[HEADER:HEADER+BASE]


def only(seed,updated,i,side=0):
    new = page(updated,i,side)
    require(new!=page(seed,i,side) and replace(seed,i,new,side)==updated,"Write escaped target")
    return new


# Stock tapes start the character screen at frame 300. Leave time for
# validation of all six pages and the longest party preview on each core.
PLAIN, PLUS = 180, 960
PREVIEW = 1000
NEW = {120:"start",305:"up",340:"a"}
PICKER = {**NEW,520:"up",560:"a"}
CARRY = {**PICKER,820:"a",1030:"up",1070:"a"}


def ordinary_keys(keys):
    return pp.pulse({120:"start",260:"a",380:"a"}) | {
        f+PLAIN:k for f,k in keys.items() if f>=300}


def ordinary_play(end,buttons,marks=(),**kwargs):
    """Run a shared English control after the extra question."""
    if "edits" in kwargs:
        kwargs["edits"] = {t+PLAIN:v for t,v in kwargs["edits"].items()}
    data = play(end+PLAIN,ordinary_keys(buttons),[t+PLAIN for t in marks],**kwargs)
    for key in ("ram","media","vram"):
        if key in data:
            data[key] = {t-PLAIN:v for t,v in data[key].items()}
    return data


def route(i,src=None,dst=None,occupied=None):
    t = ALT.get(i,WHEN[i])
    if src is None:
        return t+PLAIN,ordinary_keys(pp.buttons(i,t,t+580))
    keys = dict(CARRY)
    occupied = {src} if occupied is None else occupied
    if src!=min(occupied):
        keys[750] = "down" if (src-min(occupied))%3==1 else "up"
    first = min(set(range(3))-occupied,default=src)
    if dst!=first:
        keys[t+PLUS+317] = "down" if (dst-first)%3==1 else "up"
    if dst in occupied:
        keys[t+PLUS+465] = "a"   # explicit overwrite
    return t+PLUS,pp.pulse(keys) | {
        f+PLUS:k for f,k in pp.buttons(i,t,t+580).items() if f>=300}


def arrival(w,i):
    area,x,y,*_ = ex.PLACES[{2:"court",7:"room"}.get(i,"forest")]
    actual = (w[0xf000],word(w,0xd0a7),word(w,0xd9aa),word(w,0xd9ac),w[0x76])
    require(actual==(ACTORS[i],area,x,y,0),f"Arrival {i}: {actual} {w[0x1f80:0x1fac].hex()}")


def load_keys(slot):
    return pp.pulse({**pp.START,**({390:"down" if slot==1 else "up"} if slot else {}),470:"a"})


def cold(seed,i,slot=0,**kwargs):
    data = play(900,load_keys(slot),[900],seed=seed,**kwargs)
    w = data["ram"][900]
    require(data["save"]==seed and w[0x1f80]==slot,"Cold identity")
    arrival(w,i)
    return w


def start(i,seed=ERASED,src=None,dst=0,**kwargs):
    rows = select(seed)
    occupied = set(rows)
    t,keys = route(i,src,dst,occupied)
    field = None if i in (2,7) else (t,ACTORS[i],*ex.PLACES["forest"][:3])
    marks = [t] if src is None else [PREVIEW,t]
    data = play(t+600,keys,marks,seed=seed,field=field,**kwargs)
    w = data["ram"][t]
    arrival(w,i)
    require(all(s==seed for s in data["media"].values()),"Write before the first save")
    if src is not None:
        preview = data["ram"][PREVIEW]
        require(preview[0x1fa4:0x1fa7]==bytes([3,1,src]) and not preview[0x1f93] and
                preview[0x43de:0x44f0]==rows[src][HEADER:HEADER+0x112],
                "Party preview, default No or pending source")
    require(w[0x1f93]==(0 if src is None else 2),f"Wrong session {i}")
    require(data["save"]!=seed,f"No commit for hero {i}, field at {data['arrived']}")
    side = int(dst in rows and rows[dst]==page(seed,dst))
    gen = ((word(rows[dst],8)+1)&65535) if dst in rows else 0
    new = only(seed,data["save"],dst,side)
    record = inspect(new,dst,gen,src is not None)
    require(select(data["save"])[dst]==new,"New save was not selected")
    require(record[2]==ACTORS[i] and record[248:256]==w[0xf300:0xf308],"Wrong hero")
    return w,data["save"]


def ordinary(i):
    w,seed = start(i)
    cold(seed,i)
    TEST.mkdir(parents=True,exist_ok=True)
    (TEST/f"hero{i}").write_bytes(seed)
    (TEST/f"new{i}").write_bytes(w)
    print("new",i,word(w,0xf31a),w[0xf300:0xf308].hex())
    return w,seed


def fixture(i=7):
    return (TEST/f"hero{i}").read_bytes()


if __name__=="__main__":
    from concurrent.futures import ThreadPoolExecutor
    with ThreadPoolExecutor(4) as pool:
        list(pool.map(ordinary,range(8)))
