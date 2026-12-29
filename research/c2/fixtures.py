"""Artificial records with deterministic contents. These do not encode carry rules."""
from dataclasses import dataclass, replace
from hashlib import shake_256
from struct import pack, pack_into
from zlib import crc32

from tools import persistence
from tools.cartridge import require
from tools.review.exchange import independent
from . import model as m


def blob(label,n):
    return shake_256(label.encode()).digest(n)


def storage(work,item,value):
    require(0<=item<=255 and 0<=value<=(99 if item<8 or 224<=item<=239 else 15),
            "Count cannot survive stock packing")
    work[0x36a+item] = value


def reseed(base,i):
    raw = bytes(base)
    return pack("<H",independent(raw,i))+raw[2:]


def body(i,serial=1,leader=0,count=6,roster=27,stacks=32):
    """Round-trip through the existing stock compressor and independent sum."""
    require(0<=leader<8 and 1<=count<=6 and count<=roster<=27 and 0<=stacks<=32,"Capacity")
    work = bytearray(3584)
    ids = [leader]+[k for k in range(33) if k!=leader][:roster-1]
    work[0x319] = count
    work[0x561:0xa41] = b"\xff"*0x4e0
    for n,k in enumerate(ids):
        if n<count:
            p = 128*n
            work[p] = k
            work[p+22:p+25] = bytes((120,0,8))
        else:
            work[0x561+48*(n-count)] = k
    pack_into("<H",work,0x31a,10000)
    work[0x300:0x308] = blob(f"name-{serial}",8)
    for k in range(32):
        p = 0x32a+k*2
        work[p:p+2] = bytes((k,99) if k<stacks else (255,0))
    for k in range(256):
        storage(work,k,99 if k<8 or 224<=k<=239 else 15)
    base = reseed(bytes(2)+persistence.packed(work,blob(str(serial),5)),i)
    require(len(base)==m.BASE,"Bad base")
    profiles = bytearray(m.PROFILES)
    for k in range(33):
        p = 32*k
        profiles[p:p+2] = bytes((k,0 if k==31 else 3 if k==32 else 1))
        if k!=31:
            profiles[p+2:p+14] = bytes((k+serial+n)%64 for n in range(12))
            profiles[p+14:p+32] = blob(f"stats-{k}-{serial}",18)
    return base+bytes(profiles)+blob(f"extension-{serial}",m.EXTRA)


def page(i,g=0,serial=1,link=m.ROOT_LINK,**kw):
    return m.encode(i,g,body(i,serial,**kw),link)


def saturated(i):
    base = bytearray(body(i,leader=7)[:m.BASE])
    base[0x2e3+20*48] = 32
    profiles = b"".join(bytes([k,3]+[63]*12+[255]*18) for k in range(33))
    return reseed(base,i)+profiles+bytes([255])*m.EXTRA


def install(data,i,side,page_bytes):
    require(len(page_bytes)==m.PAGE,"Fixture extent")
    pos = m.offset(i,side)
    return data[:pos]+page_bytes+data[pos+m.PAGE:]


def medium(*rows):
    data = blob("protected",m.BANK)+m.BLANK*6
    for i,side,raw in rows:
        data = install(data,i,side,raw)
    return data


def fork(media,donor,dest,**kw):
    return m.Request(m.FORK,dest,donor,m.scan(media)[donor].page.key,body(dest,**kw))


def update(media,dest,serial=4,rollback=False):
    return m.Request(m.ROLLBACK if rollback else m.SAVE,dest,
                     expected=m.scan(media)[dest].page.key,
                     body=b"" if rollback else body(dest,serial))


def edit(raw,pos,value,fix=True):
    result = bytearray(raw)
    result[pos:pos+len(value)] = value
    if fix:
        pack_into("<I",result,m.CHECK,crc32(result[:m.CHECK]))
    return bytes(result)


