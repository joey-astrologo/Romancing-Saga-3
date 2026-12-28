"""Recover the old marker convention and script boundaries before ExHiROM."""
import json
from pathlib import Path
import sys

from tools import rowan_build, rowan_expansion

trial=rowan_build.build()
cart,spans,moving=rowan_expansion.relocate(trial)
rows=[]
for event,a,b in sorted(trial[4]):
    if event not in spans:
        continue
    raw=bytes.fromhex(trial[3][f"{event:03X}"]["copy"])
    assert raw==trial[1][a:b]
    pc={0x21:0x42,0x2f:0x43,0x2d:0x44}[a>>16]*65536+a%65536
    assert raw==cart[pc:pc+len(raw)]
    marks=sorted(m-0xc00001-a for m in moving if a+0xc00000<m<=b+0xc00000)
    rows.append([event,pc,raw.hex(),marks])
assert sum(len(row[3]) for row in rows)==len(moving)
(Path(sys.argv[1])/"rowan.json").write_text(json.dumps(dict(rows=rows,markers=sorted(trial[5])))+"\n")
print("Rowan",len(rows),len(moving))
