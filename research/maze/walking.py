"""8G1d. A bounded, opt-in directory on a disposable Enhanced cartridge."""
import json
from pathlib import Path
from struct import pack

import numpy as np
from PIL import Image

from english.assembler import assemble
from research import require
from tools import field_maps
from . import OUTPUT, board, depth, field_art, ground, native, verify
from .ground import BASE, IDS, TRIAL, HUB, FIRST, LARGE

LIMIT = BASE + len(IDS)
GUARD = 2
DIRECTORY = field_maps.DIRECTORY


def floor(name, g):
    folder = OUTPUT/name
    nav = g.nav
    dx, dy = np.subtract(ground.OFFSETS[name], nav["offset"])
    words = verify.layout((folder/"shared.layout").read_bytes())
    base = ground.place(words,g.grid.shape,(dx,dy),words[0,0])
    info = json.loads((folder/"room.json").read_text())
    mask = depth.coverage(folder, info)
    if info["doors"]:
        with Image.open(folder/"doors.png") as image:
            mask |= np.asarray(image.resize(mask.shape[::-1], Image.Resampling.NEAREST))[:,:,3] >= 128
    mask = ground.place(mask,tuple(8*v for v in g.grid.shape),(8*dx,8*dy),False)
    pages = (OUTPUT/"common.rle").read_bytes() + (folder/"fifth.rle").read_bytes()
    room = board.Room(IDS[name],(folder/"colors.pal").read_bytes(),pages,[base])
    return room,mask


def group(grounds,names,pool):
    """Pool both floors' foreground variants only in mutually unused common slots."""
    items = [floor(k,grounds[k]) for k in names]
    free = set(range(512))
    for room,_ in items:
        free.difference_update((room.layers[0] & 1023).flat)
    common = bytearray(items[0][0].chars()[:16384])
    packed = field_art.shadows(items,names,common,free,pool)
    slots = {}
    for room,mask in items:
        require(room.palettes == items[0][0].palettes, "Floor palette")
        base, = room.layers
        room.pages = packed + list(board.pages(room.pages))[-1][0]
        _, ids = verify.raster(room.pages,base,room.palettes,with_indices=True)
        require(ids.min() > 0, "Transparent floor")
        full, edges = depth.split(mask)
        base[full] |= depth.HIGH
        backing = np.full((32,32),base[0,0],dtype="<u2")
        seen = set()
        for y,x in np.argwhere(edges.any(axis=2)).tolist():
            pos = y%32, x%32
            require(pos not in seen, "Ambiguous backing")
            seen.add(pos)
            backing[pos] = base[y,x]
            art = ids[y*8:y*8+8,x*8:x*8+8]
            cut = np.where(edges[y,x].reshape(8,8),art,0).astype("u1")
            raw,ref = native.encode([cut],[int(base[y,x]>>10&7)-1],(1,1))
            if raw not in slots:
                require(free, "No common slots left")
                i = min(free)
                free.remove(i)
                slots[raw] = i
                common[32*i:32*(i+1)] = raw
            base[y,x] = int(ref[0,0]) | slots[raw] | depth.HIGH
        room.layers.append(backing)
    packed = native.pack_pages(bytes(common))
    for room,mask in items:
        room.pages = packed + list(board.pages(room.pages))[-1][0]
        field_art.confirm(room,room.reference[0],mask)
    return {key:r for key,(r,_) in zip(names,items)},sorted(slots.values())


def pair(grounds):
    rooms,slots = group(grounds,(FIRST,LARGE),[])
    return rooms[FIRST],rooms[LARGE],slots


def make_rooms():
    grounds = {name:ground.read(name) for name in TRIAL}
    links = ground.links(grounds)
    first,large,slots = pair(grounds)
    hub = board.hub(IDS[FIRST])
    hub.number = IDS[HUB]
    field_art.hub(hub)
    rooms = {HUB:hub,FIRST:first,LARGE:large}
    for name,r in rooms.items():
        r.exits = links[name]
        r.terrain = grounds[name].grid.tobytes()
    return grounds,rooms,slots


