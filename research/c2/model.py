"""Executable contract for disposable media. All input/output is in memory."""
from dataclasses import dataclass
from functools import lru_cache
from struct import pack, unpack_from
from zlib import crc32

from tools import persistence
from tools.cartridge import require

MEDIA, BANK, PAGE = 32768, 8192, 4096
HEADER, BASE, PROFILES, EXTRA = 58, 2730, 33*32, 246
BODY = BASE + PROFILES + EXTRA
CHECK = HEADER + BODY
TAG = b"\x5a\xa5"
BLANK = bytes([255])*PAGE
SLOTS = range(3)
NONE = 255
READ, FORK, SAVE, CREATE, ROLLBACK, IMPORT = range(6)
EMPTY, GOOD, DEGRADED, LOST, UNSUPPORTED, CONFLICT = range(6)
OK, REFUSED, VERIFY_ERROR = 0, 1, 2
# Number of physical byte writes completed when the checkpoint fires.
STAGES = dict(preflight=0, invalidated=1, header=1+HEADER, base=1+HEADER+BASE,
              profiles=1+HEADER+BASE+PROFILES, extension=1+CHECK, crc=PAGE-1,
              inverse=PAGE, verified=PAGE, committed=PAGE+1, confirmed=PAGE+1)


def offset(index,side):
    require(type(index) is int and index in SLOTS and type(side) is int and side in (0,1),
            "Invalid page address")
    return BANK*(index+1)+PAGE*side


def word(blob,p):
    return unpack_from("<H",blob,p)[0]


def stock_ok(raw,index):
    """Conservative test envelope, not a whitelist of importable real saves."""
    if len(raw)!=BASE or not persistence.valid(raw,index):
        return False
    size = raw[0x110]
    if not (1<=size<=6 and raw[2]<8 and word(raw,0x111)<=10000):
        return False
    roster = [raw[p] for p in range(2,248,41)]+[raw[p] for p in range(0x2e3,0x6d3,48)]
    present = [k for k in roster if k!=NONE]
    if NONE in roster[:size] or len(set(present))!=len(present) or max(present)>=33:
        return False
    for p in range(0x121,0x161,2):
        item,count = raw[p:p+2]
        if (count!=0 if item==NONE else not 1<=count<=99):
            return False
    return max(raw[0x161:0x169]+raw[0x1d5:0x1e5])<=99


def valid_body(body,index):
    if len(body)!=BODY or not stock_ok(body[:BASE],index):
        return False
    for i in range(33):
        p = BASE+32*i
        ident,flags = body[p:p+2]
        if ident!=i or flags not in (0,1,3) or max(body[p+2:p+14])>63:
            return False
        if flags==0 and any(body[p+2:p+32]):
            return False
    return True


@dataclass(frozen=True)
class Link:
    slot: int
    generation: int
    crc: int


ROOT_LINK = Link(NONE,0,0)


def header(index,generation,link):
    require(type(index) is int and index in SLOTS and type(generation) is int and 0<=generation<65536,
            "Bad identity")
    require(link==ROOT_LINK or (link.slot in SLOTS and link.slot!=index and
            0<=link.generation<=65535 and 0<=link.crc<=0xffffffff),"Bad donor")
    return pack("<4s4B6H2BHI30x",b"RSX2",1,1,index,int(link!=ROOT_LINK),
                generation,generation^65535,HEADER,BASE,PROFILES,EXTRA,
                link.slot,33,link.generation,link.crc)


def encode(index,generation,body,link=ROOT_LINK):
    front = header(index,generation,link)
    require(valid_body(body,index),"Invalid staged data")
    data = front+body
    require(len(data)==PAGE-6,"Page overflow")
    return data+pack("<I",crc32(data))+TAG


@dataclass(frozen=True)
class Page:
    key: Link
    link: Link
    body: bytes


@lru_cache(maxsize=96)
def parse(index,raw):
    """No trusted variable offsets. Unknown committed schemas block downgrade."""
    require(len(raw)==PAGE and index in SLOTS,"Truncated page")
    if raw==BLANK:
        return EMPTY,None
    if raw[-2:]!=TAG:
        return LOST,None
    if raw[:6]!=b"RSX2\x01\x01":
        return UNSUPPORTED,None
    check = unpack_from("<I",raw,CHECK)[0]
    if crc32(raw[:CHECK])!=check:
        return LOST,None
    generation = word(raw,8)
    link = Link(raw[20],*unpack_from("<HI",raw,22))
    if link!=ROOT_LINK and (link.slot not in SLOTS or link.slot==index):
        return UNSUPPORTED,None
    body = raw[HEADER:CHECK]
    if header(index,generation,link)!=raw[:HEADER] or not valid_body(body,index):
        return UNSUPPORTED,None
    return GOOD,Page(Link(index,generation,check),link,body)


