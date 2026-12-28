"""ExHiROM placement with an explicit owner for each physical byte."""
from bisect import bisect_left
from dataclasses import dataclass
from struct import pack, unpack_from

from tools.cartridge import BANK, SIZE, require, sha

TOTAL = 2 * SIZE
HEADERS = (0xFFB0, 0x40FFB0)


def physical(pc):
    """Decode ROM only. System RAM, I/O and save windows never resolve here."""
    require(0 <= pc < 1 << 24, "24-bit address required")
    bank, word = divmod(pc, BANK)
    require(bank not in (0x7E, 0x7F) and (bank & 64 or word >= 0x8000),
            f"No ROM at {pc:06X}")
    return (pc & (SIZE-1)) + (0 if bank >= 0x80 else SIZE)


def address(pos):
    """Prefer full banks, using the 3E/3F upper windows for the last two banks."""
    require(0 <= pos < TOTAL, "File address out of range")
    pc = pos + 0xC00000 if pos < SIZE else pos if pos < 0x7E0000 else pos - SIZE
    require(physical(pc) == pos, "ROM has no bus mapping")
    return pc


def sram(pc):
    bank, word = divmod(pc, BANK)
    require(0 <= bank <= 255 and 0x20 <= (bank & 0x7F) <= 0x3F and 0x6000 <= word < 0x8000,
            "Outside HiROM save area")
    return word - 0x6000


def pointer(pos, *, local=None):
    pc = address(pos)
    if local is None:
        return pc.to_bytes(3, "little")
    require(0 <= local < 256 and physical(local * BANK + pos % BANK) == pos,
            f"Pointer does not fit bank {local:02X}")
    return pack("<H", pos % BANK)


def extent(pos, n, alignment=1, dma=1):
    require(alignment > 0 and not alignment & (alignment-1) and pos % alignment == 0,
            "Invalid placement alignment")
    require(0 < n <= BANK - pos % BANK and dma in (1, 2, 4) and n % dma == 0,
            "Empty, bank-wrapping or incomplete transfer")
    require(address(pos+n-1) == address(pos)+n-1, "Nonlinear placement")


@dataclass(frozen=True)
class Region:
    name: str
    start: int
    end: int

    def __post_init__(self):
        require(self.name and self.start >= SIZE, "Only allocate in named expansion regions")
        extent(self.start, self.end-self.start)


class Layout:
    def __init__(self, stock, protected=()):
        require(len(stock) == SIZE, "Expected one base image")
        self.stock = stock
        self.protected = list(protected) + [(p, p+80) for p in HEADERS]
        self.sections = {}
        self.starts = []
        self.sites = {}

    def place(self, name, pos, data, kind, source, *, alignment=1, dma=1):
        require(name and name not in self.sections and name not in ("stock","mirror","header")
                and kind and source, f"Duplicate or undefined owner {name}")
        data = bytes(data)
        extent(pos, len(data), alignment, dma)
        end = pos+len(data)
        require(all(end <= a or pos >= b for a,b in self.protected), f"Protected region at {name}")
        i = bisect_left(self.starts,pos)
        if i:
            previous = self.starts[i-1]
            require(previous+len(self.sites[previous][1]) <= pos, f"Overlap before {name}")
        if i < len(self.starts):
            require(end <= self.starts[i], f"Overlap after {name}")
        self.starts.insert(i,pos)
        self.sites[pos] = (name,data,kind,source)
        self.sections[name] = pos
        return pos

    def allocate(self, name, regions, data, kind, source, *, alignment=1, dma=1, local=None):
        """First aligned fit in caller-approved regions, in declaration order."""
        require(alignment > 0 and alignment & (alignment-1) == 0, "Invalid alignment")
        occupied = sorted(self.protected+[(p,p+len(self.sites[p][1])) for p in self.starts])
        for region in regions:
            p = region.start
            if local is not None:
                require(0 <= local < 256, "Invalid local bank")
                if local in (0x7e,0x7f) or (local & 63) != (p//BANK & 63) or local >= 128:
                    continue
                if not local & 64:
                    p = max(region.start, region.start//BANK*BANK+0x8000)
            for a,b in occupied+[(TOTAL,TOTAL)]:
                p = (p+alignment-1) & -alignment
                if p+len(data) <= min(a,region.end):
                    pointer(p,local=local)
                    return self.place(name,p,data,kind,source,alignment=alignment,dma=dma)
                p = max(p,b)
                if p >= region.end:
                    break
        raise ValueError("No eligible space for "+name)

    def ref(self, name, *, local=None, offset=0):
        require(name in self.sections, f"Undefined section {name}")
        pos = self.sections[name]
        require(0 <= offset < len(self.sites[pos][1]), "Offset outside section")
        return pointer(pos+offset,local=local)

    def link(self):
        image = bytearray(self.stock*2)
        sites = self.sites.copy()
        for p in HEADERS:
            header = bytearray(self.stock[0xFFB0:BANK])
            header[37],header[39] = 0x35,13
            sites[p] = ("header",header,"cartridge","english/layout.py")
        for p,(_,data,_,_) in sites.items():
            image[p:p+len(data)] = data
        checksum = sum(image) & 65535
        for p in HEADERS:
            image[p+44:p+48] = pack("<HH",checksum ^ 65535,checksum)
        cursor = 0
        ledger = []
        for pos in [*sorted(sites),TOTAL]:
            while cursor < pos:
                end = min((cursor//BANK+1)*BANK,pos)
                ledger.append([cursor,end,"stock" if cursor < SIZE else "mirror",
                               "shared",cursor%SIZE,sha(image[cursor:end])])
                cursor = end
            if pos < TOTAL:
                name,data,kind,source = sites[pos]
                cursor += len(data)
                ledger.append([pos,cursor,name,kind,source,sha(image[pos:cursor])])
        validate(image,self.stock)
        return bytes(image),ledger


def validate(image,stock):
    require(len(image)==TOTAL and len(stock)==SIZE,"ExHiROM length")
    checksum = sum(image)&65535
    for p in HEADERS:
        header = image[p:p+80]
        expected = bytearray(stock[0xFFB0:BANK])
        expected[37],expected[39] = 0x35,13
        require(unpack_from("<HH",header,44)==(checksum^65535,checksum),"Cartridge checksum")
        require(header[:44]==expected[:44] and header[48:]==expected[48:],"Header or vectors")
    require(image[0xFF00:0xFF0D]==image[0x40FF00:0x40FF0D]==stock[0xFF00:0xFF0D],
            "Reset or interrupt veneer changed")
