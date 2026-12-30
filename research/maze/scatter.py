"""Build finite 65816 block moves for immutable compressed streams.

A transfer has one destination, an ordered list of independent source extents
and one RTS. There are no runtime successor pointers. Both the source manifest
and the emitted code must independently account for every byte.
"""
from dataclasses import dataclass
import json
from struct import pack, unpack_from

from english import layout
from research import require, checked
from research.c1 import seal
from . import board, walking
from .field import probe

STAGE, CELLS = 0xe000, 0xfa00
HOLD = {0x43, 0x44, 0x4d}
GUARD = walking.GUARD


def windows(stock):
    ledger = json.loads((probe.OUT/"manifest.json").read_text())["ledger"]
    original = checked("build/rs3.sfc").read_bytes()
    # Only full ExHiROM banks with no upper address alias. Keep the observed
    # read across the text extent and its neighbour outside every allocation.
    result = []
    for a,b in board.mirrors(stock,ledger):
        if a>>16 in HOLD:
            continue
        if a<=0x42265c<b:
            a = 0x42265e
        if a<b:
            require(layout.physical(a)==a and layout.physical(b-1)==b-1 and
                    stock[a:b]==original[a-0x400000:b-0x400000],"Non-mirror in allocation")
            result.append((a,b))
    require(result and all(b<=c for (_,b),(c,_) in zip(result,result[1:])),"Overlapping spans")
    return result


@dataclass(frozen=True)
class Piece:
    address: int
    size: int


def program(target, count, parts):
    """LDY #target / (LDX #offset, LDA #size-1, MVN bank,$7F)* / RTS."""
    require(0<count<=65536-target and 0<target<65536 and parts,"Transfer outside WRAM")
    code = bytearray(pack("<BH",0xa0,target))
    seen = []
    for p in parts:
        a,b = p.address,p.address+p.size
        require(0x402000<=a<b<=0x700000 and a>>16 not in HOLD and
                (a&65535)+p.size<=32768 and all(b<=i or a>=j for i,j in seen),
                "Repeated or illegal source")
        seen.append((a,b))
        code.extend(pack("<BHBHBBB",0xa2,a&65535,0xa9,p.size-1,0x54,0x7f,a>>16))
    require(count==sum(p.size for p in parts),"Truncated or overlong transfer")
    return bytes(code)+b"\x60"


def audit(code, target, expected, image, allowed):
    """Read final machine operands, including MVN's reversed bank order."""
    require(len(code)>=13 and len(code)%9==4 and code[0]==0xa0 and code[-1]==0x60 and
            int.from_bytes(code[1:3],"little")==target and target+len(expected)<=65536,
            "Unbounded transfer")
    output = bytearray()
    seen = set()
    for pos in range(3,len(code)-1,9):
        x,src,a,last,move,dest,bank = unpack_from("<BHBHBBB",code,pos)
        start = bank*65536+src
        end = start+last+1
        require((x,a,move,dest)==(0xa2,0xa9,0x54,0x7f) and src+last<32768
                and (start,end) in allowed and start not in seen, "Bad transfer instruction")
        seen.add(start)
        output.extend(image[start:end])
    require(output==expected,"Reassembled bytes differ")


class Cart:
    def __init__(self):
        self.stock = probe.image()
        self.image = bytearray(self.stock)
        self.valid = windows(self.stock)
        self.free = [list(r) for r in self.valid]
        self.writes = []
        self.users = {}
        self.parts = {}

    def reserve(self,n):
        return walking.reserve(self.free,n)

    def store(self,p,data,label):
        end = p+len(data)
        require(data and any(a<=p-GUARD and end+GUARD<=b for a,b in self.valid),
                "Resource escaped its ledger owner")
        require(all(end+2*GUARD<=a or p>=b+2*GUARD for a,b,_ in self.writes),
                "Overlapping guards")
        self.writes.append((p,end,label))
        self.image[p:end] = data

    def put(self,data,label):
        p = self.reserve(len(data))
        self.store(p,data,label)
        return p

    def hook(self,p,old,new,label):
        require(0<=p<0x400000 and old and len(old)==len(new) and
                self.stock[p:p+len(old)]==old and self.image[p:p+len(old)]==old,
                f"Unexpected original at {p:06X}")
        self.writes.append((p,p+len(old),label))
        self.image[p:p+len(old)] = new

    def place(self,data,owners,label,cut=None):
        parts = []
        pos = 0
        while pos<len(data):
            limit = cut if not pos and cut else len(data)-pos
            n = min(limit,max(b-a for a,b in self.free)-2*GUARD)
            require(0<n<=len(data)-pos,"No safe fragments left")
            p = self.put(data[pos:pos+n],label)
            self.users[p] = set(owners)
            parts.append(Piece(p,n))
            pos += n
            if cut and len(parts)==1:
                # The torture run requires a genuine bank change.
                untried = [s for s in self.free if s[0]>>16 != p>>16 and s[1]-s[0]>=len(data)-pos+4]
                start = walking.reserve(untried,len(data)-pos)
                self.store(start,data[pos:],label)
                self.users[start] = set(owners)
                parts.append(Piece(start,len(data)-pos))
                pos = len(data)
        self.parts[label] = parts
        return parts

    def finish(self):
        image = seal(self.image)
        restored = bytearray(image)
        for a,b,_ in self.writes:
            if a>=0x400000:
                require(image[a-2:a]==self.stock[a-2:a] and image[b:b+2]==self.stock[b:b+2],
                        "Modified guard")
            restored[a:b] = self.stock[a:b]
        for h in layout.HEADERS:
            restored[h+44:h+48] = self.stock[h+44:h+48]
        require(restored==self.stock,"Unaccounted image change")
        return image
