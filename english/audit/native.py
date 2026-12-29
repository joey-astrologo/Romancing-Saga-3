"""Explain which original assembly sources and variants supply the current link."""
from collections import defaultdict
import json

from tools.build import toolchain
from tools.cartridge import require, sha
from english.build import ROOT, OUT as BUILD
from english.native import MODULES, original
from .history import OUT, REFERENCE, read, emit

# The historical compilation is pinned in modules.rebuild. These
# sources gained conditional addresses. Require the original branch of
# each to regenerate *all* the original bytes including unplaced ranges.
ADAPTED={"action_birch.asm","action_linden.asm","camp_willow.asm",
         "inventory.asm","wallet_english.asm","hemlock_categories.asm"}


def recipe(plan):
    from english.assembler import compile_unit
    tools=toolchain()
    units=read(OUT/"modules.json")
    used=defaultdict(list)
    for a,b,k,offset in plan["code"]:
        used[k].append([a,offset,b-a])
    rows=[]
    for k,spans in sorted(used.items(),key=lambda t:(units[t[0]]["source"],t[0])):
        info=units[k]
        source=info["source"]
        if source in ADAPTED:
            code,meta=compile_unit(MODULES/source,info["flags"],tools,BUILD/"objects")
            require(sha(code)==k and meta["origin"]==info["origin"],source+" legacy link")
        else:
            require((MODULES/source).read_bytes()==(REFERENCE/"asm"/source).read_bytes(),source)
        rows.append(dict(file=source,origin=info["origin"],define=info["flags"][1::2],
                         size=(OUT/"assembly"/info["key"]/"code.bin").stat().st_size,
                         placements=spans))
    return rows


def audit():
    plan=read(OUT/"plan.json")
    cart=(BUILD/"relocation/rs3.sfc").read_bytes()
    rows=recipe(plan)
    data="[\n"+",\n".join("  "+json.dumps(row,separators=(",",":")) for row in rows)+"\n]\n"
    output=OUT/"modules-plan.json"
    output.write_text(data)
    for label,pc,part,_,_ in original(rows,toolchain()):
        require(part==cart[pc:pc+len(part)],label+" fragment")
    print("Rebuilt",len(rows),"variants",len(plan["code"]),"placements",sha(data.encode()))


if __name__=="__main__":
    audit()
