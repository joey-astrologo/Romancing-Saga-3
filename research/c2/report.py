"""Reconcile the host, cartridge, bus trace, control and exchange evidence."""
from itertools import product
from struct import pack

from research.c1 import OUT as PRIOR, SOURCE, inputs, read, require, save, sha
from research.c1.report import PATCH
from tools.cartridge import SHA256
from . import HERE, OUT, ROOT, fixtures as f, model as m
from .exchange import drivers
from .native import program, table
from .trace import jobs

FILES = ("host","compatibility","native","trace","exchange")


def measure(host,native,trace):
    cases = {c.name:c for c in f.cases()}
    passed = {k for k,c in cases.items() if c.accept}
    require(len(cases)==150 and len(passed)==35 and host["cuts"]==143430 and
            host["prefixes"]==dict.fromkeys(passed,4098) and host["actors"]==384 and
            set(host["rejected"])==cases.keys()-passed,"Host coverage")
    matrix = native["matrix"]
    require(matrix.keys()==cases.keys(),"Native case drift")
    traces = trace["results"]
    expected = [(c.name,pause,fault) for c,pause,fault in jobs()]
    require(len(expected)==562 and [(r["case"],r["pause"],r["fault"]) for r in traces]==expected,
            "Missing reset, refusal or fault")
    regular = {}
    for r in traces:
        name = r["case"]
        c = cases[name]
        req = c.request
        tx = m.prepare(c.media,req) if c.accept else None
        require(r["seed"]==sha(c.media)==matrix[name]["input"] and r["dp"]==202 and
                0<min(r["stack"])<=max(r["stack"])<=23,"Fixture or scratch drift")
        writes = list(tx.writes()) if tx else []
        if not r["pause"]:
            require(r["image"]==matrix[name]["cart"],"Cross-core input mismatch")
        if r["fault"]:
            require(r["stores"] in (1,4096,4097),"Wrong fault point")
        else:
            n = list(m.STAGES.values())[r["pause"]-1] if r["pause"] else len(writes)
            require(n==r["stores"] and r["output"]==sha(tx.apply(c.media,n) if tx else c.media),
                    "Unexpected reset output")
            if not r["pause"]:
                require(c.accept==matrix[name]["accepted"] and r["output"]==matrix[name]["output"],
                        "Snes9x and Mesen disagree")
                regular[name] = r
        require(r["trace"]==sha(b"".join(pack("<HB",*w) for w in writes[:r["stores"]])),
                "Changed byte order")
    require(regular.keys()==matrix.keys(),"Lost comparison")
    return dict(cases=len(cases),cuts=host["cuts"],resets=len(traces),
                interrupted=sum(bool(r["pause"]) for r in traces),
                injected=sum(bool(r["fault"]) for r in traces),
                stack=max(max(r["stack"]) for r in traces),scratch=202,
                write=max((regular[k]["timing"]["clocks"],k) for k in passed),
                read=max((r["reload"]["clocks"],k) for k,r in regular.items()),
                timings={k:regular[k]["timing"] for k in
                         ("create0","fork01","wrap2","chain","chain-undo","six","saturated")})


def interop(data,controls):
    choices = drivers()
    digests = {name:sha(core.read_bytes()) for name,(_,core,_) in choices.items()}
    require(data["cores"]==digests and choices.keys()==data["controls"].keys()==data["writers"].keys()
            and len(data["matrix"])==81,"Mapping drift")
    for a,b in product(choices,repeat=2):
        handoff = data["matrix"][a+"/"+b]
        require(handoff["input"]==data["writers"][a]["output"]!=handoff["output"] and
                handoff["output"]==data["matrix"][a+"/"+a]["output"],"Rollback mismatch")
    require(len({v["output"] for v in data["writers"].values()})==9,"Repeated exchange")
    for name,results in data["controls"].items():
        require(len(results)==22 and {k:v["output"] for k,v in results.items()}==
                {k:v["output"] for k,v in data["controls"]["sfc"].items()},"Missing loader controls")
    require(len(controls)==16 and sum(c["slots"] for c in controls)==20 and
            {(c["label"],c["actor"]) for c in controls}==set(product(("jp11","english"),range(8))),
            "Missing original-format controls")
    for c in controls:
        raw = (OUT/"controls"/c["fixture"]).read_bytes()
        info = c["refusal"]
        require(sha(raw)==c["digest"] and info["input"]==info["output"]==sha(raw+m.BLANK*6),
                "Import refusal drift")
        for j in range(c["slots"]):
            require(m.inspect_import(raw,j,c["label"])[2]==c["actor"],"Wrong stock leader")
    return digests


def main():
    prior = read(PRIOR/"receipt.json")
    stock,image,_ = inputs()
    require(prior["jp"]==sha(stock)==SHA256==sha((ROOT/"private/roms/rs3-jp-v1.1.sfc").read_bytes())
            and prior["source"]==sha(image) and prior["patch"]==PATCH==
            sha(SOURCE.with_name("rs3-en.bps").read_bytes()) and prior["budget"]["trial"]==16384,
            "8C1 baseline changed")
    files = {k:OUT/(k+".json") for k in FILES}
    data = {k:read(p) for k,p in files.items()}
    code,labels,areas = program()
    native = data["native"]
    used = sum(b-a for a,b,_ in areas.values())
    require(native["code"]==sha(code) and native["size"]==len(code) and native["crc"]==sha(table())
            and native["labels"]==labels and native["areas"]==areas and used<=16384,"Trial drift")
    stats = measure(data["host"],native,data["trace"])
    cores = interop(data["exchange"],data["compatibility"])
    require(cores["mesen"]==data["trace"]["mesen"] and cores["sfc"]==native["sfc"],"Core mismatch")
    save(OUT/"receipt.json",dict(baseline=sha((PRIOR/"receipt.json").read_bytes()),
         jp=SHA256,english=sha(image),patch=PATCH,production=0,areas=areas,allocated=used,
         evidence={k:sha(p.read_bytes()) for k,p in files.items()},stats=stats,cores=cores,
         tools={p.name:sha(p.read_bytes()) for p in HERE.iterdir() if p.is_file()}))
    print("PASS",stats["cuts"],"prefixes,",stats["resets"],"resets,",used,
          "trial bytes,",stats["write"],"peak write clocks, 0 production bytes")


if __name__=="__main__":
    main()
