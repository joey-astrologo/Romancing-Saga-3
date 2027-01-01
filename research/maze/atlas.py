"""Link private map packs against the unchanged Enhanced image."""
from collections import defaultdict
from pathlib import Path
import re
from struct import pack_into,unpack_from

import numpy as np

from english.assembler import assemble
from english.archives import plane
from research import require
from tools import field_maps
from . import board,evidence,gates,native,ground,walking,scatter,strips
from .ground import IDS,BASE,HUB
from .motifs import audit as audit_motifs

# All normal caller opcodes are asserted even when using a cached test ROM.
HOOKS = (
    (0x3c71,"bf0005f885b7bf0205f885ba","SelectRecord"),
    (0x3f15d4,"c22029ff00","ColorSet"),
    (0x3f1249,"bf02adf9","PageBank"),
    (0x3f1340,"bf02adf9","PageBank"),
    (0x4846,"228806ff","Dimensions"),
    (0x4915,"227406ff","Flags"),
    (0x493b,"226c06ff","Secondary"),
    (0x497d,"226c06ff","Primary"),
)


def compile_core(**values):
    code,_,symbols = assemble(Path(__file__).with_suffix('.asm'),
                            [s for k,v in values.items() for s in ('-D',f'{k}={v}')])
    return code,{n:int(p,16) for p,n in re.findall(r'^00:([0-9A-Fa-f]+) (\w+)',symbols,re.M)}


def pointer(p):
    return p.to_bytes(3,'little')


def blocks(room):
    """Slot 0..4 pages, 5 primary, 6 backing, 7 terrain. Bank is always 7F."""
    data = {i:(scatter.STAGE,v) for i,(v,_) in enumerate(board.pages(room.pages))}
    pointers = []
    end = evidence.addresses(room)[2]
    require(end<=scatter.STAGE and len(room.layers)<=2,"Stage overlaps decoded planes")
    terrain = scatter.CELLS
    for i,layer in enumerate(room.layers):
        blob = native.program(layer)[0]
        target = max(end,min(scatter.STAGE,scatter.CELLS-len(blob)))
        terrain = max(terrain,target+len(blob))
        require(end<=target,"Staged plane overflow")
        data[5+i] = target,blob
        pointers.append(pointer(0x7f0000+target))
    shape = room.layers[0].shape
    grid = np.frombuffer(room.terrain,'u1').reshape(shape)
    cells = ground.cells(grid,room.exits)
    require(terrain+len(cells)<=65536,"Staged terrain overflow")
    data[7] = terrain,cells
    pointers.append(pointer(0x7f0000+terrain))
    # The original selector bytes stay valid. Extended readers use the map word.
    record = board.descriptor(room,0,pointers,None,limit=walking.LIMIT)
    parsed = field_maps.Reader(record).record()
    require(parsed["sources"]==[int.from_bytes(p,'little') for p in pointers],"Pointer order")
    return record,data


