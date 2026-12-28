"""Isolated A/B test of the renderer move on the reference cartridge.

This command is a diagnostic only. The production linker never imports it.
"""
import sqlite3
from contextlib import closing
from struct import pack_into

from tools.build import toolchain
from tools.cartridge import require, sha, SIZE
from english import names
from english.assembler import compile_unit
from english.build import ROOT, OUT, shared
from english.catalog import Catalog
from english.layout import HEADERS, physical, validate
from english.pilot import reference
from .history import REFERENCE, emit


def check():
    stock=shared()
    cart=reference()
    catalog=Catalog(stock)
    tools=toolchain()
    def assemble(name,**defines):
        flags=[part for key,value in defines.items() for part in ("-D",f"{key}={value}")]
        return compile_unit(ROOT/"english/asm"/(name+".asm"),flags,tools,OUT/"objects")[0]
    with closing(sqlite3.connect((REFERENCE/"work/rs3.sqlite").as_uri()+"?mode=ro",uri=True)) as db:
        message,=db.execute("select en from strings where category='system' and id=341").fetchone()
    line=message.splitlines()[1]
    table=names.columns(cart)
    emit(OUT/"skill-refs.json",dict(text=line,columns=table))
    def pieces(pool):
        return {name:(p,d) for name,p,d in names.fragments(catalog.font,line,table,pool,assemble)}
    old=pieces(names.LEGACY)
    new=pieces(names.POOL)
    require(old.keys()==new.keys(),"Changed module set")
    target=bytearray(cart)
    for name,(pos,data) in old.items():
        require(cart[pos:pos+len(data)]==data,f"Legacy discrepancy {name} at {pos:06X}")
    for a in (0,SIZE):
        target[a+names.LEGACY:a+names.END]=stock[names.LEGACY:names.END]
    writes=[]
    for name,(pos,data) in new.items():
        if pos!=old[name][0]:
            require(cart[pos:pos+len(data)]==stock[pos:pos+len(data)]==bytes([255])*len(data),
                    "Birch reserve is occupied")
        writes.append([pos,pos+len(data),name])
        target[pos:pos+len(data)]=data
    for (a,b,k),(c,d,t) in zip(sorted(writes),sorted(writes)[1:]):
        require(b<=c,f"Crossed allocations {k} {t}")
    for label,(pc,data,marks) in catalog.compile([],["846","401"])[0].items():
        p=physical(pc)
        require(cart[p:p+len(data)]==data,"Pilot differs")
        target[p:p+len(data)]=data
    for p,data in ((0x2dd000,catalog.font.masks),(0x3a5a80,catalog.font.widths),
                   (0x3a58e0,assemble("selector",AlignMiss=1))):
        require(cart[p:p+len(data)]==data,"Renderer installation")
        target[p:p+len(data)]=data
    checksum=sum(target)&65535
    for p in HEADERS:
        pack_into("<HH",target,p+44,checksum^65535,checksum)
    validate(target,stock)
    require(target[0x686f3:0x6a4f3]==stock[0x686f3:0x6a4f3],"Audio changed")
    folder=OUT/"relocation"
    folder.mkdir(exist_ok=True,parents=True)
    (folder/"rs3.sfc").write_bytes(target)
    emit(folder/"diagnostic.json",dict(sha256=sha(target),writes=sorted(writes)))
    print("Diagnostic",sha(target),len(writes),"sections")


if __name__=="__main__":
    check()
