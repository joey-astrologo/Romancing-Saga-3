"""Source-only audit of both assembler targets. Advisory findings are not semantics."""
from collections import Counter, defaultdict
import json
import re

from ..cartridge import BASE, ledger, require
from ..reconcile import subsystem
from .census import ROOT

LABEL = re.compile(r"^(\w+):")
DEF = re.compile(r"^\.DEFINE\s+(\w+)\s+(.+)$",re.I)
WEAK = re.compile(r"(?:At|Loop)[0-9A-F]{2,4}$|^(?:Driver|Sub|Loc|Func|Data|Unknown|L)_?[0-9A-F]{3,6}$",re.I)
IO = re.compile(r"\$(?:0021[0-8][\dA-F]|0042[01][\dA-F]|0043[0-7][\dA-F])\b",re.I)
TOKEN = re.compile(r"\b[A-Za-z_]\w*")
BRANCH = re.compile(r"^(?:b(?:ra|rl|ne|eq|cc|cs|pl|mi|vc|vs)|j(?:sr|sl|mp|ml)|call)(?:\.[wl])?\s+!?(\w+)$",re.I)
SPC_BRANCH = re.compile(r"^(?:bbs|bbc|dbnz|cbne)\s+.+,\s*(\w+)$",re.I)


def inspect(files, spc=False):
    declared,uses,by_value = {},Counter(),defaultdict(list)
    symbols,branches,review = {},[],defaultdict(list)
    totals,groups = Counter(),defaultdict(Counter)
    modules = {}
    for path,source in sorted(files.items()):
        if spc:
            group = "SPC700"
        elif path.startswith("code/"):
            group = subsystem(path)
        else:
            group = "Tables and declarations"
        measured = Counter(files=1)
        active = None
        for lineno,raw in enumerate(source.splitlines(),1):
            code,_,comment = raw.partition(";")
            code = code.strip()
            if comment.strip():
                measured["comment_lines"]+=1
            if not code:
                continue
            lab,definition = LABEL.match(code),DEF.match(code)
            loc = [path,lineno]
            if lab or definition:
                symbol = (lab or definition)[1]
                require(symbol not in declared,f"Duplicate {symbol} at {path}:{lineno}, first {declared.get(symbol)}")
                declared[symbol]=loc
                if definition:
                    measured["constants"]+=1
                    value = definition[2]
                    if re.fullmatch(r"\$[0-9A-Fa-f]+",value):
                        by_value[value.upper()].append(symbol)
                    code = value
                else:
                    active = symbol
                    measured["labels"]+=1
                    if WEAK.search(symbol):
                        review["relative_or_placeholder"].append(loc+[symbol])
                        measured["weak"]+=1
                    continue
            if code.upper().startswith(".SECTION"):
                measured["sections"]+=1
            if not code.startswith(".") and not definition and path not in ("driver.asm","rominfo.asm"):
                measured["instructions"]+=1
                ref = BRANCH.fullmatch(code) or (spc and SPC_BRANCH.fullmatch(code))
                if ref:
                    branches.append((ref[1],loc))
                if not spc and IO.search(code) and "#$" not in code:
                    measured["numeric_io"]+=1
                    review["numeric_io"].append(loc+[code])
                for literal in re.finditer(r"(?<!\w)(#?)\$([A-Fa-f0-9]+)\b",code):
                    n = len(literal[2])
                    key = ("immediates" if literal[1] else
                           "literal_long" if n==6 else "literal_word" if n==4 else "literal_byte")
                    measured[key]+=1
                    if key in ("literal_long","literal_word") and not comment.strip():
                        review[key].append(loc+[active,code])
            if not code.upper().startswith((".SECTION",".INCLUDE")):
                uses.update(TOKEN.findall(code))
        totals.update(measured)
        groups[group].update(measured)
        modules[path]=dict(group=group,**measured)
    for symbol,loc in branches:
        require(symbol in declared, f"Missing destination {symbol} at {loc}")
    for name,loc in declared.items():
        symbols[name] = [*loc,uses[name]]
    collisions = defaultdict(list)
    for name in declared:
        collisions[name.lower()].append(name)
    return dict(totals=totals,modules=modules,groups=groups,symbols=symbols,review=review,
                case_variants=[v for v in collisions.values() if len(v)>1],
                aliases={k:v for k,v in by_value.items() if len(v)>1})


def table_bases(source, spans):
    names = {s.start+BASE:s.name for s in spans if s.kind=="resource"}
    result = {}
    for raw in source.splitlines():
        line = raw.partition(";")[0].strip()
        if not line:
            continue
        match = re.fullmatch(r"\.DEFINE rom(\w+) \$([0-9A-F]{6})",line)
        require(match, f"Unexpected table definition {line}")
        family = match[1]
        address = int(match[2],16)
        require(family not in result and names.get(address)==f"Res_{family}_{address-BASE:06X}",
                f"Stale or duplicate base for {family}")
        result[family] = match[2]
    require(result, "No ROM tables")
    return result


def audit(root):
    src = root/"src"
    trees = {}
    for key,base,entry in (("cpu",src,"main.asm"),("spc",src/"spc","driver.asm")):
        files = {str(p.relative_to(base)):p.read_text() for p in base.rglob("*.asm")
                 if not (key=="cpu" and "spc" in p.relative_to(base).parts)}
        includes = [entry]
        for path,s in files.items():
            includes.extend(re.findall(r'^\.INCLUDE\s+"([^"]+)"',s,re.M|re.I))
        require(len(includes)==len(files) and set(includes)==set(files),
                f"Check {entry} module membership {set(includes)^set(files)}")
        trees[key]=inspect(files,key=="spc")
    bases = table_bases((src/"rom_tables.asm").read_text(),ledger(root/"analysis/ownership.json"))
    require(all(trees["cpu"]["symbols"]["rom"+name][2] for name in bases), "Unused ROM table")
    trees["cpu"]["tables"] = bases
    return trees


def check(root):
    results = audit(root)
    folder = root/"build/phase6"
    folder.mkdir(parents=True,exist_ok=True)
    for key,row in results.items():
        print(key,dict(row["totals"]),len(row["case_variants"]))
        (folder/f"source-{key}.json").write_text(json.dumps(row,sort_keys=True,indent=2)+"\n")


if __name__=="__main__":
    check(ROOT)
