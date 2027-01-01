"""Isolated Snes9x controller. Reads snapshots and emits one pad mask per frame."""
from pathlib import Path
import runpy
import sys


class Pad:
    def __init__(self,options):
        self.paths = {int(k):{int(p):v for p,v in d.items()} for k,d in options["paths"].items()}
        self.trace = dict(rooms=[],events=[],battles=[],progress=[],steps=0)
        self.last = self.next = self.pause = 0
        self.battle = False

    def buttons(self,t,w,scheduled):
        def word(p):
            return w[p]+w[p+1]*256
        if t<900:
            return scheduled
        area,x,y = (word(p) for p in (0xd0a7,0xd9aa,0xd9ac))
        f = w[0xf505]
        active = w[0x1300:0x1303]==b"\xb1\0\xff" and not w[0x76]
        def mark(name,*values):
            rows = self.trace[name]
            if not rows or rows[-1][1:]!=list(values):
                rows.append([t,*values])
        mark("rooms",area)
        mark("progress",f,w[0xf507]>>4,w[0xf501]>>4,(w[0xf4fd]>>1)&15,w[0xf4f5]>>4,
             w[0xf4f3]&48,w[0xf4b0]>>4)
        if w[0x76] and 3328<=word(0xd51b)<3584:
            mark("events",word(0xd51b)-3328)
        fighting = w[0x1300:0x1303]==b"\x32\xa0\xfe"
        if fighting and not self.battle:
            self.trace["battles"].append([t,area,w[0x1306],word(0x2000),word(0x2014)])
        if fighting:
            self.battle = True
        elif w[0x1300:0x1303]==b"\xb1\0\xff":
            self.battle = False
        if t<5320 or t>=165834:
            return scheduled
        if not area:
            raise ValueError(f"Party lost at frame {t}")
        if not active:
            return 256 if t%7<3 else 0
        if area==913:
            # Let the dragons pass the first crossing on Floor 17.
            self.pause = self.pause or t+680
            if t<self.pause:
                return 0
        if t<self.next:
            return self.last if t<self.next-9 else 0
        if x%8 or y%8:
            return 0
        cleared = {901:f&16,906:w[0xf506]&128,911:w[0xf4fd]&64,916:w[0xf501]&4}
        row = self.paths.get(area+1000 if cleared.get(area) else area,{})
        key = row.get(x//8+128*(y//8))
        if area==896:
            key = "up" if f&2 else "a"
        if area==917:
            key = "up" if y>272 else "a"
        if not key:
            return 0  # map transition
        self.next = t+12
        self.last = {"up":16,"down":32,"left":64,"right":128,"a":256}[key]
        self.trace["steps"] += 1
        return self.last


if __name__=="__main__":
    worker = Path(__file__).resolve().parents[2]/"enhanced/tests/worker.py"
    runpy.run_path(str(worker))["replay"](sys.argv[1],Pad)
