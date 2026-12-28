"""Five FD skill and spell lookup tables and shared 8x14 column artwork."""
from struct import pack

from tools.cartridge import require, SIZE
from .interface import compose
from .layout import pointer
from .names import SKILLS, LEGACY, END

EARLY={15,17,30,56,110,191}


def fields(menu):
    result={}
    for skill,entries in menu["techniques"].items():
        if int(skill) in EARLY:
            continue
        for native,count,text in entries:
            require(result.setdefault(native,(count,text))==(count,text),"Conflicting skill alias")
    require(len(result)==456,"Packed skills")
    return result


def columns(font,text,count):
    pixels,width=compose(font,text)
    require(width<=16*count and all(1<=y<=14 for x,y in pixels),"Skill extent")
    raw=[bytearray(14) for i in range((width+5)//8)]
    for x,y in pixels:
        raw[(x-1)//8][y-1]|=128>>((x-1)%8)
    return raw


def compile_labels(font,menu,index):
    records=fields(menu)
    pool={}
    def add(pos,data,kind):
        require(0<=pos<pos+len(data)<=SIZE and pos//65536==(pos+len(data)-1)//65536,"Skill address")
        for p,v in enumerate(data,pos):
            require(pool.setdefault(p,(kind,v))==(kind,v),f"Repack shared skill strip {p:06X}")
    sites={a+8*i for a,n in SKILLS for i in range(n)}
    for site,native,addr,height,refs in index:
        require(site in sites and native in records,"Skill ID")
        sites.remove(site)
        count,text=records.pop(native)
        blocks=columns(font,text,count)
        require(len(blocks)==len(refs) and 11<=height<=14 and
                all(not any(b[height:]) for b in blocks),"Skill dimensions")
        add(site,pack("<HB",native,count),"SkillRecords")
        if not LEGACY<=addr<END:  # These eight lists are linked at EF by names.py.
            add(site+3,pointer(addr),"SkillRecords")
            add(addr,b''.join(pointer(p) for p in refs),"SkillPointers")
        add(site+6,bytes([len(refs),height]),"SkillRecords")
        for p,block in zip(refs,blocks):
            add(p,block,"SkillColumns")
    require(not sites and not records,"Incomplete skills")
    data=bytearray()
    for p,(kind,v) in sorted(pool.items()):
        if data and (p!=start+len(data) or kind!=previous or not p%65536):
            yield f"{previous}_{start:06X}",start,bytes(data)
            data.clear()
        if not data:
            start,previous=p,kind
        data.append(v)
    yield f"{previous}_{start:06X}",start,bytes(data)
