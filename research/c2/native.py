"""Assemble and compare the disposable transaction cartridge with the host."""
from concurrent.futures import ThreadPoolExecutor
from functools import lru_cache
import os
from pathlib import Path
import re
from struct import pack
import tempfile

from english.assembler import assemble
from english.layout import HEADERS
from research.c1 import inputs, read, require, save, sha, reserve, pages, native
from . import HERE, OUT, ROOT, model as m
from .fixtures import cases


def table():
    values = []
    for k in range(256):
        for _ in range(8):
            k = (k>>1) ^ (0xedb88320 if k&1 else 0)
        values.append(k)
    return b"".join(pack("<H",(v>>s)&65535) for s in (0,16) for v in values)


@lru_cache(None)
def program():
    reserve.plan()
    header = read(ROOT/"english/asm/selector.asm").split(".ORG")[0]
    text = "\n".join(read(HERE/(name+".asm")) for name in ("entry","select","validate","plan","write"))
    with tempfile.TemporaryDirectory() as tmp:
        path = Path(tmp)/"transaction.asm"
        path.write_text(header+text)
        code,_,symbols = assemble(path,[])
    labels = {name:0x4d0000+int(p,16) for p,name in
              re.findall(r"^00:([a-fA-F0-9]{4}) (\S+)",symbols,re.M)}
    require(labels["Transaction"]==0x4d1500 and code[:2]==b"\x78\x18","Wrong entry")
    areas = [("harness",0x4d1400,256,"long24"),("transaction",0x4d1500,len(code)-256,"jsl"),
             ("crc",0x4d3c00,1024,"long24"),("request",0x4d4300,14,"long24"),
             ("staging",0x4d4400,m.PAGE,"long24")]
    used = reserve.check(read(reserve.POLICY),
                         [dict(at=hex(p),name=name,size=n,bank="4d",alignment=256,access=kind)
                          for name,p,n,kind in areas])
    return code,labels,used


def cartridge(req,pause=0):
    code,_,_ = program()
    key = req.expected
    command = pack("<6BHIH",req.op,req.dest,req.donor,int(req.confirmed),key.slot,pause,
                   key.generation,key.crc,len(req.body))
    require(len(req.body)<=m.PAGE-m.HEADER and 0<=pause<=len(m.STAGES),"Outside staging")
    parts = {0x4d1400:code,0x4d3c00:table(),0x4d4300:command,0x4d4400:bytes(m.HEADER)+req.body}
    image = native.cart(parts,m.MEDIA,0x4d1400,-1)
    undo = bytearray(image)
    source = inputs()[1]
    for p,part in parts.items():
        require(undo[p:p+len(part)]==part,"Trial part misplaced")
        undo[p:p+len(part)] = source[p:p+len(part)]
    for h in HEADERS:
        for p,n in ((h-0xb0,4),(h+40,1),(h+44,4)):
            undo[p:p+n] = source[p:p+n]
    require(undo==source,"Outside disposable cart")
    return image


def inspect(ram,seed,result,stage,returned=True):
    require(len(ram)>=8194 and (not returned or ram[8192:8194]==b"\xa5\xc2"),"Missing return")
    require(tuple(ram[14:16])==(result,stage),f"Expected {result}/{stage}, got {ram[14:16].hex()}")
    slots = m.scan(seed)
    for i,s in enumerate(slots):
        row = bytes([s.state])+bytes(15)
        if s.page:
            k,link = s.page.key,s.page.link
            row = pack("<BBHIBHIB",s.state,0x60+16*s.side,k.generation,k.crc,
                       link.slot,link.generation,link.crc,int(bool(s.prior)))
        got = ram[48+16*i:64+16*i]
        require(row==got,f"Slot {i}: expected {row.hex()}, got {got.hex()}")
    try:
        locked = m.locks(slots)
    except ValueError:
        require(ram[26],"Missing freeze")
    else:
        require(not ram[26] and ram[29:32]==bytes(i in locked for i in m.SLOTS),"Wrong locks")
    require(ram[202:256]==b"\xcc"*54,"DP overrun")


def execution(driver,req,seed,accept):
    label,core,mode = driver
    require(len(seed)==m.MEDIA and not label.endswith("-auto"),"Unsupported input or mapping")
    writing = accept and req.op!=m.READ
    expected = m.prepare(seed,req).apply(seed) if writing else seed
    image = cartridge(req)
    info,files = pages.boot(core,mode,image,seed)
    if mode in ("native","files"):
        result = next(iter(files.values()))
        require(result==expected,"Wrong persistent file")
    else:
        result = files["boot.srm"]
        for phase in ("boot","reset"):
            first = phase=="boot"
            inspect(files[phase],seed if first else expected,
                    m.OK if accept and (first or not writing) else m.REFUSED,
                    len(m.STAGES) if first and writing else 0)
            require(files[phase+".srm"]==expected,"Wrong SRAM on "+phase)
    return result,dict(cart=sha(image),input=sha(seed),output=sha(result),info=info)


def snes():
    return "sfc",Path(os.environ["SFC_CORE"]).resolve(),"auto"


def check(case):
    try:
        _,report = execution(snes(),case.request,case.media,case.accept)
    except Exception as error:
        raise ValueError(case.name) from error
    return case.name,dict(report,accepted=case.accept)


def main():
    code,labels,used = program()
    with ThreadPoolExecutor(5) as pool:
        matrix = dict(pool.map(check,cases()))
    save(OUT/"native.json",dict(matrix=matrix,code=sha(code),size=len(code),labels=labels,
                                areas=used,crc=sha(table()),sfc=sha(snes()[1].read_bytes())))
    print("PASS native boot and reset",len(matrix),"cases,",len(code),"code bytes with test entry")


if __name__=="__main__":
    main()
