"""A checked partition of the same section definitions that feed the English link."""
from bisect import bisect_right
from dataclasses import dataclass
from struct import pack

from english import build, layout, resources
from english.catalog import overrides
from tools.build import toolchain
from tools.cartridge import SIZE, require, sha, verify
from . import ENGLISH, LEDGER, START, STOP, ITEM_START, ITEM_STOP


@dataclass(frozen=True)
class Part:
    name: str
    start: int
    data: bytes
    kind: str
    source: object

    @property
    def end(self):
        return self.start+len(self.data)

    def record(self):
        return [self.start,self.end,self.name,self.kind,self.source,sha(self.data)]

    def slice(self,a,b):
        require(self.start<=a<b<=self.end,"Section slice")
        origin = self.source+a-self.start if self.kind in ("shared","replica") else self.source
        return Part(self.name,a,self.data[a-self.start:b-self.start],self.kind,origin)


def sections(stock):
    """Keep English sources as owners. The control image is only a comparator."""
    verify(stock)
    plan = layout.Layout(stock,build.protected())
    control,rows = resources.link(plan,overrides(),resources.changes(),toolchain())
    build.audit(stock,control,rows)
    require(sha(control)==ENGLISH and sha(build.encoded(rows))==LEDGER,
            "New upstream needs an ownership and live-reader audit")
    parts = []
    for a,b,name,kind,source,digest in rows:
        if kind=="shared":
            data = stock[source:source+b-a]
        elif name=="header":
            data = control[a:b]
        else:
            owner,data,tag,origin = plan.sites[a]
            require((owner,tag,origin)==(name,kind,source),"English plan drift")
        require(len(data)==b-a and sha(data)==digest,"Source and linked owner disagree")
        parts.append(Part(name,a,bytes(data),kind,source))
    return parts, control


def header(old):
    data = bytearray(old)
    require(len(data)==80 and data[37:41]==bytes([0x35,2,13,3]),"Wrong upstream header")
    data[2:6] = b"R3EN"
    data[16:37] = b"RS3 ENHANCED".ljust(21)
    data[40] = 5
    return bytes(data)


