"""High-resolution Enhanced menu strings and bank C5 short-call adapters."""
from struct import pack

from english.interface import quadrant
from english.menus import cells
from tools.cartridge import require, sha

# One low bitplane per Mode 5 cell, in native tile order. See NewLine.
TEXT = (
    ("Heading", "New Game+", 5),
    ("Question", "Start game with previous data?", 12),
    ("Confirm", "Load this save data?", 8),
    ("Yes", "Yes", 2),
    ("No", "No", 2),
    ("Missing", "No usable save data.", 7),
    ("Changed", "Save data changed.", 8),
    ("Select", "Select a save", 5),
    ("Unavailable", "Unavailable", 4),
    ("Disabled", "Yes", 2),
    ("Slot1", "Slot 1", 3),
    ("Slot2", "Slot 2", 3),
    ("Slot3", "Slot 3", 3),
)
INK = 0x4d4800
# The Enhanced validation hook at ED2A branches over the entire original
# checksum loop to ED7E. Only this unreachable span and its shadow are used.
BRIDGE = 0xc5ed31
CALLS = dict(OpenLoad=0x8383, Wait=0xf955, Buttons=0x3946, Vertical=0x38d5,
             Cursor=0xe645, Sound=0xf360, Span=0xd84e, Bar=0xe6a8, Slot=0xecca,
             Name=0x2a30, Vitals=0xd07a, Palette=0xe15d, Sprite=0xe0de, Pose=0xe20a)


def definitions():
    for i,name in enumerate(CALLS):
        yield f".DEFINE Native{name} ${BRIDGE+5+i*4:06x}"
    pos = 0
    for name,_,width in TEXT:
        yield f".DEFINE Text{name} ${pos:04x}"
        pos += 32*width
    require(pos<=2048,"New Game text overflow")


def render(font):
    out = bytearray()
    for name,text,width in TEXT:
        # Bold has a plus-minus but no standalone plus. Draw this single
        # sign at the baseline of the translated heading.
        if text.endswith("+"):
            row = cells(font,text[:-1],width)
            for i in range(7):
                for x,y in ((58+i,8),(61,5+i)):
                    row[quadrant(x,y)] |= 128>>(x%8)
        else:
            row = cells(font,text,width,True)
        if name=="Disabled":
            row = bytes(v & (0xaa if i%2 else 0x55) for i,v in enumerate(row))
        out.extend(row)
    return out


def bridge(plan,stock,labels):
    before = stock[BRIDGE&0x3fffff:0x5ed7e]
    require(sha(before)=="59bee28460450970b63b11fe80a6ef8bef10fb20363678c206aee2fde4459697",
            "Unexpected C5 preview routine")
    data = b"\x22"+labels["MenuGate"].to_bytes(3,"little")+b"\x60"
    data += b"".join(pack("<BHB",0x20,addr,0x6b) for addr in CALLS.values())
    require(len(data)<=len(before),"Native menu wrappers exceed displaced code")
    plan.hook("MenuBridge",BRIDGE,before,data.ljust(len(before),b"\xea"),
              "enhanced/labels.py","MenuGate",shadow="mirror")