def reserve(spans, length):
    """Best fit, with guard bytes on both sides and both Enhanced windows protected."""
    require(length>0,"Empty allocation")
    fit = [s for s in spans if s[1]-s[0] >= length+2*GUARD and
           0x402000 <= s[0] < s[1] <= 0x700000 and s[0]>>16 not in (0x43,0x44,0x4d)
           and s[0]>>16 == (s[1]-1)>>16 and (s[1]-1)&65535 < 32768]
    require(fit, f"No bank-local trial space for {length} bytes")
    slot = min(fit,key=lambda s:(s[1]-s[0],s[0]))
    address = slot[0]+GUARD
    slot[0] += length+2*GUARD
    return address


def directory(records, start):
    require(records and set(records)<=set(IDS.values()), "Unsupported extension IDs")
    offsets, body = [], bytearray()
    for n in range(BASE,LIMIT+1):
        offsets.append(start+2*(LIMIT-BASE+1)+len(body))
        if n in records:
            require(records[n],"Empty descriptor")
            body.extend(records[n])
    require(start>=0 and offsets[-1]<=32768,"Directory crosses bank")
    return pack(f"<{len(offsets)}H",*offsets)+body


class Extension:
    def __init__(self):
        self.records = {}
        self.users = {}
        self.pages = {}
        self.savings = 0

    def allocate(self,blob,label,spans,write):
        number,kind,*_ = label.split()
        if kind=="page" and blob in self.pages:
            p = self.pages[blob]
            self.savings += len(blob)
        else:
            p = reserve(spans,len(blob))
            write(p,blob,label)
            if kind=="page":
                self.pages[blob] = p
        self.users.setdefault(p,set()).add(int(number))
        return p.to_bytes(3,"little")

    def record(self,r,group,ptrs,allocate):
        require(r.number not in self.records and r.number in IDS.values(),"Duplicate room")
        grid = np.frombuffer(r.terrain,"u1").reshape(r.layers[0].shape)
        ptrs.append(allocate(ground.cells(grid,r.exits),f"{r.number} cells"))
        data = board.descriptor(r,group,ptrs,None,limit=LIMIT)
        rd = field_maps.Reader(data)
        parsed = rd.record()
        require(parsed["sources"] == [int.from_bytes(b,"little") for b in ptrs] and
                parsed["actions"] == [16+256*i for i in range(len(r.exits))] and rd.pos+5*len(r.exits)==len(data),
                "Truncated room or exits")
        self.records[r.number] = data

    def install(self,stock,spans,write):
        for key,value in ground.PROPERTIES.items():
            p = 0x39a400+4*key
            require(stock[p:p+4] == pack("<I",value),"Changed SFC terrain table")
        require(set(self.records)=={IDS[k] for k in TRIAL},"Missing walking rooms")
        self.index = p = reserve(spans,len(directory(self.records,0)))
        write(p,directory(self.records,p&65535),"extension directory")
        flags = dict(TrialIndex=p-2*BASE, TrialBank=p>>16, TrialEnd=2*LIMIT, OriginalEnd=2*BASE)
        code,_,_ = assemble(Path(__file__).with_name("directory.asm"),
                            [s for k,v in flags.items() for s in ("-D",f"{k}={v}")])
        self.routine = addr = reserve(spans,len(code))
        write(addr,code,"extension selector")
        require(stock[0x3c71:0x3c7d]==bytes.fromhex("bf0005f885b7bf0205f885ba") and
                stock[0x3c88:0x3c8e]==bytes.fromhex("e220a9f885b9"), "Loader changed")
        write(0x3c71,b"\x22"+addr.to_bytes(3,"little")+b"\x80\x06"+b"\xea"*6,"select descriptor")
        write(0x3c8a,b"\xa5\xb9","use selected bank")


def build():
    grounds, rooms, slots = make_rooms()
    ext = Extension()
    raw,writes = board.build(list(rooms.values()),extension=ext)
    stock = board.probe.image()
    require(raw[0x380000:0x390000] == stock[0x380000:0x390000],"Original descriptors changed")
    for a,b,_ in writes:
        if a>=0x400000:
            require(raw[a-GUARD:a]==stock[a-GUARD:a] and raw[b:b+GUARD]==stock[b:b+GUARD],
                    "Window guard changed")
    return grounds,rooms,slots,ext,raw,writes
