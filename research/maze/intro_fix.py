"""Extend the December 29 battle speech directory for Julian's title demo."""
from struct import pack

from english.combat import bubble, shout
from english.resources import changes, sources
from research import require
from .dialogue import font

LABEL = "Twin Spike speech"
MOVE = 0x3b8e
LOOKUP = 0x52d838
FIRST = 0x52d500
ENTRY = FIRST-(0x3bc0-MOVE)
ART = 0x509680


def edits(stock,ledger):
    # battle_calls.asm uses the same lookup for width and ink. For the
    # upper range, FD:xxxx + $9940 indexes the directory in bank $52.
    code = bytes.fromhex("c9c03b901bc9403eb016694099")
    require(stock[LOOKUP:LOOKUP+len(code)]==code and ENTRY==0x520000+MOVE+0x9940 and
            any(a==0x52d800 and b==0x52d85c and name=="battle_calls_52D800"
                and kind=="assembly" for a,b,name,kind,*_ in ledger),"Unexpected speech lookup")
    labels = sources(changes())["labels"]
    fight = labels["battle"]
    name = dict(fight["moves"])[MOVE][1]
    pad = fight["pad"].get(name,0)
    width,(top,bottom) = shout(font(),name,pad)
    cells,bias = bubble(stock,MOVE,width,pad)
    require(name=="Twin Spike" and len(top)==len(bottom)==128,"Unexpected Twin Spike art")
    # Leave the four intervening move IDs without a signature so they
    # still use the native fallback. The old directory never moves.
    row = pack("<BBHHBBH",cells,bias,ART&65535,(ART&65535)+len(top),
               ART>>16,len(top)-1,0x5352)
    data = {ENTRY:row.ljust(FIRST-ENTRY,b"\0"),ART:top+bottom}
    for p,block in data.items():
        q = p+len(block)
        windows = labels["windows"]["calls"][str(p>>16)]
        require(any(x<=(p&65535)<(q&65535)<=y for x,y in windows)
                and any(a<=p<q<=b and owner=="mirror" and kind=="shared"
                        for a,b,owner,kind,*_ in ledger)
                and stock[p:q]==stock[p-0x400000:q-0x400000],"Speech window in use")
    return {LOOKUP+1:bytes([MOVE&255]),**data}
