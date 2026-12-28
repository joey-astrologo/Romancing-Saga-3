"""Relocate the shared C5 status calculator and adapt its calls to return across banks."""
from struct import pack,pack_into,unpack_from
from tools.cartridge import require,sha
from .assembler import compile_unit
from .build import ROOT,OUT

START=0x5d209
END=0x5d66b
HEADER=(0xd24b,0xd2b5)
CALLS=(0xd20c,0xd281,0xd2a6,0xd2d7,0xd2f2,0xd2fe,0xd317,0xd32e,
       0xd33a,0xd351,0xd368,0xd374,0xd38b,0xd399,0xd39c,0xd3cb,
       0xd400,0xd43d,0xd44a,0xd4ff,0xd513,0xd52c,0xd54b,0xd55f,
       0xd598,0xd5b1,0xd5ca,0xd5dc,0xd632,0xd650,0xd666)


def panel(stock,inventory,tools):
    original=stock[START:END]
    require(sha(original)=="c855a6e3d0de61fb38cee16cb032ba7fa81c513fb737b42966d34486b23743e5",
            "Revisit status calls")
    body=bytearray(original)
    entry=0xf460
    code,meta=compile_unit(ROOT/"english/asm/direct.asm",["-D",f"Inventory={int(inventory)}"],tools,OUT/"objects")
    require(meta["origin"]==0xf836 and len(code)==71,"Redraw slot")
    body[0xd5df-0xd209:0xd62b-0xd209]=code+bytes(5)
    # Replace the final RTS by NOP or SEC (incoming carry or success), RTL.
    require(body[-1]==0x60,"Expected RTS")
    body[-1:]=bytes([0xea if inventory else 0x38,0x6b])
    redirects={0xd2d7:0xf854 if inventory else 0xf84a}
    if inventory:
        redirects.update({0xd43d:0xfa00,0xd4ff:0xfb80,0xd598:0xfb80,0xd650:0xfa00,0xd666:0xfa00})
    def redirect(pc,dest):
        k=pc-0xd209
        require(body[k]==0x20,"Expected local JSR")
        pack_into("<H",body,k+1,dest)
    for site in HEADER:
        redirect(site,entry+len(body))
    body+=bytes([0x22])+pack("<HB",0x9cb0,0xfd)+bytes([0x60])
    stubs={}
    for site in CALLS:
        dest=unpack_from("<H",original,site-0xd209+1)[0]
        if dest not in stubs:
            at=entry+len(body)
            stubs[dest]=at
            # PHK, PEA return-1, PEA address of C5 RTL - 1, JML target, RTS.
            body+=pack("<BBHBHBHBB",0x4b,0xf4,at+10,0xf4,0x2e7e,0x5c,dest,0xc5,0x60)
        redirect(site,redirects.get(site,stubs[dest]))
    require(len(body)==1260,"Return veneer count")
    return body


def render(stock,tools):
    for inv,addr in enumerate((0x23f460,0x5df460)):
        yield ("RecipientRedraw" if inv else "FieldRedraw"),addr,panel(stock,inv,tools),"relocated","english/direct.py"
