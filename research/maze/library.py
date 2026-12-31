"""Private paged event library. No change to the ordinary episode by default."""
from struct import pack
from research import require
from . import dialogue,episode
from .atlas import pointer

PAGE = 64


def tail(i):
    require(0<=i<65535,"Invalid continuation index")
    return pack("<BBH",0x4e,0xfb,i)


def read(image,root,count,index):
    """Independent reader for linked ExHiROM low-half mirror allocations."""
    require(0<=index<count<=65535,"Missing event")
    def fetch(p,n):
        require(0x402000<=p<0x700000 and (p&65535)+n<=32768 and
                p+n<=len(image) and n>0,"Cross-bank or missing record")
        return image[p:p+n]
    directory = fetch(root,4*((count+PAGE-1)//PAGE))
    p = 4*(index//PAGE)
    page = int.from_bytes(directory[p:p+4],"little")
    rows = fetch(page,5*min(PAGE,count-PAGE*(index//PAGE)))
    pos = 5*(index%PAGE)
    row = rows[pos:pos+5]
    addr = int.from_bytes(row[:3],"little")
    end = int.from_bytes(row[3:],"little")
    return addr,fetch(addr,end-(addr&65535))


class Library:
    """Keep map/actor and 2F targets local. Tail links take complete event units."""
    def __init__(self,entries):
        self.entries = list(entries)
        self.local = len(self.entries)
        require(2<=self.local<=240 and self.entries[1]==episode.END,"Invalid local directory")
        self.index = {code:i for i,code in enumerate(self.entries)}

    def intern(self,code):
        require(isinstance(code,bytes) and code,"Empty event unit")
        if code not in self.index:
            self.index[code] = len(self.entries)
            self.entries.append(code)
        return self.index[code]

    def chain(self,parts):
        """Join at explicit event boundaries only, sharing common suffixes."""
        target = None
        for unit in reversed(tuple(parts)):
            require(unit,"Empty fragment")
            target = self.intern(unit if target is None else unit+tail(target))
        require(target is not None,"Empty chain")
        return tail(target)

    def write(self,cart):
        count = len(self.entries)
        require(count<=65535 and all(isinstance(c,bytes) and c for c in self.entries),
                "Invalid event library size")
        rows = bytearray()
        placed = {}
        for code in sorted(set(self.entries),key=lambda v:(-len(v),v)):
            placed[code] = cart.put(code,"dialogue")
        for code in self.entries:
            addr = placed[code]
            end = (addr&65535)+len(code)
            require(end<=32768,"Split event")
            rows.extend(pointer(addr)+pack('<H',end))
        root = bytearray()
        for i in range(0,len(rows),5*PAGE):
            root.extend(pack("<I",cart.put(rows[i:i+5*PAGE],"event page")))
        self.root = cart.put(root,"event index")
        self.addresses = [placed[v] for v in self.entries]
        self.stats = dict(local=self.local,records=count,pages=len(root)//4,unique=len(placed),
                          bodies=sum(map(len,placed)),index=len(rows)+len(root),
                          banks=sorted({a>>16 for a in placed.values()}))
        return dict(Directory=self.root,ScriptCount=self.local,RecordCount=count,PageCount=len(root)//4)

    def audit(self,image):
        for i,code in enumerate(self.entries):
            require(read(image,self.root,len(self.entries),i)==(self.addresses[i],code),
                    f"Event {i} changed during link")


def projected():
    """Sizing only. No game entry references the unapproved readings."""
    for n in sorted(dialogue.catalog()):
        variants = {dialogue.variant(n,i,projection=True) for i in range(8)}
        for s in sorted(variants):
            if s.replace("⏸","").strip():
                yield dialogue.speech(s)+episode.END


class Paged(episode.Script):
    stress = False

    def write(self,cart):
        require(list(self.labels.values())==list(range(len(self.labels))) and
                self.labels.keys()==self.blocks.keys(),"Incomplete episode")
        # Exercise the same far path on a real reveal, voice and memory.
        # Reserve slots first so interning cannot alias a future trampoline.
        keys = ("legend","voice12a","member2")
        lib = self.library = Library([None if k in keys else self.blocks[k] for k in self.labels])
        if self.stress:
            for unit in projected():
                lib.intern(unit)
        for k in keys:
            lib.entries[self.labels[k]] = lib.chain([self.blocks[k]])
        if hasattr(self,"link_variants"):
            self.link_variants(lib)
        args = lib.write(cart)
        self.addresses = dict(zip(self.labels,lib.addresses))
        return args


class Pressure(Paged):
    stress = True


class Candidate(episode.Episode):
    script = Paged


class Projection(Candidate):
    script = Pressure
