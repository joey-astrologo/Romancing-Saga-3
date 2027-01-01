"""Private 8I1 link, separate from the accepted Maze and retail builds."""
from contextlib import closing
from functools import lru_cache
import sqlite3
from struct import pack

from research import PRIVATE, checked, require
from tools import field_maps
from . import dialogue, integration, interlude
from .atlas import pointer
from .episode import END, assign, show, wait
from .staging import DIM, LIGHT, cue, flash, turn, walk

# Unused chest indices 132..134. PAID remains distinguishable from walking
# away or striking the mayor. Neither choice grants a second opportunity.
STATUS = 0xf4fa
TRAPPED, RATS, PAID = 16, 32, 64
EAST = 0xf4bc  # A4, Zelnam, high nibble
GATE, MAYOR = 0x75d, 11
SOURCE = {GATE:(0x71e3d0,1578), MAYOR:(0x737e48,93), 30:(0x671870,1864),25:(0x6d0710,1175)}
KEYS = ("gateExit","plans","eastPlans","inn","sleep","solo","sand","known","memo",
        "vision","wake","knownWake","mayor","demand","compensate","punch","leave","pay","hmph")


@lru_cache(None)
def source():
    p = checked(PRIVATE/"reference/work/rs3.sqlite")
    with closing(sqlite3.connect(p.resolve().as_uri()+"?mode=ro&immutable=1",uri=True)) as db:
        return dict(db.execute("SELECT line,en FROM messages WHERE line BETWEEN 35868 AND 36582 "
                               "OR line BETWEEN 44020 AND 44092"))


# Compact the long desert clue for the SFC window. Preserve the specific
# Naj Desert identification for Khalid and each character's voice.
CLUES = (
    "That desert I saw... I bet it holds a clue to the way east!",
    "That desert in the distance... Could it help us find a way east?",
    "I saw a desert in my dream. Maybe we can find a hint there about going east.",
    "That distant desert at the start of my dream... My intuition says that's our way east.",
    "I'd know those sands even in a dream. The Naj Desert! That's our lead on a way east.",
    "Hmph. A subtle clue. That desert on the horizon must hold the key to our journey east.",
    "I could just make out a distant desert. Perhaps it holds a clue to the way east?",
    "That desert at the start of my dream was a sign. It will help us get to the east.",
)


def text(n,i=0):
    tags = (dialogue.LEADS[i],"male" if i in (0,3,4,5) else "female")
    line = dialogue.BRANCH.sub(lambda m:m[2] if m[1] in tags else "",source()[n])
    line = line.replace("dicussion","discussion").replace("—","...").replace("[*member $00] and party","The party")
    line = line.replace("[*member $00]","The lone traveler")
    require("[" not in line and "]" not in line and line.strip(),f"Unresolved line {n}")
    return CLUES[i] if n==36440 else line.strip()


def speech(actor,*ns,i=0):
    return bytes((75,actor))+dialogue.speech(" ".join(text(n,i) for n in ns),ns)


def transfer(p):
    # Queue a native local exit. The destination loader installs its own
    # exit list immediately, including the Lance inn on the final jump.
    return b"".join(assign(b,0x28+j,255) for j,b in enumerate(pointer(p)))+b"\x4b\xff\x10\x00"+wait(10)


def gather(v):
    # SpawnPartyActor uses the actual member graphic, including alternate outfits.
    out = bytearray()
    paths = (
        (0, ((1,35),(2,22))),
        (3, ((0,30),(2,20),(1,32))),
        (0, ((1,35),)),
        (1, ((0,30),(2,22))),
        (2, ((3,28),)),
    )
    for i,(d,path) in enumerate(paths,1):
        out += v.test(255,"sleep",i,0xf319)
        out += bytes((72,0,1,i,23,44))+wait(1)
        out += walk(i,*path)+turn(i,d)
    return bytes(out)+v.jump("sleep")


def dream(v,lib):
    jump = v.jump
    def east(key):
        return v.test(240,key,48,EAST)
    def branch(n,after):
        return b"\x4e\xf0"+pack("<8H",*(lib.intern(speech(0,n,i=i)+after) for i in range(8)))
    def put(name,code):
        lib.entries[v.ref(name)] = code

    put("gateExit",bytes.fromhex("4f521001")+wait(8)+jump("plans"))
    put("plans",turn(0,1)+east("eastPlans")+branch(35876,jump("inn")))
    put("eastPlans",branch(36010,jump("inn")))
    put("inn",transfer(v.dest[141])+turn(0,2)+gather(v))
    put("sleep",wait(60)+DIM+wait(12)+v.test(255,"solo",1,0xf319)+v.narrate(35953)+jump("sand"))
    put("solo",v.narrate(35992)+jump("sand"))
    put("sand",b"\x4f\x06"+wait(38)+transfer(v.dest[372])+LIGHT+
        walk(0,(1,11),(2,24),(1,13))+east("known")+speech(0,36082)+jump("memo"))
    put("known",speech(0,36252)+jump("memo"))
    put("memo",turn(0,3)+wait(10)+turn(0,2)+wait(10)+speech(0,36094)+
        walk(0,(2,23),(1,14))+turn(0,1)+wait(15)+branch(36103,lib.chain([speech(255,36134,36138,36146)+
        wait(10)+branch(36156,lib.chain([cue(169)+wait(8)+speech(0,36216)+jump("vision")]))])))
    put("vision",transfer(v.dest[594])+show(0,False)+wait(20)+
        b"".join(turn(j,1)+speech(255,n)+wait(8) for j,n in enumerate((36293,36298,36303,36308),1))+
        DIM+flash(32,True)+speech(255,36313)+wait(20)+LIGHT+speech(255,36331)+
        cue(169)+flash(62)+LIGHT+flash(1,True)+branch(36352,jump("wake")))
    put("wake",transfer(v.dest[142])+wait(35)+east("knownWake")+branch(36440,END))
    # All eight share the first sentence. Emit it once.
    parts = [text(36545,i).rsplit("⏸",2) for i in range(8)]
    require(len({x[0] for x in parts})==1,"Unexpected wake variant")
    put("knownWake",b"\x4b\x00"+dialogue.speech(parts[0][0],(36545,))+b"\x4e\xf0"+
        pack("<8H",*(lib.intern(dialogue.speech(x[1],(36545,))+END) for x in parts)))


