"""Entry overrides in original scripts and direction tables of native readers."""
from struct import pack
from tools.cartridge import require
from .layout import physical

VOICE=(0x3b1c57,0x3b1ee0,0x3b1f58,0x3b3407,0x3b68e2,0x3c3106,0x3c3238,0x3c55b4)
ZWEIG=((0x3b9757,0x3b9765),(0x3b976d,0x3b9797),(0x3b9858,0x3b9870),
       (0x3b987b,0x3b9894),(0x3b98a5,0x3b98b2),(0x3b98bf,0x3b9931))


def redirects(catalog,preview,source):
    def extent(event):
        row=catalog.index[f"{event:03X}"]
        start=row["start"]
        return start,start+row["length"]
    def forward(where,key):
        p,end=extent(key)
        require(p>>16==(0x61 if key==0x977 else 0x46) and end>p,"Indirect event bank")
        return f"Call_{where:06X}",where,pack(">H",key)
    for i,(start,call) in enumerate(ZWEIG):
        yield f"Zweig_{i}",start,bytes([0x4e,call-start-2])
        yield forward(call,0x7ac+i+(i>=2))
    for j,p in enumerate((0x3c9d2d,0x3ca171)):
        yield forward(p,0x970+j)
        yield f"SmithSkip_{j}",p+19,forward(p+19,0x972)[2]+bytes((0x4e,3))
    yield forward(0x3c3282,0x977)
    for site in VOICE:
        yield f"Speaker_{site:06X}",site,bytes([0x4f,0x5c])
    guard=bytearray()
    for hook,last,i,offset in source["gates"]:
        lo,hi=extent(i)
        require(lo>>16==0x4d and lo+offset<hi and 0<=offset<hook<last,"Hibiscus gate")
        guard+=pack("<5HBB",hook+1,last,i,lo%65536+offset,hi%65536,*((1,1)if i<=0x90d else (2,3)))
        yield f"NativeGate_{i:03X}",0x3c0000+hook,bytes([0x4f,0x5c])
    require(len(guard)==84,"Native gates")
    yield "HibiscusGuards",0x6b0980,guard
    speakers=bytearray()
    for event,offset in source["voices"]:
        lo,hi=extent(event)
        require(lo>>16==0x4f and lo<lo+offset<hi,"Taftan call")
        speakers+=pack("<HHH",lo%65536+offset,hi%65536,event)
    require(len(speakers)==54,"Taftan voices")
    yield "TaftanSpeakers",0x6b0f80,speakers
    records=bytearray()
    for key in (0x970,0x971,0x973,0x974,0x975,0x976):
        a,b=extent(key)
        require(a>>16==0x46 and b>a+1,"Smith selector")
        records+=pack("<HH",a%65536+1,b%65536)
    yield "SmithLabels",0x6bcf00,records
    for record in preview["extra"]:
        if record["id"].upper().endswith("84A"):
            buf,_,_=catalog.engine.compile(record)
            yield "InvitationTail",0x3ce937,buf[-6:]
    for p,first,rows in source["continuations"]:
        buf=bytearray((0x4e,1,0xe8)) if first else bytearray()
        for shift,text in rows:
            require(0<=shift<16 and text,"Suffix cell")
            buf+=bytes([80+shift])+catalog.font.encode(text)
        yield f"CampSuffix_{p:06X}",p,buf+bytes([0x24])


def bindings(stock,catalog,source):
    def limit(event):
        r=catalog.index[f"{event:03X}"]
        return (r["start"]+r["length"])%65536
    table=bytearray()
    for start,end,atlas in source["friends"]:
        require(start<end and atlas%128==0,"Myules friend")
        table+=pack("<3H",start,end,atlas)
    yield "MyulesFriends",0x5d81e0,table
    kitchen=bytearray(pack("<H",limit(0x84b)))
    for ptr,slot in ((0x841c,3),(0x86de,0)):
        start=0x3d1480+8*slot
        kitchen+=pack("<H",ptr)+stock[start:start+4]
    yield "KitchenFaces",0x5d6100,kitchen
    castle=bytearray(pack("<H",limit(0x4e0)))
    for pc,face,jp in source["castle"]:
        require(pc<limit(0x4e0) and 0<=jp<len(stock)-6,"Castle name")
        castle+=pack("<HH",pc,face)+stock[jp:jp+4]+stock[jp+3:jp+5]
    yield "CastleNames",0x5d54d0,castle
    for addr,key,n in ((0x5d1d30,"Pidona",6),(0x6b05c0,"Workshop",12),
                       (0x5d3180,"Sinon",4),(0x5d7b10,"Sisters",2),(0x5dcc00,"Kitchen",4),
                       (0x679180,"Travel",4),(0x6a2700,"Julian",3),(0x6a36c0,"SistersTravel",2),
                       (0x6aaa30,"Audience",2),(0x674500,"Khalid",2)):
        yield key+"Cursors",addr,pack(f"<{n}H",*source["cursors"][key])
    yield "BattleSpeakerKeys",0x6d5100,pack("<6H",0x154c,0x544,0x5200,0x155b,0x545,0x52e0)
