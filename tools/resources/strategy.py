"""Army interpreter programs in EF. Branch and call destinations are bank offsets."""
from functools import partial
from pathlib import Path
import re

from ..cartridge import require
from .archive import Unit
from .packing import Reader
from .records import decode, encode

# Width comes from the handlers' Y increments including skip paths.
# A leading * denotes a word and @ a control-flow destination.
SPEC = (
    "slot", "group flags @target", "group mask @target", "left factor right multiplier @target",
    "@target", "left factor right multiplier @target", "timer *duration", "timer @target",
    *(["group threshold @target"]*4), "code @target","code @target","@high @low","@high @low",
    "register mask","register mask","register value @target","register mask @target",
    "scale threshold @target","order @target","order @target","@target",
    "@target","order @target","order @target","register value",
    "mapped @target","mapped @target","metric threshold @target","metric threshold @target",
    "metric value @target","field register","@target","property register",
    "*message","","register @target","x @target","x @target","@target","@target","","","","","",
    "","","@target","register","register","type count @target","type count @target","*mask @target",
    "bits","@target","value","leader @target","member @target","order","program","program",
    "","register","@target","encounter context","bit","bit","mask @target","slot",
    "@target","*value","caption","*value","*value","register value @target","register threshold @target","order",
    "order","leader","","state","bit @target","slot order @target","@target","*duration",
    "terrain","parameter","parameter","","","timer *duration","","",
)
LIMIT = dict(order=49,slot=7,register=31,program=38,timer=31)


def handlers():
    source = Path(__file__).resolve().parents[2]/"src/data/army_data.asm"
    table = source.read_text().split("ArmyScriptHandlers:")[1].split("ArmyScriptHandlersEnd:")[0]
    names = re.findall(r"\.DW (Army\w+)\s*;",table)
    require(len(names)==len(SPEC)==96 and len(set(names))==96,"Strategy dispatch drift")
    return names


def operands(row,op):
    if op!=255:
        require(op<len(SPEC),"Invalid strategy opcode")
        for token in SPEC[op].split():
            key = token.lstrip("*@")
            row.value(key,1 if key==token else 2,maximum=LIMIT.get(key))


def decode_program(stream, roots, names):
    lines,edges = {},{}
    while stream.p<stream.end:
        pc = stream.p & 65535
        op = stream.byte()
        args = decode(partial(operands,op=op),stream)
        targets = [args[k] for k in ("target","high","low") if k in args]
        if op not in (4,255):
            targets.append(stream.p & 65535)
        edges[pc] = targets
        lines[pc] = dict(pc=pc,operation="End" if op==255 else names[op],args=args)
    require(all(t in lines for v in edges.values() for t in v),"Jump into operand or outside strategy")
    live,queue = set(),list(roots)
    while queue:
        pc = queue.pop()
        require(pc in edges,"Bad strategy entry")
        if pc not in live:
            queue.extend(edges[pc])
            live.add(pc)
    return dict(commands=[dict(v,reachable=k in live) for k,v in lines.items()])


def assemble(fields,roots,names,start):
    result = bytearray()
    for line in fields["commands"]:
        op = 255 if line["operation"]=="End" else names.index(line["operation"])
        result.append(op)
        result.extend(encode(partial(operands,op=op),line["args"]))
    require(decode_program(Reader(bytes(start)+result,start),roots,names)==fields,
            "Changed strategy boundaries, reachability or operands")
    return bytes(result)


def program(image,roots):
    names = handlers()
    start,end = 0x2F9592,0x2FC01E
    data = decode_program(Reader(image,start,end),roots,names)
    readers = ("InterpretArmyScript","ArmyJump","ArmyCall","EvaluateArmyScenario")
    yield Unit("ArmyScript",0,start,end,data,partial(assemble,roots=roots,names=names,start=start&65535),
               readers,"5K")
