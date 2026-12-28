"""Non-dialogue reader tables and call-site-specific substitutions."""
from struct import pack
from tools.cartridge import require
from .archives import plane


# Besides the eight and ten byte character records the message handlers
# test the resume cursor, scratch end and selected pairs of Japanese bytes.
# These are comparisons, never replacement Japanese text.
SCHEMAS={
    "face":"resume mask chars prefix suffix",
    "city":"resume mask chars prefix middle suffix",
    "punctuated":"resume mask chars prefix suffix punctuation",
    "terminal":"resume adjust mask reserved reserved reserved",
    "comma":"resume glyph",
    "shift":"resume adjust mask",
    "offset":"resume adjust mask punctuation",
    "reaction":"chars prefix suffix mask",
    "ferry":"resume end chars prefix middle tail mask",
    "friends":"chars mask prefix middle tail suffix",
    "end":"resume",
}
READERS={
    0x534800:("face",4),0x537100:("city",4),0x542800:("face",24),
    0x542c00:("comma",31),0x542e00:("shift",30),0x556200:("punctuated",18),
    0x556f00:("terminal",9),0x5d1280:("face",8),0x5d3190:("face",9),
    0x5d3480:("offset",9),0x5d8180:("friends",8),0x5dc100:("ferry",6),
    0x5dcc10:("face",3),0x5e42e0:("end",1),0x5e42e2:("face",3),
    0x5ec200:("reaction",8),0x674510:("face",4),0x679190:("face",4),
    0x67a510:("face",14),0x67cbb0:("face",5),0x67e100:("face",6),
    0x67e160:("face",4),0x67e188:("end",1),0x6a2710:("face",4),
    0x6a33e0:("face",2),0x6a36d0:("face",3),0x6a3a00:("face",8),0x6aab00:("face",6),
}


def packet(kind,records,font):
    result=bytearray()
    for record in records:
        for field in SCHEMAS[kind].split():
            value=record.get(field,0)
            if field=="chars":
                require(0<=value<=10,"Source name count")
                value=value+0xd56d if value else 0
            elif field=="reserved":
                require(value==0,"Reserved cursor")
            elif field=="glyph":
                value=font.alphabet.index(value)
            elif field=="mask" and value:
                require(0<value<=65535,"Name offset")
            elif field=="adjust":
                require(-32768<=value<=32767,"Pen shift")
                value&=65535
            result+=pack("<H",value)
    return result


def skill_costs(stock):
    flags=bytearray(256)
    seen=set()
    p=0x3e3800
    for _ in range(16):
        n=stock[p]
        require(n>0 and p+n<0x3e39a5,"Category range")
        for k in stock[p+1:p+1+n]:
            val=stock[0x3e0f0d+14*k]
            if k not in seen and not val&64 and val&31<20:
                flags[k]=1
            seen.add(k)
        p+=n+2
    require(p==0x3e39a6,"Skill list")
    return flags


def status(catalog,names):
    labels=bytearray(84)
    require(len(names)==42,"Final status name count")
    for i,text in enumerate(names):
        labels[2*i:2*i+2]=pack("<H",0xd700+len(labels)-8)
        labels+=bytes(catalog.font.alphabet.index(c) for c in text)+bytes([255])
    yield "FinalNames",0x49d700,labels
    table=bytearray()
    for i in (*range(0xb1e,0xb2c),0xae6,0xae8,0xaea,0xaec,0xaee):
        label=f"{i:03X}"
        pc,data,marks=catalog.compile([],[label])[0][label]
        if i>=0xb1e:
            first=data[marks[0]+2:]
            text=catalog.font.read(first[:first.index(253)])
            size=3+len(text)
            off=119-catalog.font.size(text)
        else:
            size=3
            off=128*((0xaf0-i)//2)
        require(pc>>16==0x62 and marks[-1]+size<len(data) and off>=0,"Status substitution bounds")
        base=pc%65536
        table+=pack("<HHHH",base+len(data),base+marks[0]+size,base+marks[-1]+size,off)
    yield "FinalStatus",0x49d600,table


def render(catalog,source,help_records):
    yield from status(catalog,source["names"])
    yield "SkillCostVisible",0x5dfe00,skill_costs(catalog.engine.stock)
    table=bytearray(256)
    require(len(source["short"])==38,"Short help count")
    for row in help_records:
        k=row["k"]
        table[k]=8 if k in source["short"] else 24
    require(table.count(8)==38 and table.count(24)==107,"Unrecognized help key")
    yield "HelpHeight",0x45662b,bytes(85)+table
    for pos,rows in source["readers"]:
        kind,n=READERS[pos]
        require(len(rows)==n,"Reader count")
        yield f"Substitution_{kind}_{pos:06X}",pos,packet(kind,rows,catalog.font)
    for pos,base,size,marks in source["markers"]:
        yield f"FormerPlane_{pos:06X}",pos,plane(marks,base,8*size)
    for label in ("882","531","48E","84F","850","851"):
        info=catalog.index[label]
        yield "Tail_"+label,info["start"]+info["length"],bytes([36 if label.startswith("8") and label!="882" else 0])
