"""Check the captured historical assembly independently of trial generation."""
from collections import Counter
from tools.build import toolchain
from tools.cartridge import require, sha
from english.assembler import compile_unit
from .history import OUT, REFERENCE, emit
from .index import products


def rebuild():
    raw,writes,links=products()
    tools=toolchain()
    units={}
    for digest,choices in links.items():
        row=min(choices,key=lambda r:(len(r["arguments"]),r["source"],r["arguments"]))
        source=REFERENCE/"asm"/row["source"]
        data,meta=compile_unit(source,row["arguments"][:-2],tools,OUT/"assembly")
        require(data==raw[digest],f"Unexpected link {source}")
        units[digest]=meta
    emit(OUT/"modules.json",units)
    print(len(units),"linked results",len({v["source"] for v in units.values()}),"different modules")


if __name__=="__main__":
    rebuild()
