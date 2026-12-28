"""Pre-expansion event views retained for absolute references and historical comparison.

The live directory wins. 4B3 still lives in bank 42, while its old shadow,
like all other old views, keeps the spelling from the Rowan source.
"""
from tools.cartridge import require
from tools.events.symbolic import resolve

ORIGINAL={0x42:0xe1,0x43:0xef,0x44:0xed}


def plane(marks,start,size):
    require(size%8==0,"Unaligned marker plane")
    data=bytearray(size//8)
    for p in marks:
        if start<=p<start+size:
            i,bit=divmod(p-start,8)
            data[i]|=1<<bit
    return bytes(data)


def compile_views(catalog,archive):
    all_marks=set(archive["overflow"])
    prior=set()
    for entry in archive["entries"]:
        event=resolve(entry["id"])
        data,offsets,_=catalog.engine.compile(entry)
        p=entry["start"]
        origin=ORIGINAL[p>>16]*65536+p%65536
        require(event not in prior and catalog.index[f"{event:03X}"]["mode"]=="selector","Missing successor")
        prior.add(event)
        all_marks.update(origin+i for i in offsets)
        if event!=0x4b3:
            yield f"Prior_{event:03X}",p,data
        yield f"PriorShadow_{event:03X}",origin-0x800000,data
    require(len(prior)==46 and len(all_marks)==1773,"Prior views incomplete")
    regular=b"".join(plane(all_marks,p,8192) for p in (0xe16000,0xed6000,0xef6000))
    extra=b"".join(plane(all_marks,p,n) for p,n in ((0xe1aa00,1536),(0xed5c00,1024),(0xef8800,1536)))
    yield "CampOverflow",0x215a00,extra
    yield "CampMarkersShadow",0x6df000,regular
    yield "CampMarkers",0x2df000,bytes(1024)+regular[1024:]
    # Marjoram's 40D replacement invalidated six cells in the previous view.
    disused={0xe1716a,0xe1716e,0xe17173,0xe17178,0xe1717d,0xe17183}
    require(disused<=all_marks,"Unexpected prior cells")
    e1=plane(all_marks-disused,0xe16000,8192)
    yield "CampMarkersBefore4B3",0x414c00,e1[:0x3d9]
    yield "CampMarkersAfter4B3",0x414fe5,e1[0x3e5:]


def preview(catalog,archive,source):
    """Prior compact index in the shadow of ED, including 84A's older end."""
    from bisect import bisect_left
    from struct import pack
    routed={}
    for entry in archive["entries"]:
        p=entry["start"]
        pc=ORIGINAL[p>>16]<<16|p%65536
        routed[resolve(entry["id"])]=(pc,entry["length"])
    overflow=set()
    for entry in source["extra"]:
        event=resolve(entry["id"])
        pc=entry["start"]
        data,marks,_=catalog.engine.compile(entry)
        routed[event]=(pc,len(data))
        if event==0x84a:
            yield "PriorInvitation",pc-0x800000,data
        else:
            overflow.update(pc+i for i in marks)
            yield f"PriorCamp_{event:03X}",pc-0xc00000,data
    require(overflow==set(archive["overflow"]),"Camp overflow bits")
    for event in (0x401,0x846,0x849):
        record=catalog.index[f"{event:03X}"]
        routed[event]=(record["start"],record["length"])
    ids=sorted(routed)
    require(len(ids)==56,"Prior directory length")
    yield "PriorDirectory",0x6dfc00,b"".join(pack("<HHBH",i,pc%65536,pc>>16,pc%65536+n)
                                            for i,(pc,n) in sorted(routed.items()))
    yield "PriorLookup",0x6dfe78,bytes(min(bisect_left(ids,n),55)for n in range(0,3072,8))
    for index,addr in enumerate((0x2dc7e0,0x6dc7e0)):
        table=bytearray()
        for slot,resume,cell in zip((25,9,8,0),source["resume"][index],(3,7,18,22)):
            pos=0x3d1dc0+10*slot if slot else 0x3d1480
            require(0xe400<=resume<0xe93d,"Bad name return")
            table+=pack("<H4sH",resume,catalog.engine.stock[pos:pos+4],cell)
        yield f"TavernNames_{index}",addr,table
