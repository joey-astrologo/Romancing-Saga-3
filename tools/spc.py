"""Independent SPC700 control-flow review and assembly of Rev 1's first IPL block."""
from collections import Counter
import json
from pathlib import Path
import re
import subprocess

from .cartridge import require,sha
from .spc700 import decode,TERMINAL

BIAS = 0x62AAC-0x200
# Driver destinations in ARAM. The IPL entry is outside this program.
VECTORS = {0xAA0:24,0x1645:68,0x1709:60,0x1781:16,0x17A1:8,0x17C1:32,0x1E0A:8}
INTERIOR = {0x3DA,0xB5B,0xB9B,0xE1A,0x13E0,0x13EF,0x18D9,0x1901,0x197F,0x1F95}
CODE = ((0x200,0xAA0),(0xAD0,0xEBD),(0xEDB,0x1645),(0x1827,0x1E0A),(0x1E1A,0x1E38),(0x1EE8,0x1FF0))
TABLES = ((0xAA0,0xAD0),(0x1645,0x1827),(0x1E0A,0x1E1A),(0x1E38,0x1E8C))


def program(image):
    return bytes(512)+image[BIAS+512:BIAS+0x1FF0]


def vector(data,p):
    return int.from_bytes(data[p:p+2],"little")


def walk(data):
    # 1DDA pushes 1DE3 before the indirect jump. 1160 similarly pushes 1114.
    todo = [0x200,0x1DE3,0x1114]
    for p,n in VECTORS.items():
        for i in range(n):
            q = vector(data,p+i*2)
            if q or p!=0x1709:
                todo.append(q)
    commands = {}
    while todo:
        p = todo.pop()
        if p in commands:
            continue
        require(any(lo<=p<hi for lo,hi in CODE),f"Unexpected SPC destination {p:04X}")
        c = commands[p] = decode(data,p)
        q = c.target()
        if q is not None and (p,q)!=(0x141E,0xFFC0):
            todo.append(q)
        if c.op not in TERMINAL:
            todo.append(c.end)
    primary = set(commands)-INTERIOR
    require(INTERIOR<=commands.keys(),"Missing alternate SPC readings")
    for lo,hi in CODE:
        p = lo
        while p<hi:
            require(p in primary,f"Unreviewed SPC byte {p:04X}")
            primary.remove(p)
            p = commands[p].end
        require(p==hi,"SPC boundary")
    require(not primary,"Unexpected overlapping SPC command")
    return dict(sorted(commands.items()))


def validate_listing(root, data, commands):
    pending = set(commands)-INTERIOR
    tables = {p for lo,hi in TABLES for p in range(lo,hi)}
    for path in sorted(root.glob("*.lst")):
        source = path.with_suffix(".asm").read_text().splitlines()
        for line in path.read_text().splitlines():
            if line.startswith(";") or not line[:28].strip():
                continue
            n,bank,slot,pc,offset = line[:28].split()
            p = int(pc,16)
            block = bytes.fromhex(line[28:60])
            statement = line[60:].strip()
            op = statement.split()[0].lower()
            require(bank==slot=="0000" and pc==offset and block and
                    source[int(n)-1].strip()==statement and block==data[p:p+len(block)],
                    f"Unexpected SPC listing at {pc}")
            if p in pending:
                cmd = commands[p]
                require(cmd.end==p+len(block) and cmd.template.split()[0]==op,
                        f"Missing SPC mnemonic at {pc}")
                pending.remove(p)
            else:
                emitted = set(range(p,p+len(block)))
                require(emitted<=tables and op in (".db",".dw"), f"Unexpected SPC data at {pc}")
                tables -= emitted
    require(not pending and not tables,"Incomplete SPC listing")


def products(spans):
    mapping = {(s.start-BIAS,s.end-BIAS):s for s in spans if s.kind in ("spc","spc_table")}
    require(set(mapping)==set(CODE+TABLES) and all(
        s.kind==("spc" if k in CODE else "spc_table") for k,s in mapping.items()), "SPC ownership")
    return mapping


def report(spans,data,commands):
    return dict(starts=len(commands), primary=len(commands)-len(INTERIOR),
                opcodes=Counter(c.template.split()[0] for c in commands.values()),
                alternate=[f"{p:04X}" for p in sorted(INTERIOR)],
                products={s.name:sha(data[p:q]) for (p,q),s in products(spans).items()})


def generate(stage,spans,image):
    root = stage/"spc"
    (root/"linkfile").write_text("[objects]\ndriver.o\n")
    subprocess.run(["wla-spc700","-i","-o","driver.o","driver.asm"],cwd=root,check=True)
    subprocess.run(["wlalink","-i","-S","linkfile","driver.bin"],cwd=root,check=True)
    data = (root/"driver.bin").read_bytes()
    reference = program(image)
    commands = walk(reference)
    require(len(data)==65536,"SPC output size")
    validate_listing(root,reference,commands)
    for (p,q),s in products(spans).items():
        require(data[p:q]==reference[p:q],f"SPC link mismatch in {s.name}")
        (stage/(s.name+".bin")).write_bytes(data[p:q])
    (stage/"spc-report.json").write_text(json.dumps(report(spans,data,commands),sort_keys=True,indent=2)+"\n")


def audit(folder,spans,image):
    data = program(image)
    actual = json.loads((folder/"spc-report.json").read_text())
    require(actual==report(spans,data,walk(data)),"SPC receipt mismatch")
    return actual