class Planner:
    def __init__(self,parts):
        self.parts = parts
        self.starts = [p.start for p in parts]
        self.replacements = {}
        self.names = {p.name for p in parts}
        self.protected = list(build.protected())+[(0xff00,0xff0d)]
        self.changes = []
        self.symbols = {}

    def owner(self,a,b):
        i = bisect_right(self.starts,a)-1
        require(i>=0 and a<b<=self.parts[i].end,f"Unowned or multiple owners at {a:06X}")
        return self.parts[i]

    def _emit(self,p,old,consumer):
        layout.extent(p.start,len(p.data))
        require(p.name and p.name not in self.names and consumer and p.source,"Missing or duplicate owner")
        require(old.start<=p.start<p.end<=old.end,"Outside original owner")
        require(all(p.end<=q.start or p.start>=q.end for q in self.replacements.values()),
                f"Collision at {p.name}")
        self.names.add(p.name)
        self.replacements[p.start] = p
        self.changes.append(dict(name=p.name,start=p.start,end=p.end,consumer=consumer,
                                 owner=old.name,before=sha(old.slice(p.start,p.end).data)))

    def place(self,name,pc,data,source,consumer,alignment=1):
        layout.extent(pc,len(data),alignment)
        require(any(lo<=pc<pc+len(data)<=hi for lo,hi in ((START,STOP),(ITEM_START,ITEM_STOP)))
                and layout.physical(pc)==pc,"Outside Enhanced window")
        old = self.owner(pc,pc+len(data))
        require(old.name=="mirror" and old.kind=="shared" and old.source==old.start-SIZE,
                "Not a free mirror")
        self._emit(Part(name,pc,bytes(data),"enhanced",source),old,consumer)

    def menu(self,name,pc,before,data,owner,consumer):
        """Checked English text or code inside the existing help renderer."""
        layout.extent(pc,len(data))
        old = self.owner(pc,pc+len(data))
        require(0x5a4000<=pc<pc+len(data)<=0x5a5800 and old.name==owner and
                old.kind in ("menus","assembly") and old.slice(pc,pc+len(data)).data==before,
                f"Unexpected help owner {name}")
        self._emit(Part(name,pc,bytes(data),"enhanced-help","enhanced/accessories.py"),old,consumer)

    def hook(self,name,pc,before,data,source,consumer,owner="stock",shadow=None):
        """One checked old instruction span. Any alias decision must be explicit."""
        a = layout.physical(pc)
        b = a+len(data)
        require(layout.address(a)==pc and b<=SIZE and len(before)==len(data) and
                all(b<=x or a>=y for x,y in self.protected),"Invalid or protected hook")
        old = self.owner(a,b)
        require(old.name==owner and old.kind!="cartridge" and old.slice(a,b).data==before,
                f"Stale hook {name}")
        mirror = self.owner(a+SIZE,b+SIZE)
        equal = mirror.slice(a+SIZE,b+SIZE).data==before
        if shadow:
            require(mirror.name==shadow and equal and mirror.kind in ("shared","replica")
                    and a%65536>=0x8000,"Wrong shadow")
            self._emit(Part(name+"Shadow",a+SIZE,bytes(data),"enhanced-shadow",source),mirror,name)
        else:
            require(a%65536<0x8000 or not equal or mirror.kind not in ("shared","replica"),
                    "Explicit shadow choice required")
        self._emit(Part(name,a,bytes(data),"enhanced-hook",source),old,consumer)
        self.symbols[name] = pc

    def partition(self):
        pending = iter(sorted(self.replacements.values(),key=lambda p:p.start))
        p = next(pending,None)
        for old in self.parts:
            a = old.start
            while p and p.start<old.end:
                if a<p.start:
                    yield old.slice(a,p.start)
                yield p
                a = p.end
                p = next(pending,None)
            if a<old.end:
                yield old if a==old.start else old.slice(a,old.end)
        require(not p,"Unplaced section")

    def link(self,enable=True):
        if enable:
            for h in layout.HEADERS:
                old = self.owner(h,h+80)
                require(old.name=="header","Unknown header")
                self._emit(Part(f"EnhancedHeader_{h:06X}",h,header(old.data),"cartridge",
                                "enhanced/layout.py"),old,"ExHiROM loader")
        else:
            require(not self.replacements,"Unexpected feature in control")
        parts = list(self.partition())
        image = bytearray().join(p.data for p in parts)
        require(len(image)==layout.TOTAL,"Incomplete image")
        total = sum(image)&65535
        ledger = []
        for p in parts:
            if p.start in layout.HEADERS:
                image[p.start+44:p.start+48] = pack("<HH",total^65535,total)
                p = Part(p.name,p.start,image[p.start:p.end],p.kind,p.source)
            ledger.append(p.record())
        return bytes(image),ledger


def audit(image,ledger,control,changes):
    """Invert every declared delta and reject unaccounted bytes, including aliases."""
    require(len(image)==len(control)==layout.TOTAL and sha(control)==ENGLISH,"Control image")
    copy = bytearray(image)
    cursor = 0
    seen = {}
    for a,b,name,kind,source,digest in ledger:
        require(a==cursor<b<=len(image) and a>>16==(b-1)>>16 and
                sha(image[a:b])==digest,"Section mismatch")
        if kind.startswith("enhanced") or kind=="cartridge":
            require(name not in seen,"Duplicate Enhanced section")
            seen[name] = (a,b)
        cursor = b
    require(cursor==len(image) and len(seen)==len(changes),"Partition mismatch")
    for r in changes:
        a,b = seen.pop(r["name"])
        require([a,b]==[r["start"],r["end"]] and sha(control[a:b])==r["before"],"Delta owner")
        copy[a:b] = control[a:b]
    require(not seen and copy==control,"Undeclared change")
    check = sum(image)&65535
    for h in layout.HEADERS:
        data = bytearray(header(control[h:h+80]))
        data[44:48] = pack("<HH",check^65535,check)
        require(image[h:h+80]==data and image[h-176:h-163]==control[h-176:h-163],
                "Header, checksum or veneer")
    for a,b in build.protected():
        require(image[a:b]==control[a:b],"Protected owner changed")
