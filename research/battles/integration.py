"""Private 8I3c and 8I5 changes on the reviewed 8I3b game."""
from english import windows
from research import require
from research.maze.dialogue import font
from tools.cartridge import sha
from . import evasion, help_review as helptext, prototype

EFFECTS = (135,57,192,208,210,188)
WEIGHT = 0x5413c0
LABEL = 0x65de00


def weight_edits(f):
    data, s = prototype.compile_asm("weight")
    def block(a,b):
        return data[s[a]-s["Paint"]:s[b]-s["Paint"]]
    code = block("Paint","End")
    require(0x540000+s["Paint"]==WEIGHT and WEIGHT+len(code)<=0x541600
            and s["Keep"]==s["End"] and len(data)==s["Done"]-s["Paint"], "Weight extent")
    tile = bytearray(64)
    tile[::2] = windows.face(f,b"",("text","Wt",1,1,0,1))
    page = bytes([0x22])+(0x540000+s["Page"]).to_bytes(3,"little")+bytes([0xea]*2)
    return {
        WEIGHT:(bytes(len(code)),code),
        LABEL:(bytes(64),bytes(tile)),
        0x561f1:(bytes.fromhex("a22e208ef13f"),page),
        0x5678d:(bytes.fromhex("a53d4a853dad443d38e53db002a9000a8d443da53a8d423da53b8d433d"),
                 block("Keep","Value")),
        0x567ec:(bytes.fromhex("a9188508a903850c640e640f204ed8"),block("Value","Done")),
    }


def link(parent,labels):
    raw = evasion.link(parent)
    f = font()
    helptext.evidence(raw)
    edits = weight_edits(f)
    approved = {k:lines for k,(group,lines,_) in helptext.SUGGEST.items() if group=="Effect"}
    require(set(approved)==set(EFFECTS),"Recheck effect selection")
    for k,lines in approved.items():
        edits.update(helptext.fit(raw,f,k,lines))
    game = prototype.apply(raw,edits)
    records = {entry["k"]:entry["lines"] for entry in labels["help"]}
    require(len(records)==145 and approved.keys()<=records.keys(),"Help catalog")
    for k,lines in records.items():
        require(helptext.readback(raw,k)==helptext.pack(f,lines) and
                helptext.readback(game,k)==helptext.pack(f,approved.get(k,lines)),f"Help {k}")
    return game,dict(before_menu=sha(raw),edits={f"{p:06X}":len(b) for p,(_,b) in edits.items()})


FIRST = 8301
BAG = (144,169,145,146,147,148,149,150,151,152)


def outfit(b):
    from research.maze.starts import KNOWN_ARTS
    require(b[0x110]==6 and b[2:248:41]==bytes((0,1,2,3,4,6))
            and b[262:264]==bytes((1,3)) and b[0x11a]==1,"Unexpected party")
    b[39:43] = bytes((97,177,187,192))
    b[0x121:0x121+2*len(BAG)] = bytes(n for item in BAG for n in (item,1))
    b[19:21] = bytes((135,57))
    for k in (135,57):
        b[KNOWN_ARTS+k//8] |= 128>>(k%8)
    # Julian has water and moon. Give the earth spell to Ellen.
    b[27:35] = bytes((192,208,210))+bytes([255])*5
    b[68:76] = bytes((188,))+bytes([255])*7
    for p in (9,50):
        b[p:p+2] = bytes((100,100))


def practice(game,seed):
    from enhanced.tests import media
    source = media.page(seed,0)
    require(media.select(seed)=={0:source},"Expected single private donor")
    cart = prototype.drill(game,"spells",first=FIRST)
    body = bytearray(media.inspect(source,0))
    outfit(body)
    battery = seed
    for slot in range(3):
        # A visible minute per slot, independent of the practice selector.
        body[0x102:0x105] = bytes([0,slot+1,0])
        body[0x111:0x113] = (FIRST+slot).to_bytes(2,"little")
        page = media.packet(source,slot,body=body)
        require(media.inspect(page,slot)[2:]==body[2:],"Practice body")
        battery = media.replace(battery,slot,page)
    require(media.select(battery)=={i:media.page(battery,i) for i in range(3)},"Practice slots")
    return cart,battery
