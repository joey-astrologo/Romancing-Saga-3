"""Share four pages across all floors, including room-specific light and depth."""
from struct import pack, pack_into
import numpy as np

from research import require
from tools.resources import background,tiles
from tools.resources.packing import Reader
from . import OUTPUT,ROOMS,board,field_art
from .ground import BASE,IDS

STRIDE = 1033  # 8 literal runs of 128 bytes, then a zero terminator


def literal(page):
    lanes = background.page_lanes(page)
    require(all(len(l)==1024 for l in lanes),"Lane length")
    stream = b''.join(b''.join(b'\xff'+l[i:i+128] for i in range(0,1024,128))+b'\0' for l in lanes)
    require(len(stream)==4*STRIDE and background.read_page(Reader(stream))==page,"Literal page")
    return stream


class Motifs:
    def __init__(self,rooms):
        stream = Reader((OUTPUT/"common.rle").read_bytes())
        pages = [background.read_page(stream) for _ in range(4)]
        self.base = [literal(page) for page in pages]
        self.pool = {}
        self.patches = {}
        for name in ROOMS[1:21]:
            r = rooms[name]
            used = {v for layer in r.layers for v in (layer&1023).flat}
            real = list(board.pages(r.pages))
            output = bytearray()
            for i,p in enumerate(pages):
                changes = bytearray()
                data = bytearray(self.base[i])
                for j,(old,new) in enumerate(zip(p['tiles'],real[i][1])):
                    if 128*i+j not in used or old==new:
                        continue
                    raw = tiles.planar(new,4)
                    pos = 1+8*j+j//16
                    index = self.pool.setdefault(raw,len(self.pool)*32)
                    changes.extend(pack('<HH',pos,index))
                    for lane in range(4):
                        off = pos+lane*STRIDE
                        data[off:off+8] = raw[lane*8:lane*8+8]
                if changes:
                    self.patches[r.number,i] = bytes(changes)+bytes(2)
                output.extend(data)
            # Also check every unused tile against its real, unmodified value.
            r.pages = bytes(output)+real[4][0]
            field_art.confirm(r,*r.reference)

    def install(self,cart):
        index = bytearray(len(IDS)*32)
        pool = cart.put(b''.join(self.pool),'light and foreground patterns')
        for (n,i),rows in sorted(self.patches.items()):
            pointer = cart.put(rows,f'{n} substitutions {i}')
            pack_into('<I',index,32*(n-BASE)+4*i,pointer)
        return dict(TilePool=pool,PatchTable=cart.put(index,'substitution index'))


def audit(raw,writes,rooms,base):
    """Replay the final ROM tables, bounding every pattern operand and list."""
    from struct import unpack_from
    starts = {p:(end,label) for p,end,label in writes}
    table, = [p for p,end,label in writes if label=="substitution index"]
    pool, = [p for p,end,label in writes if label=="light and foreground patterns"]
    for r in rooms.values():
        for slot,(expected,_) in enumerate(board.pages(r.pages)):
            offset = 32*(r.number-BASE)+slot*4
            src, = unpack_from("<I",raw,table+offset)
            if slot==4 or r.number-BASE not in range(1,21):
                require(src==0,"Unexpected substitution")
                continue
            data = bytearray(base[slot])
            if src:
                end,owner = starts[src]
                require(owner==f"{r.number} substitutions {slot}" and
                        raw[end-2:end]==bytes(2) and (end-src)%4==2,"Invalid patch list")
                seen = set()
                for a in range(src,end-2,4):
                    dst,tile = unpack_from("<HH",raw,a)
                    require(dst not in seen and dst//129<8 and dst%129 in range(1,129,8) and
                            not tile%32 and pool+tile+32<=starts[pool][0],"Unsafe tile replacement")
                    seen.add(dst)
                    for lane in range(4):
                        d = dst+STRIDE*lane
                        p = pool+tile+8*lane
                        data[d:d+8] = raw[p:p+8]
            require(data==expected,"Literal stream readback")