def malformed(i):
    raw = page(i)
    for label,p,value in (("magic",0,b"X"),("version",4,b"\x02"),("flags",5,b"\x02"),
                          ("identity",6,bytes([(i+1)%3])),("kind",7,b"\x01"),
                          ("inverse",10,b"\x00"),("header",12,b"\xff\xff"),
                          ("base-length",14,b"\x01"),("profiles-length",16,b"\x01"),
                          ("extra-length",18,b"\x00"),("donor-index",20,b"\x04"),
                          ("profile-count",21,b"\x22"),("reserved",57,b"\x01"),
                          ("stock-sum",m.HEADER,bytes([raw[m.HEADER]^1])),
                          ("profile-id",m.HEADER+m.BASE+1024,b"\x00"),
                          ("profile-flags",m.HEADER+m.BASE+1,b"\x02"),
                          ("level",m.HEADER+m.BASE+13,b"\x40"),
                          ("absent",m.HEADER+m.BASE+31*32+21,b"\x01")):
        yield label,edit(raw,p,value)
    # Valid inner and outer checksums must not hide invalid data.
    for label,p,value in (("hero",2,8),("active",43,47),("missing",43,255),("duplicate",43,0),
                          ("reserve",0x2e3,33),("duplicate-reserve",0x2e3+48*20,0),
                          ("party-zero",0x110,0),("party-seven",0x110,7),("wallet",0x111,17),
                          ("bag-zero",0x122,0),("bag-100",0x160,100),("empty-stack",0x121,255),
                          ("counter",0x161,100),("counter-last",0x1e4,100)):
        base = bytearray(raw[m.HEADER:m.HEADER+m.BASE])
        base[p] = value
        yield label,edit(raw,m.HEADER,reseed(base,i))
    for label,p in (("crc",m.CHECK+2),("tag",4095),("inverse-tag",4094),("payload",m.CHECK-1)):
        yield label,edit(raw,p,bytes([raw[p]^1]),False)


@dataclass(frozen=True)
class Case:
    name: str
    media: bytes
    request: m.Request
    accept: bool


