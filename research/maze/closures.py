"""8H1a2. Replay only the flag slices of successful Rev 1 Gate events."""
from itertools import permutations
from enhanced.tests.readers import readers
from research import checked,require
from tools.events import event_rebuild as events
from . import boundary

# In flag order, entry, normal victory, fourth victory, offset of SET on each.
ROUTES = {136:(0x6c3,0x6c4,0x6c6,45,10),137:(0x61a,0x61b,0x61d,49,13),
          138:(0x69b,0x69c,0x6a0,54,10),139:(0x57f,0x580,0x582,46,10)}
HANDLER = {0x33:0x2f5f,0x36:0x3051,0x37:0x3069}


def slices():
    rom = checked("build/rs3.sfc").read_bytes()
    records = events.extract(rom,extended=True)
    formats = events.supplemental(rom)
    sites = {}
    for n in {v for row in ROUTES.values() for v in row[:3]}|{0x743,0x746,0x749,0x74b,0x6eb,0x6ee}:
        r = records[n]
        offset = 0
        for op in r["ops"]:
            p = r["start"]+offset
            data = events.encode(dict(start=p,length=1,ops=[op]),formats)
            require(rom[p:p+len(data)]==data,"Changed event encoding")
            sites[n,offset] = data
            offset += len(data)
    def verify(n,p,h):
        require(sites[n,p]==bytes.fromhex(h),f"Review {n:03X}+{p}")
    for flag,(enter,win,last,a,b) in ROUTES.items():
        verify(enter,0,f"33{flag:02x}df")
        verify(enter,30,"338c44")
        verify(enter,33,f"{last:04x}")
        verify(enter,63,f"{win:04x}")
        verify(win,0,"0743")
        verify(win,a,f"36{flag:02x}0d")
        verify(last,b,f"36{flag:02x}0d")
        require(all(any(i==n and t in (call.to_bytes(2,"big"),b"\x32"+call.to_bytes(2,"big")) for (i,_),t in sites.items())
                    for n,call in ((win,0x749),(last,0x74b))),"Victory transfer changed")
    for n,p,h in [(0x743,19,"338c1f"),(0x743,22,"0744"),(0x743,54,"378c"),
                  (0x749,12,"0746"),(0x746,3,"33881f"),(0x746,6,"4e09"),(0x746,8,"3788"),
                  (0x746,10,"3335cc"),(0x746,13,"4e02"),(0x746,15,"3788"),(0x749,16,"378c"),
                  (0x74b,17,"378c"),(0x6eb,66,"36880d"),(0x6eb,72,"338c44"),
                  (0x6eb,75,"06ee"),(0x6eb,93,"378c"),(0x6eb,95,"338c11"),
                  (0x6eb,98,"378c"),(0x6ee,27,"378c")]:
        verify(n,p,h)
    return sites


class Replay:
    # Supply operands read from the decoded Japanese command at each site.
    # Branch following words become two inline stops, so its native cursor
    # exposes the decision without entering the event stack or scene.
    def __init__(self,sites):
        self.sites = sites
        self.ram = bytearray(131072)
        self.pos = 0xf800
        self.code = ["lda.b #$7e\nsta.b $7a\nldx.w #$ffff\nstx.b $7b"]

    def call(self,cmd):
        p = self.pos
        self.pos += 6
        require(self.pos<=0xfb00 and len(cmd)<=3,"Probe bank overflow")
        self.ram[p:p+6] = cmd.ljust(6,b"\x4d")
        self.code.append(f"ldx.w #{p}\nstx.b $78\njsr.w {HANDLER[cmd[0]]}")
        if cmd[0]==0x33:
            self.code.append(f"ldx.b $78\ncpx.w #{p+3}")
        return self

    def op(self,n,p):
        return self.call(self.sites[n,p])

    def close(self,i,flag,dragon):
        enter,win,last,a,b = ROUTES[flag]
        if dragon:
            self.op(0x6eb,66).op(0x6eb,72)
            self.code.append(f"beq Last{i}")
            self.op(0x6eb,93).op(0x6eb,95)
            self.code.append(f"bne Done{i}")
            self.op(0x6eb,98)
            self.code.append(f"bra Done{i}\nLast{i}:")
            self.op(0x6ee,27)
        else:
            self.op(enter,30)
            self.code.append(f"bne Normal{i}")
            self.op(last,b).op(0x74b,17)
            self.code.append(f"brl Done{i}\nNormal{i}:")
            self.op(0x743,19)
            self.code.append(f"beq Ready{i}")
            self.op(0x743,54)
            self.code.append(f"Ready{i}:")
            self.op(win,a)
            # Gate004 can advance the unclosed Bune flag on another win.
            self.op(0x746,3)
            self.code.append(f"beq Count{i}")
            self.op(0x746,8).op(0x746,10)
            self.code.append(f"beq Count{i}")
            self.op(0x746,15)
            self.code.append(f"Count{i}:")
            self.op(0x749,16)
        self.code.append(f"Done{i}:")

    def sample(self,i):
        base = 0x3010+8*i
        for j,addr in enumerate((0xf4ad,0xf4ae,0xf4af,0xf4b0,0xf4b1,0xf505)):
            self.code.append(f"lda.w {addr}\nsta.w {base+j}")
        self.code.append(f"lda.b #140\njsr.w $370d\nsta.w {base+6}")
        # Synthetic projection of the remaster's inclusive 0..4 test only.
        self.call(bytes.fromhex("338c04"))
        self.code.append(f"beq Block{i}\ninc.w {base+7}\nBlock{i}:")

    def run(self,raw,order,early,dragon,neighbor,mikhail=False):
        self.ram[0xf484] = 12 if mikhail else 0
        self.ram[0xf4ad:0xf4b2] = bytes((0xa5,0,0,early*16+neighbor,0x5a))
        self.ram[0xf505] = 63
        self.code.append("ldx.w #39\nClearLog:\nstz.w $3010,x\ndex\nbpl ClearLog")
        self.sample(0)
        for i,flag in enumerate(order,1):
            self.close(i,flag,dragon and flag==136)
            self.sample(i)
        w = readers(self.ram,0xc0,"\n".join(self.code),origin=0x8000,raw_base=raw)
        log = []
        for i in range(5):
            a,x,y,p,b,relay,value,allowed = w[0x3010+i*8:0x3018+i*8]
            states = [x>>4,x&15,y>>4,y&15]
            want = [13 if f in order[:i] else 1+int(not mikhail) if f==136 and i else 0
                    for f in ROUTES]
            require(states==want and value==(i+1 if i else early) and allowed==int(i==4)
                    and (a,p,b,relay)==(165,16*value+neighbor,90,63),
                    f"Closure {order} step {i} {states} {value} {allowed} packed {p}")
            log.append([*states,value,p,allowed])
        return dict(order=order,early=early,gwayne=dragon,mikhail=mikhail,states=log)


def check(raw):
    require(19921 in boundary.reference()["anchors"],"Remaster gate check moved")
    sites = slices()
    return [Replay(sites).run(raw,order,early,dragon,n%16,mikhail)
            for n,order in enumerate(permutations(ROUTES))
            for early in (0,1) for dragon in (False,True) for mikhail in (False,True)]
