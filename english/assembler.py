"""Compile one independent 65816 module with WLA-DX and index the linked listing."""
from pathlib import Path
import re
import subprocess
import tempfile

from tools.cartridge import require, sha
from .build import OUT, encoded, read


def command(source,flags):
    require(Path(source).name==source and re.fullmatch(r"[a-zA-Z0-9_]+\.asm",source),"Unsafe source")
    require(len(flags)%2==0 and all(arg=="-D" if i%2==0 else
            re.fullmatch(r"[A-Za-z0-9_]+=[a-zA-Z0-9_$+-]+",arg) for i,arg in enumerate(flags)),
            f"Unexpected definitions {flags!r}")
    return ["wla-65816","-i",*flags,"-o","unit.o",source]


def assemble(source,flags):
    cmd=command(source.name,flags)
    with tempfile.TemporaryDirectory() as tmp:
        path=Path(tmp)
        file=path/source.name
        file.write_bytes(source.read_bytes())
        (path/"link").write_text("[objects]\nunit.o\n")
        for args in (cmd,["wlalink","-b","-i","-S","link","unit.bin"]):
            p=subprocess.run(args,cwd=path,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
            require(p.returncode==0,source.name+" "+p.stdout.decode(errors="replace")[-600:])
        data=(path/"unit.bin").read_bytes()
        listing=file.with_suffix(".lst").read_text(encoding="latin1")
        symbols=(path/"unit.sym").read_text()
        return data,listing,symbols


def compile_unit(source,flags,tools,cache=None):
    key=sha(encoded([sha(source.read_bytes()),source.name,flags,tools,sha(Path(__file__).read_bytes())]))
    if cache is not None:
        folder=cache/key
        if (folder/"receipt.json").exists():
            meta=read(folder/"receipt.json")
            payload=(folder/"code.bin").read_bytes()
            require(meta["sha256"]==sha(payload) and meta["key"]==key,"Damaged WLA cache")
            return payload,meta
    payload,listing,symbols=assemble(source,flags)
    labels=re.findall(r"^00:([a-fA-F0-9]{4}) (\S+)",symbols,re.M)
    lines=[]
    for row in listing.splitlines():
        tokens=row[:64].split()
        if len(tokens)>=7 and tokens[0].isdigit() and len(tokens[5])==4:
            lines.append((int(tokens[5],16),int(tokens[0]),len(tokens)-6))
    require(lines, "Empty assembler listing "+source.name)
    meta=dict(source=source.name,flags=flags,sha256=sha(payload),key=key,labels=labels,
              lines=lines,origin=min(p for p,i,n in lines))
    if cache is not None:
        folder.mkdir(exist_ok=True,parents=True)
        (folder/"code.bin").write_bytes(payload)
        (folder/"receipt.json").write_bytes(encoded(meta))
    return payload,meta