def mayor(v,lib):
    def put(name,code):
        lib.entries[v.ref(name)] = code
    put("mayor",v.test(PAID,"hmph",address=STATUS)+b"\x4b\x01"+dialogue.speech("I'm the mayor.")+
        v.test(TRAPPED,"demand",address=STATUS)+END)
    choices = (("Punch him.","punch"),("Walk away.","leave"))
    put("demand",v.test(RATS,"compensate",address=STATUS)+b"\x4b\x00"+v.menu(*choices))
    put("compensate",b"\x4b\x00"+v.menu(("Demand 10,000 aurum.","pay"),*choices))
    put("leave",assign(0,STATUS,TRAPPED)+END)
    put("punch",cue(8)+turn(1,0)+wait(4)+turn(1,2)+wait(4)+turn(1,1)+
        speech(1,44063)+v.jump("leave"))
    put("pay",speech(1,44073)+cue(9)+b"\x4e\xf4\x08"+END)
    put("hmph",speech(1,44087)+END)


class Script(integration.Script):
    def narrate(self,n):
        return speech(255,n)

    def link_variants(self,lib):
        # The temporary local slots must never shadow the existing END target.
        lib.index[END] = self.labels["end"]
        super().link_variants(lib)
        with dialogue.measured(self.windows):
            dream(self,lib)
            mayor(self,lib)
            for key in KEYS:
                self.blocks[key] = lib.entries[self.labels[key]]


def event(stock,n):
    p,size = SOURCE[n]
    start = 0x410000+5*n
    require(stock[start:start+5]==pointer(p)+pack("<H",(p&65535)+size),f"Moved story event {n:X}")
    return stock[p:p+size]


def patch(cart,n,offset,old,key,v):
    require(event(cart.stock,n)[offset:offset+len(old)]==old,"Changed story command")
    a = SOURCE[n][0]+offset
    b = a+len(old)
    require(cart.image[a:b]==old and all(b+2<=i or j+2<=a for i,j,_ in cart.writes),
            "Overlapping story link")
    cart.image[a:b] = bytes((50,13,v.labels[key]))+END*(len(old)-3)
    cart.writes.append((a,b,"story event"))


class Chapter(integration.Chapter):
    script = Script
    extra_copy_bytes = 3600
    aftermath = True

    def memory(self):
        super().memory()
        for key in KEYS:
            self.vm.add(key,END)

    def options(self,cart):
        args = super().options(cart)
        self.vm.dest = {n:cart.put(interlude.jump(n,x,y),"dream exit")
                        for n,x,y in ((141,25,32),(372,26,9),(594,16,21),(142,27,34))}
        return dict(**args,Aftermath=1,SandsCode=3328+self.vm.labels["sand"],VisionCode=3328+self.vm.labels["vision"])

    def install(self,cart):
        args = super().install(cart)
        idx,maps,_ = field_maps.scan(cart.stock)
        p = idx[594]
        r = maps[p]
        data = bytearray(cart.stock[0x380000+p:0x380000+p+r["continuation"]])
        data[r["sites"][0x3d3c]+7] |= 128
        cast = ((199,23,15,2),(199,20,10,1),(199,9,15,3),(199,12,10,1),(150,16,14,1))
        data[r["sites"][0x3ddc]:r["sites"][0x3e85]] = b"".join(
            bytes((30,x,y,64|d,pic,0,0,0,2)) for pic,x,y,d in cast)+b"\xff"
        require(len(field_maps.Reader(data).record()["actors"])==5,"Vision cast mismatch")
        a = cart.put(data+b"\0","dream vision")
        return dict(**args,Aftermath=1,PlansCode=13+256*self.vm.labels["plans"],VisionCode=3328+self.vm.labels["vision"],
                    VisionStart=a&65535,VisionEnd=(a&65535)+len(data),VisionBank=a>>16)

    def link(self,cart):
        super().link(cart)
        patch(cart,GATE,1574,bytes.fromhex("4f521001"),"gateExit",self.vm)
        patch(cart,MAYOR,20,bytes.fromhex("50a385"),"mayor",self.vm)
        require(event(cart.stock,30)[-2:]==b"\x37\x86" and
                event(cart.stock,25)[58:66]==bytes.fromhex("36860f4e0336860e"),"Rat event changed")
        for a,key in ((0x3051,"RatWon"),(0x3069,"Trapped")):
            cart.hook(a,bytes.fromhex("c220e678"),b"\x5c"+pointer(self.symbols[key]),key)
