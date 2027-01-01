"""Link the two opt-in battle changes onto the complete private quest build."""
import json
from pathlib import Path
import re

from english.assembler import assemble
from research import checked, require
from research.c1 import seal
from tools.cartridge import sha

BASE = "262954a121baf39a3a8cd2739b58c4bad25a78b3b1e3ec0f537aa353856b0f80"
START = 0x541210
LIMIT = 0x541a00
BRIDGE = 0x2a9db
SKILL = 0x3e7319


def baseline():
    from research import managed
    from research.maze import allrooms, quest
    from research.maze.field import probe

    ext = allrooms.build(compact=True, story=quest.Chapter(managed.extract()[0]))[-1]
    owners = json.loads((probe.OUT/"manifest.json").read_text())["ledger"]
    require(any((a,b,n,k)==(0x541000,LIMIT,"Reserve_tavern_84c_541000","padding")
                for a,b,n,k,*_ in owners) and all(b+2<=START or a>=LIMIT for a,b,_ in ext.writes),
            "Battle code reserve occupied")
    return ext.raw


def compile_asm(name, **values):
    data, _, symbols = assemble(Path(__file__).with_name(name+".asm"),
                                [s for k,v in values.items() for s in ("-D",f"{k}={v}")])
    return data, {n:int(p,16) for p,n in re.findall(r"^00:([0-9A-Fa-f]+) (\w+)",symbols,re.M)}


def eligibility(raw):
    return [i for i in range(256) if raw[0x3e1d04+i*16]&15 and raw[0x3e1d0a+i*16]!=22]


def apply(raw, edits):
    clone = bytearray(raw)
    end = 0
    for p, (old,new) in sorted(edits.items()):
        require(end<=p and len(new)==len(old)>0 and raw[p:p+len(old)]==old,
                f"Invalid battle edit at {p:06X}")
        end = p+len(new)
        clone[p:end] = new
    return seal(clone)


def link(raw):
    require(sha(raw)==BASE, "Recheck current 8I2 including Twin Spike")
    original = checked("build/rs3.sfc").read_bytes()
    data, s = compile_asm("wormhole")
    n = s["Bridges"]-s["Intercept"]
    require(0x540000+s["Intercept"]==START and s["EndCode"]==s["Bridges"] and
            START+n<0x541600 and 0<len(data)-n<=57 and not any(raw[START:LIMIT]),
            "Battle code extent")
    def call(name):
        return b"\x20"+(0xa9db+s[name]-s["Bridges"]).to_bytes(2,"little")
    edits = {
        0x3e3f76:(b"\x09", b"\x03"),
        SKILL+13:(b"\x01", b"\x02"),
        SKILL+5:(b"\xa4", b"\xbc"),
        START:(bytes(n),data[:n]),
        BRIDGE:(original[BRIDGE:BRIDGE+57],data[n:].ljust(57,b"\xea")),
        0x245d6:(bytes.fromhex("a52009048520"),call("Charge")+b"\xea"*3),
        0x26206:(bytes.fromhex("a9178d000f"),b"\x22"+(0x540000+s["Hold"]).to_bytes(3,"little")+b"\xea"),
        0x26243:(bytes.fromhex("2031bd"),call("Disabled")),
        0x26283:(bytes.fromhex("205266"),call("Present")),
    }
    return apply(raw, edits), {f"{p:06X}":len(new) for p,(_,new) in edits.items()}


def drill(raw, kind, *, first=None):
    """Extra hooks belong exclusively to the three disposable sessions."""
    require(kind in ("spells","physical","delta"),"Unknown drill")
    delta = int(kind=="delta")
    require(first is None or (kind=="spells" and 0<first<9998),"Combined practice marker")
    options = {} if first is None else dict(Combined=1, First=first)
    data, s = compile_asm("drill", **options, Delta=delta, Members=4 if delta else 6,
                          Known=16 if delta else 0, Magic=0 if delta else 64)
    require(s["Stage"]==0x1600 and len(data)<LIMIT-0x541600, "Fixture extent")
    edits = {0x541600:(bytes(len(data)),data)}
    def hook(p,old,name):
        b = bytes.fromhex(old)
        edits[p] = b, (b"\x22"+(0x540000+s[name]).to_bytes(3,"little")).ljust(len(b),b"\xea")
    hook(0x7def, "adbdd6c918", "Stage")
    hook(0x22283, "a2ed1486a2", "Casters")
    hook(0x229cb, "a9108540", "Draw")
    if kind=="physical" or first is not None:
        hook(0x2620b,"2239b8fe","Physical")
    return apply(raw, edits)


def matrix(raw):
    image = drill(raw,"spells")
    code, labels = compile_asm("matrix")
    require(labels["Matrix"]==0x1800 and len(code)<0x200, "Matrix extent")
    # The lab stops at the first menu. Replace the unused C2 bridges
    # here with local calls to LearnCombination and IsCombinationLearned.
    edits = {
        0x541800:(bytes(len(code)),code),
        0x22283:(image[0x22283:0x22287],bytes.fromhex("22001854")),
        BRIDGE:(image[BRIDGE:BRIDGE+8],bytes.fromhex("20d5506b20b9506b")),
    }
    return apply(image,edits), {k:0x540000+labels[k] for k in ("Learned","Observed","Negative")}