@dataclass(frozen=True)
class Slot:
    state: int
    side: int = NONE
    page: Page = None
    prior: Page = None


def choose(first,second):
    states = first[0],second[0]
    if UNSUPPORTED in states:
        return Slot(UNSUPPORTED)
    if GOOD not in states:
        return Slot(EMPTY if states==(EMPTY,EMPTY) else LOST)
    if states!=(GOOD,GOOD):
        side = states.index(GOOD)
        return Slot(DEGRADED if LOST in states else GOOD,side,(first,second)[side][1])
    a,b = first[1],second[1]
    gap = (b.key.generation-a.key.generation)&65535
    # The only writer alternates pages and increments once. No other gap is legal.
    if a.link!=b.link or gap not in (1,65535):
        return Slot(CONFLICT)
    return Slot(GOOD,1,b,a) if gap==1 else Slot(GOOD,0,a,b)


def scan(media):
    require(len(media)==MEDIA,"Wrong media size")
    def copy(i,j):
        start = offset(i,j)
        return parse(i,bytes(media[start:start+PAGE]))
    return tuple(choose(copy(i,0),copy(i,1)) for i in SLOTS)


def locks(slots):
    """No writes if any slot is ambiguous, damaged or has a broken dependency."""
    require(all(s.state in (EMPTY,GOOD) for s in slots),"Read-only recovery")
    locked = set()
    for i,s in enumerate(slots):
        visited = {i}
        while s.page and s.page.link!=ROOT_LINK:
            link = s.page.link
            require(link.slot not in visited,"Cyclic donor")
            locked.add(link.slot)
            visited.add(link.slot)
            s = slots[link.slot]
            require(s.page and s.page.key==link,"Stale donor")
    return locked


@dataclass(frozen=True)
class Request:
    op: int
    dest: int
    donor: int = NONE
    expected: Link = ROOT_LINK
    body: bytes = b""
    confirmed: bool = True


@dataclass(frozen=True)
class Transaction:
    start: int
    page: bytes

    def writes(self):
        # Invalidate and verify before overwriting any committed byte.
        yield self.start+PAGE-1,0
        for i,b in enumerate(self.page[:-1]):
            yield self.start+i,b
        yield self.start+PAGE-1,self.page[-1]

    def apply(self,media,cut=PAGE+1):
        require(len(media)==MEDIA and 0<=cut<=PAGE+1,"Bad write extent")
        out = bytearray(media)
        if cut:
            out[self.start+PAGE-1] = 0
            n = min(cut-1,PAGE-1)
            out[self.start:self.start+n] = self.page[:n]
            if cut==PAGE+1:
                out[self.start+PAGE-1] = TAG[-1]
        return bytes(out)


def prepare(media,request):
    """Plan from the currently selected generations, before issuing any writes."""
    i,j,op = request.dest,request.donor,request.op
    require(type(i) is int and i in SLOTS and request.confirmed is True and
            type(op) is int and op in (FORK,SAVE,CREATE,ROLLBACK),"Rejected command")
    slots = scan(media)
    require(i not in locks(slots),"Protected donor")
    current = slots[i]
    if op==FORK:
        require(type(j) is int and j in SLOTS and i!=j and slots[j].state==GOOD and
                slots[j].page.key==request.expected,"Wrong donor")
    else:
        require(j==NONE,"Unexpected donor")
    body = request.body
    if op in (FORK,CREATE):
        require(current.state==EMPTY and (op==FORK or request.expected==ROOT_LINK),
                "Need a distinct empty slot")
        side,generation,link = 0,0,request.expected
    else:
        require(current.state==GOOD and current.page.key==request.expected,"Stale request")
        side = current.side^1
        generation = (current.page.key.generation+1)&65535
        link = current.page.link
        if op==ROLLBACK:
            require(current.prior and not body,"Missing rollback source")
            body = current.prior.body
    return Transaction(offset(i,side),encode(i,generation,body,link))


def inspect_import(data,index,declared):
    """Read-only compatibility check. No path, media write or conversion exists."""
    require(declared in ("jp11","english") and type(index) is int and index in SLOTS and
            len(data)==BANK and data[1] in SLOTS,"Unsupported stock input")
    slot = persistence.get_slot(data,index)
    require(stock_ok(slot,index),"Refused stock record")
    return slot
