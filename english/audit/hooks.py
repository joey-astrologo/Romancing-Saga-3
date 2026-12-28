"""Recover assembly entry patches from traced producer definitions and JP listings."""
from collections import Counter, defaultdict
from tools.cartridge import require
from tools.flow import Instruction, State, length
from tools.opcodes import OPS
from tools.review.census import listing
from english.assembler import compile_unit
from english.build import ROOT, shared
from tools.build import toolchain
from .history import read, OUT, emit
from .index import products


def decode(pc,data,m,x):
    state=State(0,m,x)
    result=[]
    while data:
        op,_,mode=OPS[data[0]].partition(" ")
        size=length(mode,state)
        if not size or size>len(data) or mode=="sig" or op in ("stp","wai","xce","rti"):
            return ()
        v=int.from_bytes(data[1:size],"little")
        result.append(Instruction(pc,op,mode,size,v))
        state=state.after(op,v)
        # Cells returns with an explicit SEP #$20. WaitMenuVBlank preserves it.
        if op=="jsl" and v==0x4e7420:
            state=State(0,1,state.x)
        pc+=size
        data=data[size:]
    return tuple(result)


def entries(stock,records,raw):
    sources={r["source"] for r in read(ROOT/"analysis/ownership.json") if r["kind"]=="cpu"}
    pc={p:n for src in sorted(sources) for p,n,_,_ in listing((ROOT/"build"/src).with_suffix(".lst"),stock)}
    for a,b,f,key,off,base in records:
        if a not in pc or b-a<2:
            continue
        buf=raw[key][off:off+b-a]
        options=[]
        for m,x in ((0,0),(1,0),(1,1),(0,1)):
            ins=decode(0xc00000+a,buf,m,x)
            if ins and ins not in options:
                options.append(ins)
        yield a,b,f,buf,options


# Operand widths where more than one linear decoding fits. Check the
# caller and look at the next transfer, not only the length of the hook.
BYTE_ACC={0x2cdd7,0x2ce34,0x30811,0x47e7d,0x4902e,0x49480,0x5527c,0x598da}
WORD_ACC={0x53b13}

HEADER="""; English entry points, grouped by original program bank.
.MEMORYMAP
    DEFAULTSLOT 0
    SLOTSIZE $10000
    SLOT 0 $0000
.ENDME
.ROMBANKMAP
    BANKSTOTAL 1
    BANKSIZE $10000
    BANKS 1
.ENDRO
.BANK 0 SLOT 0
"""


def selected():
    raw,writes,_=products()
    for a,b,f,buf,options in entries(shared(),read(OUT/"residual.json")["other"],raw):
        if not options:
            require(not any(buf),"Undecoded hook")
            continue
        if len(options)>1:
            require(a in BYTE_ACC|WORD_ACC,f"Choose width {a:06x}")
            ins=decode(a+0xc00000,buf,int(a in BYTE_ACC),0)
            require(ins in options,"Selection")
        else:
            ins=options[0]
        yield a,b,f,buf,ins


def generate(rows):
    entries=[]
    targets={}
    for a,b,f,buf,ins in rows:
        module=f.split(".")[0]
        entries.extend(["",f".ORG ${a%65536:04X}",f"Hook_{module}_{a:06X}:"])
        for i in ins:
            asm=i.asm()
            if i.mode in ("rel","far"):
                delta=i.target-i.pc-i.size
                asm=f"{i.op} {delta} ; to {i.target:06X}"
            if i.op in ("jsl","jml","jsr","jmp") and i.mode in ("long","abs"):
                key=i.mode,i.target
                label=targets.setdefault(key,f"{module}_Entry_{i.target:06X}"+("_near" if i.mode=="abs" else ""))
                asm=asm.split()[0]+" "+label
            entries.append("    "+asm)
    definitions=[f".DEFINE {label} ${target if mode=='long' else target%65536:04X}"
                 for (mode,target),label in sorted(targets.items())]
    return HEADER+"\n".join(definitions+entries)+"\n"


def run():
    groups=defaultdict(list)
    for row in selected():
        groups[row[0]>>16].append(row)
    folder=OUT/"hooks"
    folder.mkdir(exist_ok=True)
    tools=toolchain()
    manifest=[]
    for bank,rows in sorted(groups.items()):
        name=f"entries_{bank+192:02x}.asm"
        source=folder/name
        source.write_text(generate(rows))
        data,meta=compile_unit(source,[],tools,OUT/"objects")
        origin=meta["origin"]
        parts=[]
        for a,b,f,buf,ins in rows:
            offset=a%65536-origin
            require(data[offset:offset+b-a]==buf,f"Hook {a:06X} mismatch")
            parts.append([a,offset,b-a])
        manifest.append(dict(file=name,define=[],origin=origin,size=len(data),placements=parts))
    emit(OUT/"hooks.json",manifest)
    print(len(groups),"banks",sum(map(len,groups.values())),"hooks",
          sum(b-a for g in groups.values() for a,b,*_ in g),"bytes")


if __name__=="__main__":
    run()
