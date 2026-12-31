"""Private second pass. Keep the original chapter available for comparisons."""
from hashlib import sha256
from pathlib import Path
from struct import pack_into

from english.assembler import assemble

from research import require
from . import caption, encounters, episode, ground, patrols
from .atlas import pointer

# Origins in 16px background cells, in the same order as the explicit roster.
# Use the native navigation rows (2/4). The forward pair stays on the right.
QUARTET = ((5,7),(5,1),(0,1),(0,7))
TALL = ((4,5),(5,1),(0,6))
ORIGINS = {
    146: ((4,7),(5,3),(0,1),(0,7)),
    148: ((4,7),(5,2),(0,5),(0,9)),
    149: ((6,9),(6,3),(0,4)),
    154: ((5,6),(5,0),(0,4)),
    155: QUARTET, 156: QUARTET, 157: QUARTET,
    161: TALL, 162: TALL,
}


def bounds(stock,n,ids,origins=ORIGINS):
    """Reject unsafe rosters before the cartridge can invoke the native allocator."""
    require(len(ids) in (2,3,4),"Unknown roaming layout")
    dims = [stock[0x26e400+i] for i in ids]
    if n==248:
        require(ids==[27,25,20],"Unexpected compact set")
        dims = [34]*3
    if n==103:
        require(ids==[168,168],"Unexpected paired roster")
        dims = [34,34]
    if n==251:
        require(ids==[52,53,53,51],"Unexpected centaur roster")
        dims[0] = 34
    sizes = [(d&15,d>>4) for d in dims]
    require(all(w and h for w,h in sizes),"Missing image size")
    layout = {2:7,3:4,4:2}[len(ids)]
    p = 0x3e756b+13*layout+3
    if n in (155,156,157):
        require(len(ids)==4 and ids[2]==ids[3] and sizes==[(2,3)]*4,
                "Pair sharing requires identical back-row monsters")
        sizes_to_load = sizes[:3]
    elif n==192:
        require(ids==[11,9,9] and sizes==[(3,2),(2,4),(2,4)],"Group 192 sharing")
        sizes_to_load = sizes[:2]
    elif n==165:
        require(ids==[36,38,37,37] and sizes==[(2,3),(2,2),(3,2),(3,2)],"Group 165 sharing")
        sizes_to_load = sizes[:3]
    else:
        sizes_to_load = sizes
    require(sum(w*h for w,h in sizes_to_load)<=20,"Enemy block pool exhausted")
    cells = set()
    coords = bytearray()
    if n in origins:
        require(len(origins[n])==len(ids),"Missing origin")
    for i,(w,h) in enumerate(sizes):
        if n in origins:
            x,y = origins[n][i]
            coords.extend((2*y+4*h-1,2*x+4*w-1))
        else:
            bottom,right = stock[p+2*i:p+2*i+2]
            x,y = (right+1)//2-2*w,(bottom+1)//2-2*h
        require(0<=x<=10-2*w and 0<=y<=14-2*h,f"Outside battle area in {n}")
        rect = {(x+u,y+v) for u in range(2*w) for v in range(2*h)}
        require(cells.isdisjoint(rect),f"Overlapping enemies in {n}")
        cells.update(rect)
    return coords


def directory(routes):
    """Index by room and native slot, including empty slots. Cursors count bytes."""
    floors = 20 if any(r["floor"]>15 for r in routes) else 15 if any(r["floor"]>10 for r in routes) else 10 if any(r["floor"]>5 for r in routes) else 5
    data = bytearray(floors*16*2)
    chapters = (encounters.SCRIPTS,encounters.SECOND,encounters.THIRD,encounters.FOURTH)
    for row in routes:
        i = 2*((row['floor']-1)*16+row['slot'])
        path = row['path']
        script = 6400+row["group"]
        require(1<=row['floor']<=floors and 1<=row['slot']<=(14 if row['floor']>5 else 10) and
                script in chapters[(row["floor"]-1)//5] and not 6576<=script<=6580 and
                not any(data[i:i+2]) and 1<len(path)<128 and
                all(0<=x<128 and 0<=y<128 for x,y in path) and
                all(a!=b for a,b in zip(path,path[1:]+path[:1])),"Invalid patrol")
        pack_into('<H',data,i,len(data))
        data.extend((row['group'],row['sequence'],2*len(path)))
        for x,y in path:
            data.extend((x,y))
    return data


class FixedScript(episode.Script):
    fixed_patrols = True


class Chapter(caption.Caption):
    script = FixedScript

    def __init__(self,tables=None):
        super().__init__(tables,"Sphinx's Riddle")

    def bind(self,grounds,rooms,routes,choices):
        result = super().bind(grounds,rooms,routes,choices)
        self.routes,self.coverage = patrols.routes(self,grounds)
        for row in self.routes:
            # All source programs explicitly set speed zero at entry.
            row["sequence"] = 6
            end = 9*row['slot']
            self.actors[ground.ROOMS[row['floor']]][end-2:end] = bytes([64,6])
        return result

    def options(self,cart):
        for row in self.routes:
            offset = 0x380000+2*row["sequence"]
            task = 0x380000+int.from_bytes(cart.stock[offset:offset+2],"little")
            require(cart.stock[task]==0x2c,"Patrol needs a long wander entry")
        return dict(Patrols=cart.put(directory(self.routes),"absolute patrols"))

    placement = staticmethod(bounds)

    def link(self,cart):
        super().link(cart)
        for pos,original,label in (
            (0x21972,"206f1760","Layout"),
            (0x11080,"20ad11da","Share"),
            (0x5e65,"a910850d","Patrol"),
        ):
            old = bytes.fromhex(original)
            jump = b"\x5c"+pointer(self.symbols[label])
            cart.hook(pos,old,jump.ljust(len(old),b'\xea'),label)
        original = cart.stock[0x11697:0x116e2]
        require(sha256(original).hexdigest()==
                "da99c80b6a0699dfda5db565a78e1bb3b645e59f78b09cae008c6477d87b6999",
                "Unexpected stock image retirement code")
        body = assemble(Path(__file__).with_name("retire.asm"),
                        ["-D",f"Retire={self.symbols['Retire']}"])[0]
        require(len(body)==67,"Retirement return address moved")
        cart.hook(0x11697,original,body.ljust(len(original),b'\xea'),"retire image")
