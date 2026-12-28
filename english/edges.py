"""Tiny tables and remnants of overlapped historical code.

The old operands after unconditional transfers are presentation-control
residues. Retain them as named slices to isolate future comparison failures.
They are neither current call sites nor evidence of executed instructions.
"""
from struct import pack
from tools.cartridge import require
from .layout import pointer
from .bold import THIN


def tables(catalog,stock):
    def end(key):
        r=catalog.index[key]
        return (r["start"]+r["length"])%65536
    yield "NoOpSpeakerVector",0x3bee,pointer(0xfee0,local=0xc0)
    yield "ThinSpaceAdvance",0x3a5ad6,bytes([catalog.font.width[THIN]])
    yield "MaskBitOrder",0x6dfe6c,bytes(1<<i for i in range(8))
    yield "HibiscusMarkerEnd",0x5dcf30,pack("<H",end("90F"))
    yield "TravelLimits",0x6a3980,pack("<HH",end("490"),end("492"))
    yield "LotanMaskBoundary",0x5d602e,pack("<H",0x8700)
    yield "EscapeLastGuard",0x67a206,bytes([10])
    for p,tile,jog in ((0x5f5be,0x384,0),(0x5f5ca,0x394,0),(0x5f613,0x384,2),(0x5f62c,0x394,1)):
        require(stock[p+2:p+4]==bytes([2,255])and stock[p+8:p+12]==bytes([1,255,42,0]),"Tactics heading")
        name=f"TacticsMap_{p:06X}"
        if jog:
            yield name+"Cursor",p,bytes([stock[p]-jog])
            yield name+"Upper",p+4,pack("<HB",tile,stock[p+6]-jog)
        else:
            yield name+"Upper",p+4,pack("<H",tile)
        yield name+"Lower",p+8,pack("<BBH",2,255,tile+8)


def previous():
    # First opcode before the old army queue moved from an odd origin.
    yield "FormerQueuePushY",0x650109,bytes([0x5a])
    for p,y in ((0x650497,20),(0x650733,7),(0x6508e9,5),(0x65095b,7),(0x650d21,3),
                (0x6518df,3),(0x651fd5,3),(0x653daf,3)):
        yield f"FormerQueueY_{p:06X}",p,bytes([y])
    # Previous JML / JMP targets. Only the specified operand bytes survive.
    for p,target,start,n in ((0x587c0e,0x661820,1,2),(0x5ed336,0x5ed360,0,2),
                             (0x618d88,0xfeaaf1,1,2),(0x65110d,0x68b600,0,3),
                             (0x6624dc,0x69c300,2,1),(0x662b0c,0xc30fad,2,1),
                             (0x662b17,0x661820,1,2),(0x662b19,0x661820,2,1),
                             (0x662b1a,0x661820,2,1),(0x662b1b,0x661820,1,2),(0x69a339,0xc30fad,0,3)):
        yield f"FormerTransfer_{p:06X}",p,target.to_bytes(3,"little")[start:start+n]
    # BIT #0, BNE -3 and BRA +0 were used as calibrated delays.
    bit=bytes([0x89])+pack("<H",0)
    wait=bytes([0xd0,(-3)&255])
    skip=bytes([0x80,0])
    nop=bytes([0xea])
    for p in (0x5834aa,0x58354b,0x587c04,0x662aa5,0x662b11):
        tail={0x5834aa:nop,0x587c04:skip*2}.get(p,b"")
        yield f"FormerCountdown_{p:06X}",p,wait+tail
    yield "FormerMatchTime",0x662a2b,wait[1:]+nop+bit
    yield "FormerAwardTime",0x662b3c,bytes([4])+skip*2
    yield "FormerReportTime",0x662c18,bit*2+nop+skip[:1]
    yield "ReportTime",0x662c20,bit+nop*2
    yield "FormerRobinMiss",0x5ef8f4,bytes([11])
    for p in (0x68b61d,0x68bc6d):
        yield f"FormerMenuBank_{p:06X}",p,pack("<H",0x6800)
    # Both overwritten victory checks originally compared the actor with 42.
    cmp_actor=bytes([0xc9])+pack("<H",42)
    yield "PriorVictoryTest",0x69a126,cmp_actor+bytes([0xd0,51,0xd0])
    yield "PriorAwardTest",0x6bc00c,cmp_actor[1:]+bytes([0xd0,13])+nop


def spacing():
    # Alignment holes and lone zero operands displaced by later code.
    for p,count in ((0x5297b,5),(0x52a56,26),(0x19e512,4),(0x2a0fce,2),(0x2d62eb,4),
                    (0x452a95,11),(0x54209f,1),(0x56158c,1),(0x561607,2),(0x58102c,2),
                    (0x5d302f,1),(0x61852b,9),(0x61862b,9),(0x61872b,9),(0x618dcf,1),
                    (0x6871fc,1),(0x6aa9b6,2),(0x6da067,9),(0x7a5e72,8)):
        yield f"CodeReserve_{p:06X}",p,bytes(count)
