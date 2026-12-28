"""Source format for the English field VM. Addresses are bus addresses."""
from collections import Counter
import struct

from tools.cartridge import ledger, require
from tools.events import event_rebuild, sfc, symbolic, windows
from .build import ROOT
from .layout import BANK, extent, physical, pointer


def directory(entries):
    index=bytearray(3072*5)
    seen=set()
    for event,start,stop in entries:
        require(0<=event<3072 and event not in seen, "Invalid or duplicate selector")
        seen.add(event)
        pos=physical(start)
        extent(pos,stop-start)
        pc=pointer(pos)
        require(int.from_bytes(pc,"little")==start and pc[2]!=0, "Noncanonical script address")
        index[event*5:event*5+5]=pc+struct.pack("<H",stop%BANK)
    return bytes(index)


class Engine:
    def __init__(self,stock,font):
        self.font=font
        self.stock=stock
        self.names,self.actions=symbolic.dictionary(stock,ledger(ROOT/"analysis/ownership.json"))
        self.forms={**windows.FORMS,**event_rebuild.supplemental(stock),0x30:"",0x46:"",0x4f43:"B"}
        self.bounds={n:(a,b) for n,_,a,b in sfc.event_ranges(stock)}

    def command(self,code):
        return f"{code:02X}.{self.names[code]}"

    def control(self,row,event,pc):
        op,*args=row
        if op=="event":
            return struct.pack(">H",symbolic.resolve(args[0]))
        if op=="native":
            code=args[0]
            require(windows.Op(0,code).glyph,"Invalid native glyph")
            return code.to_bytes(1 if code<=255 else 2,"big")
        if op=="skip_byte":
            return bytes([78,1,args[0]])
        if op=="skip_source":
            n,at=args
            lo,hi=self.bounds[event]
            require(1<n<=255 and (event==0x505 and at==physical(pc)+2-0x400000 or
                                  event==0xb59 and lo<=at<at+n<=hi),"Unrecognized preserved island")
            return bytes([78,n])+self.stock[at:at+n]
        code=int(op.split(".")[0],16)
        require(op==self.command(code), "Handler disagrees with stock")
        prefix=code.to_bytes(1 if code<256 else 2,"big")
        if code==0x17:
            sub,action=args
            require(0<=sub<len(self.actions) and self.actions[sub]==action,"Bad subcommand")
            return prefix+bytes([sub])
        if code in (0x14,0x18,0x1f,0x4f43):
            return prefix+struct.pack(self.forms[code],*args)
        if code==0x4f5c:
            require(not args or len(args)==3 and args[0]<8,"Speaker operands")
            return prefix+bytes(args)
        if not args:
            require(not self.forms[code],"Missing fields")
            return prefix
        fields,=args
        if code==0x48:
            require(fields["values"],"Empty scratch write")
            return windows.Op(pc,code,tuple(symbolic.arguments(code,fields))).encode()
        return prefix+struct.pack(self.forms[code],*symbolic.arguments(code,fields))

    def compile(self,entry):
        """Fixed bounds protect caller offsets. Validate controls and marker positions separately."""
        event=symbolic.resolve(entry["id"])
        start=entry["start"]
        out=bytearray()
        marks=[]
        counts=Counter()
        for offset,kind,*args in entry["body"]:
            require(len(out)==offset,f"Moved {event:03X}+{offset:04X} to +{len(out):04X}")
            counts[kind]+=1
            if kind=="line":
                n,text=args
                cells=self.font.cells(text,n)
            elif kind=="cell":
                shift,text=args
                require(0<=shift<16 and (text or event in (0x846,0x849,0x84a)),"Invalid isolated cell")
                cells=[bytes([80+shift])+self.font.encode(text)]
            elif kind=="template":
                n,slot,text=args
                cells=self.font.live(text,slot,n)
            else:
                out.extend(self.control([kind,*args],event,start+offset))
                continue
            for cell in cells:
                marks.append(len(out))
                out.extend(cell)
        require(len(out)==entry["length"], "Wrong event extent")
        extent(physical(start),len(out))
        return bytes(out),marks,counts