def cases():
    empty = medium()
    for i in m.SLOTS:
        create = m.Request(m.CREATE,i,body=body(i,count=i+1,roster=i+1,stacks=i))
        yield Case(f"create{i}",empty,create,True)
        initial = medium((i,0,page(i)))
        yield Case(f"second{i}",initial,update(initial,i),True)
        for j in m.SLOTS:
            request = fork(initial,i,j,leader=(i+j)%8)
            yield Case(f"fork{i}{j}",initial,request,i!=j)
            if i==j:
                continue
            linked = m.prepare(initial,request).apply(initial)
            yield Case(f"protected{i}{j}",linked,update(linked,i),False)
            yield Case(f"linked{i}{j}",linked,update(linked,j),True)
            yield Case(f"occupied{i}{j}",linked,request,False)
        for g,side in ((36,0),(65535,1)):
            two = medium((i,side,page(i,g,2)),(i,side^1,page(i,g-1)))
            prefix = "wrap" if g==65535 else "replace"
            yield Case(prefix+str(i),two,update(two,i),True)
            yield Case("undo-"+prefix+str(i),two,update(two,i,rollback=True),True)
    original = medium((0,0,page(0)))
    request = fork(original,0,1)
    full = medium(*[(i,0,page(i)) for i in m.SLOTS])
    yield Case("full",full,request,False)
    yield Case("cancel",original,replace(request,confirmed=False),False)
    yield Case("stale",original,replace(request,expected=replace(request.expected,generation=1)),False)
    yield Case("stale-crc",original,replace(request,expected=replace(request.expected,crc=1)),False)
    yield Case("missing-donor",empty,request,False)
    yield Case("wrong-dest",original,replace(request,dest=3),False)
    yield Case("bad-donor",original,replace(request,donor=3),False)
    yield Case("unknown-op",original,replace(request,op=7),False)
    yield Case("import",original,m.Request(m.IMPORT,1),False)
    yield Case("bad-save",original,m.Request(m.SAVE,1,body=body(1)),False)
    yield Case("no-prior",original,update(original,0,rollback=True),False)
    yield Case("lost",medium((0,0,bytes(m.PAGE))),request,False)
    yield Case("wrong-link",medium((0,0,page(0)),(2,0,page(2,link=m.Link(0,0,123)))),request,False)
    for name,g in (("tie",0),("half",32768),("gap",123)):
        yield Case(name,install(original,0,1,page(0,g,3)),request,False)
    yield Case("link-change",install(original,0,1,page(0,1,3,m.Link(2,0,1))),request,False)
    for name,wrong in malformed(0):
        yield Case("bad-"+name,install(original,0,1,wrong),request,False)
    for name,wrong in malformed(1):
        if wrong[-2:]==m.TAG and name not in ("crc","payload") and wrong[m.HEADER:m.CHECK]!=body(1):
            yield Case("stage-"+name,original,replace(request,body=wrong[m.HEADER:m.CHECK]),
                       False)

    for name,change in (("short",dict(body=request.body[:-1])),("long",dict(body=request.body+b"x")),
                        ("bad-confirm",dict(confirmed=2)),("wrong-key",dict(expected=m.ROOT_LINK)),
                        ("reserved-op",dict(op=255))):
        yield Case(name,original,replace(request,**change),False)
    last = medium(*[(i,j,page(i,65534+j,10*i+j)) for i in m.SLOTS for j in (0,1)])
    yield Case("six",last,update(last,2),True)
    yield Case("six-undo",last,update(last,2,rollback=True),True)
    yield Case("saturated",last,replace(update(last,2),body=saturated(2)),True)
    yield Case("stale-save",last,update(original,0),False)
    yield Case("stale-undo",last,update(original,0,rollback=True),False)
    yield Case("no-confirm",last,replace(update(last,2),confirmed=False),False)
    yield Case("old-only",last,replace(update(last,1),expected=m.scan(last)[1].prior.key),False)
    yield Case("bad-origin",last,replace(update(last,2),expected=m.scan(last)[1].page.key),False)
    yield Case("rollback-input",last,replace(update(last,0,rollback=True),body=body(0)),False)
    for i in (0,1):
        last = install(install(last,i+1,0,m.BLANK),i+1,1,m.BLANK)
        last = m.prepare(last,fork(last,i,i+1)).apply(last)
        last = m.prepare(last,update(last,i+1)).apply(last)
    for i in (0,1):
        yield Case(f"pinned-rollback{i}",last,update(last,i,rollback=True),False)
        yield Case(f"pinned-save{i}",last,update(last,i),False)
    yield Case("chain",last,update(last,2,serial=9),True)
    yield Case("chain-undo",last,update(last,2,rollback=True),True)
    yield Case("no-link",medium((1,0,page(1,link=m.Link(0,0,1)))),request,False)
    yield Case("self-link",install(original,0,1,edit(edit(page(0),7,b"\x01"),20,b"\x00")),request,False)
    yield Case("extra-link",install(original,0,1,edit(page(0),27,b"\x10")),request,False)
    yield Case("same",install(original,0,1,page(0)),request,False)
    yield Case("unsupported-first",install(original,0,0,edit(page(0),5,b"\x00")),request,False)
    yield Case("zero-media",bytes(m.MEDIA),request,False)
    yield Case("no-command",empty,m.Request(m.CREATE,0),False)
    yield Case("root-link",empty,m.Request(m.CREATE,1,expected=request.expected,body=body(1)),False)
    yield Case("bad-source",original,replace(update(original,0),donor=1),False)
    yield Case("bad-dest",original,replace(request,dest=255),False)
    for i in m.SLOTS:
        dirty = install(original,i,1,bytes(m.PAGE))
        yield Case(f"dirty{i}",dirty,request,False)
