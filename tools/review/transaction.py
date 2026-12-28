"""Reversible private edits against a verified image. All coordinates are file offsets."""
from dataclasses import dataclass
import struct

from ..cartridge import BANK, SIZE, bus, require, sha, verify
from ..edit import CHECK
from ..resources import text
from ..resources.packing import word
from ..resources.replicas import COPIES


@dataclass(frozen=True)
class Trial:
    cart: bytes
    edits: tuple
    receipt: dict


def reverse(cart,changes):
    restored = bytearray(cart)
    for p,a,b in changes:
        require(restored[p]==b,"Stale edit input")
        restored[p]=a
    return bytes(restored)


def patch(image, changes):
    """Accept only unique changes, outside header, resource copies and their sources."""
    require(len(image)==SIZE and changes,"Missing edit or wrong image size")
    cart = bytearray(image)
    delta = 0
    for p,a,b in changes:
        require(type(p) is int and 0<=p<SIZE and type(a) is int and type(b) is int and
                image[p]==cart[p]==a!=b and 0<=b<256,"Invalid or repeated change")
        require(not 0xFFB0<=p<0x10000 and all(not (i<=p<i+n or j<=p<j+n) for i,j,n in COPIES),
                f"Header or replica dependency at {bus(p)}")
        cart[p]=b
        delta += b-a
    old, = struct.unpack_from("<H",image,CHECK+2)
    value = (old+delta)&65535
    struct.pack_into("<HH",cart,CHECK,value^65535,value)
    require(sum(cart)&65535==value,"Bad variant checksum")
    edits = tuple(sorted([*changes,*[(i,image[i],cart[i]) for i in range(CHECK,CHECK+4) if image[i]!=cart[i]]]))
    # Applying just the listed inverse patch must recover all four MiB.
    require(reverse(cart,edits)==image,"Incomplete rollback")
    return Trial(bytes(cart),edits,dict(variant=sha(cart),restored=sha(image),checksum=value,
                                       diff={bus(p):[a,b] for p,a,b in edits}))


def fixed(image,u,fields,offset,mask):
    verify(image)
    data = u.pack(fields)
    require(image[u.start:u.end]==u.pack(u.fields) and u.start//BANK==(u.end-1)//BANK,
            "Stale or split record")
    p = u.start+offset
    require(0<=offset<len(data) and 0<(image[p]^data[offset])<=255 and
            not (image[p]^data[offset])&~mask,"No change or bit spill")
    trial = patch(image,[(p,image[p],data[offset])])
    require(trial.cart[u.start:u.end]==data,"Unexpected encoding changes outside the field")
    return trial


def pair(units, labels):
    """Two unadorned menu strings sharing the same bounded FD allocation."""
    require(len(units)==len(labels)==2,"Expected adjacent labels")
    a,b = units
    require(a.family==b.family=="MenuStrings" and a.slot+1==b.slot and a.end==b.start and
            text.FD+0xFA08<=a.start<b.end<=text.FD+0xFD46,"Menu placement")
    blobs = []
    for u,label in zip(units,labels):
        tokens = u.fields["tokens"]
        require(len(tokens)==1 and type(tokens[0]) is type(label) is str and
                0<len(label)==len(tokens[0]),"Menu display width")
        blobs.append(u.encode(dict(tokens=[label])))
    require(sum(map(len,blobs))==b.end-a.start,"Unbalanced pool capacity")
    start = a.start+len(blobs[0])
    require(abs(start-b.start)==1,"Expected a one-byte boundary shift")
    return start,b"".join(blobs)


def relocate(image,units,labels):
    verify(image)
    a,b = units
    start,blob = pair(units,labels)
    base = text.FD+0xFA08
    addr = text.FD+0xF976+b.slot*2
    require(struct.unpack_from("<3H",image,addr-2)==tuple(p-base for p in (a.start,b.start,b.end))
            and all(image[u.start:u.end]==u.pack(u.fields) for u in units),"Stale menu directory")
    trial = patch(image,[(p+i,image[p+i],v) for p,data in ((addr,word(start-base)),(a.start,blob))
                         for i,v in enumerate(data) if image[p+i]!=v])
    # Re-follow every offset and require an identical record outside this pair and its directory.
    before,after = [list(text.pools(cart)) for cart in (image,trial.cart)]
    require(len(before)==len(after),"Pool population changed")
    moved = {}
    for u,v in zip(before,after):
        require(u.key==v.key and u.readers==v.readers and
                v.pack(v.fields)==trial.cart[v.start:v.end],"Pool decode or repack")
        if v.key in (a.key,b.key):
            require(v.fields==dict(tokens=[labels[v.slot-a.slot]]),"Menu text failed to round-trip")
            moved[v.key]=[bus(v.start),v.end-v.start]
        elif v.family!="MenuStringsIndex":
            require((u.start,u.end,u.fields)==(v.start,v.end,v.fields),"Adjacent record moved")
    require(len(moved)==2 and moved[b.key][0]==bus(start),"Missing relocated record")
    trial.receipt.update(directory=bus(addr),moved=moved,original=bus(b.start))
    return trial
