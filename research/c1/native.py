"""Disposable ExHiROM WLA programs. No production entry points."""
import os
from pathlib import Path
import subprocess
import tempfile

from english.assembler import assemble
from english.layout import HEADERS
from tools import mesen as profiles
from . import ROOT, read, require, seal, variant

START = """sei
clc
xce
rep #$30
ldx.w #$1fff
txs
cld
sep #$20
stz.w $4200
lda.b #$80
sta.w $2100
rep #$30
"""
STOP = """rep #$30
lda.w #$5ac1
sta.l $7e1ff0
Stop:
bra Stop
"""


def code(origin,text):
    header = read(ROOT/"english/asm/selector.asm").split(".ORG")[0]
    with tempfile.TemporaryDirectory() as tmp:
        path = Path(tmp)/"probe.asm"
        path.write_text(header+f".ORG ${origin:04x}\n"+text+"\n")
        data = assemble(path,[])[0]
    require(0<len(data)<=65536-origin,"Probe crosses bank")
    return data


def cart(parts,size=8192,entry=0xc08000,index=3):
    image = bytearray(variant(index))
    require(size in (8192,16384,32768), "Unsupported SRAM")
    for h in HEADERS:
        require(image[h+37:h+41]==bytes([0x35,2,13,3]) and
                image[h+76:h+78]==bytes([0,255]),"Unexpected header")
        image[h+40] = size.bit_length()-11
        parts = {**parts,h-0xb0:bytes([0x5c])+entry.to_bytes(3,"little")}
    end = 0
    for p,data in sorted(parts.items()):
        require(end<=p<p+len(data)<=len(image), "Overlapping harness")
        image[p:p+len(data)] = data
        end = p+len(data)
    return seal(image)


def environment(p):
    env = dict.fromkeys(("HOME","TMPDIR","XDG_CONFIG_HOME","XDG_DATA_HOME","XDG_CACHE_HOME"),str(p))
    return dict(env,PATH=os.defpath)


def mesen():
    return Path(os.getenv("MESEN_BIN") or "/Applications/Mesen.app/Contents/MacOS/Mesen").resolve()


def run(p,script):
    (p/"probe.lua").write_text(script)
    proc = subprocess.run([mesen(),"--testrunner","--timeout=30",p/"game.sfc",p/"probe.lua"],
                          env=profiles.environment(p,TMPDIR=str(p)),cwd=p,capture_output=True,timeout=45)
    require(proc.returncode==0, (proc.stdout+proc.stderr)[-640:].decode(errors="replace"))
