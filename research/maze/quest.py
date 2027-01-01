"""Private 8I2 link. Reuse the existing interpreter and event IDs."""
from struct import pack

from english.build import read
from research import require
from tools import field_maps
from . import aftermath, dialogue, intro_fix, party_names
from .atlas import pointer
from .episode import END
from .field import probe

DIVERSION = 0x670340
SIZE = 185
TAIL = bytes.fromhex("151936a6013472010a1137a63472020a1137a63472040a1136a600320a11")
LILITH = 0x8ff4  # shared by 448 and 449
ACTOR = bytes.fromhex("7fa6002628405954194002")


def diversion(cart):
    # A10 alone reads the wrong half of the result byte. Keep the entire
    # army program and the A11 compulsory encounter intact.
    p = 0x410000+5*0xa10
    require(cart.stock[p:p+5]==pointer(DIVERSION)+pack("<H",(DIVERSION&65535)+SIZE),
            "Moved diversion event")
    a = DIVERSION+SIZE-len(TAIL)
    b = a+len(TAIL)
    require(cart.stock[a:b]==cart.image[a:b]==TAIL and
            all(b+2<=i or j+2<=a for i,j,_ in cart.writes),"Unexpected diversion tail")
    cart.image[a:b] = TAIL.replace(b"\x34\x72",b"\x34\x73")
    cart.writes.append((a,b,"diversion event"))


def first_guard(stock):
    # The remaster separates the first chest guard from the diversion.
    # Admit that same SFC guard at *all* four outcomes, including tier 1.
    idx,rooms,_ = field_maps.scan(stock)
    require([n for n,p in enumerate(idx) if p==LILITH]==[448,449],"First guard room")
    room = rooms[LILITH]
    p = 0x380000+LILITH
    # The 0xFF terminator ends the action list. Both local exits follow
    # that list in the same bank and must travel with the descriptor.
    end = min(i for i in idx if i>LILITH)-LILITH
    raw = bytearray(stock[p:p+end])
    require(raw[room["continuation"]:]==bytes.fromhex("00ca01102201c9013c14"),
            "First treasure room exits changed")
    a = room["actors"][0]["offset"]
    require(raw[a:a+len(ACTOR)]==ACTOR,"First guard changed")
    raw[a+2] = 3
    return bytes(raw)


class Script(aftermath.Script):
    def narrate(self,n):
        return dialogue.fitted(aftermath.text(n),(n,),self.windows,narrator=True)


class Chapter(aftermath.Chapter):
    script = Script

    def install(self,cart):
        args = super().install(cart)
        record = first_guard(cart.stock)
        p = cart.put(record,"first treasure guard")
        return dict(**args,GuardStart=p&65535,GuardEnd=(p&65535)+len(record),GuardBank=p>>16)

    def options(self,cart):
        args = super().options(cart)
        require(self.vm.blocks["end"]==END,"Expected empty event")
        return dict(**args,QuestPolish=1,InnCode=3328+self.vm.labels["inn"],
                    QuietCode=3328+self.vm.labels["end"])

    def link(self,cart):
        super().link(cart)
        diversion(cart)
        ledger = read(probe.OUT/"manifest.json")["ledger"]
        party_names.install(cart,ledger)
        for p,data in intro_fix.edits(cart.stock,ledger).items():
            end = p+len(data)
            require(cart.image[p:end]==cart.stock[p:end] and
                    all(end+2<=a or p>=b+2 for a,b,_ in cart.writes),"Intro patch overlap")
            cart.image[p:end] = data
            cart.writes.append((p,end,intro_fix.LABEL))