class Atlas(scatter.Cart):
    def __init__(self,rooms,*,split=False,motifs=None,choices=(gates.START,),compact=False,story=None):
        super().__init__()
        require(HUB in rooms and self.stock[0x3cf60d:0x3cf614]==bytes(range(7)),
                "No recovery hub or consecutive palette rows")
        self.records = {}
        palettes = bytearray(4*len(IDS))
        colors = {}
        resources = defaultdict(list)
        for name,r in rooms.items():
            require(IDS[name]==r.number and len(r.palettes)==224,"Unexpected field")
            record,data = blocks(r)
            if motifs and BASE<r.number<=BASE+20:
                for i,v in enumerate(motifs.base):
                    data[i] = scatter.STAGE,v
            self.records[r.number] = record
            if r.palettes not in colors:
                colors[r.palettes] = self.put(r.palettes,name+" palette")
            pack_into("<I",palettes,(r.number-BASE)*4,colors[r.palettes])
            for slot,key in data.items():
                resources[key].append((r.number,slot))
        for r in rooms.values():
            require(all(dst==592 or dst in self.records for _,_,dst,*_ in r.exits),
                    "Missing destination")
        if story:
            story.prepare(self,rooms)
        entries = gates.scripts(rooms,self.records,choices)
        pal = self.put(palettes,"palette table")
        # C0:C312 reads the final Y coordinate as a word, then masks
        # off its high byte. Own that lookahead outside the logical end.
        self.index = self.reserve(len(walking.directory(self.records,0))+1)
        index = walking.directory(self.records,self.index&65535)
        self.store(self.index,index+b"\0","map directory")
        # Existing bank 42 proportional glyph classifier. Populate only
        # previously clear bits belonging to these newly placed text cells.
        length = len(gates.table(entries,self.index,self.records,0)[0])
        choices = [s for s in self.free if 0x420000<=s[0]<s[1]<=0x426000 and
                   not any(self.stock[0x414000+(s[0]&65535)//8:0x414000+((s[1]&65535)+7)//8])]
        self.events = pc = walking.reserve(choices,length)
        choices,marks = gates.table(entries,self.index,self.records,pc)
        self.store(pc,choices,"transfer choices")
        start,end = (pc&65535)//8,((pc&65535)+length+7)//8
        bits = plane(marks,0x420000+start*8,(end-start)*8)
        addr = 0x414000+start
        require(not any(self.stock[addr:addr+len(bits)]),"Existing marker bits")
        # Plane edges covering only unmarked bytes are not writes. Leave the
        # two-byte guard outside the first and last nonempty marker.
        if getattr(getattr(story,"vm",None),"fourth",False):
            left = len(bits)-len(bits.lstrip(b"\0"))
            addr += left
            bits = bits[left:].rstrip(b"\0")
            require(bits,"Missing transfer markers")
        self.writes.append((addr,addr+len(bits),"choice marks"))
        self.image[addr:addr+len(bits)] = bits
        # Size the code with dummy addresses. The second link uses actual bank offsets.
        args = dict(Directory=self.index-2*BASE,MapBank=self.index>>16,RoomEnd=walking.LIMIT,
                    Palettes=pal,Origin=0,Vectors=0,FirstEvent=gates.FIRST_EVENT,
                    GateCount=len(entries),Gates=pc,ScriptBank=pc>>16,
                    StopScript=(pc&65535)+16*len(entries))
        if motifs:
            args.update(motifs.install(self))
        if compact:
            args['RowPacking'] = 1
        if story:
            args.update(story.install(self))
        size = len(compile_core(**args)[0])
        vectors = bytearray(16*len(IDS))
        area = max(self.free,key=lambda r:r[1]-r[0])
        origin = area[0]+2
        self.routine = origin
        args.update(Origin=origin&65535,Vectors=(origin&65535)+size)
        code,labels = compile_core(**args)
        require(len(code)==size,"Relocating changed core")
        self.symbols = {k:v+origin for k,v in labels.items()}
        area[0] += size+len(vectors)+4+len(resources)*32+getattr(story,"extra_copy_bytes",0)
        # Preserve one contiguous area for the next story experiment.
        # Leave the room payloads to use the shorter fragments first.
        reserve = getattr(story,"reserve",12288) if motifs else 0
        area[0] += reserve
        require(area[0]<=area[1],"Transfer bank too small")
        bank_limit = area[0]
        routines = bytearray()
        self.copies = []
        self.expanded = {}
        for (target,data),refs in sorted(resources.items(),key=lambda kv:-len(kv[0][1])):
            n,slot = refs[0]
            family = "page" if slot<5 else "plane" if slot<7 else "cells"
            label = f"{n} {family} {slot}"
            cut = dict(page=11,plane=7,cells=3)[family] if split else None
            suffix = b""
            if compact and family=="plane" and len(data)>5:
                packed = strips.encode(data)
                if len(packed)+12<len(data):
                    end = target+len(data)
                    self.expanded[len(self.copies)] = (target,data)
                    data,target = packed,end-len(packed)
                    suffix = strips.tail(target,end,self.symbols['ExpandRows'])
            parts = self.place(data,{n for n,_ in refs},label,cut)
            offset = origin+size+len(vectors)+len(routines)
            body = scatter.program(target,len(data),parts)
            if suffix:
                body = body[:-1]+suffix
            self.copies.append((offset,len(body),target,data,refs))
            routines.extend(body)
            for number,i in refs:
                pack_into("<H",vectors,16*(number-BASE)+i*2,offset&65535)
        stop = origin+len(code)+len(vectors)+len(routines)
        require(stop+2<=bank_limit-reserve,f"Copy programs exceeded reservation by {stop+2-bank_limit+reserve}")
        self.free.append([stop+2,bank_limit])
        self.store(origin,code+vectors+routines,"map reader")
        self.hook(0x3c8a,b'\xa9\xf8',b'\xa5\xb9',"map bank")
        self.hook(0xb083,b'\xb3\xb1',b'\x77\x3c',"room event action")
        require(self.stock[0x1b48:0x1b4c]==bytes.fromhex("22801fff"),"Text clear moved")
        for p,expected,symbol in HOOKS:
            old = bytes.fromhex(expected)
            opcode = 0x5c if symbol=="ColorSet" else 0x22
            patch = bytes([opcode])+pointer(self.symbols[symbol])
            patch += b'\x80\x06\x5c'+pointer(self.symbols['Event'])+b'\xea'*2 if p==0x3c71 else b'\xea'*(len(old)-4)
            self.hook(p,old,patch,symbol)
        if story:
            story.link(self)
        self.raw = self.finish()
        self.vectors = origin+size
        self.audit()
        if motifs:
            audit_motifs(self.raw,self.writes,rooms,motifs.base)

    def audit(self):
        for row,(p,length,target,data,refs) in enumerate(self.copies):
            owners = {n for n,_ in refs}
            permitted = {(a,b) for a,b,_ in self.writes if self.users.get(a)==owners}
            for n,i in refs:
                vector, = unpack_from("<H",self.raw,self.vectors+16*(n-BASE)+2*i)
                require(p==((self.routine&0xff0000)|vector),"Wrong staged copy routine")
            code = self.raw[p:p+length]
            if row in self.expanded:
                addr,raw = self.expanded[row]
                require(code[-9:]==strips.tail(target,addr+len(raw),self.symbols['ExpandRows'])
                        and strips.decode(data)==raw and addr+len(raw)==target+len(data),
                        "Invalid in-place expansion")
                code = code[:-9]+b'\x60'
            scatter.audit(code,target,data,self.raw,permitted)
        require(field_maps.scan(self.stock)==field_maps.scan(self.raw),"Stock map changed")
