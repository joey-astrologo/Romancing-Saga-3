"""Cold cross-loader matrix. All persistent files are temporary."""
from concurrent.futures import ThreadPoolExecutor

from research.c1 import OUT as PRIOR, pages, read, require, save, sha
from . import OUT, fixtures as f, model as m
from .native import execution, program

SUPPORTED = {"mesen","sfc","bsnes"} | {
    f"{flavor}-{mode}" for flavor in ("accuracy","balanced","performance")
    for mode in ("files","metadata")}


def drivers():
    tested = read(PRIOR/"pages.json")
    choices = {}
    for label,core,mode in pages.cores():
        prior = tested[f"{label}/{m.MEDIA}"]
        require(prior["mode"]==mode and prior["binary"]==sha(core.read_bytes()),"Repeat 8C1")
        pages.verify_map(label,prior["misses"])
        if label in SUPPORTED:
            choices[label] = label,core,mode
    require(choices.keys()==SUPPORTED,"Missing 8C1 mapping")
    return choices


def writer(job):
    # A different linked child for every producing core. Force FFFF -> 0000.
    n,driver = job
    data = f.medium((0,0,f.page(0,n)))
    link = m.scan(data)[0].page.key
    for j in (0,1):
        data = f.install(data,1,j,f.page(1,65534+j,n+j+1,link))
    return execution(driver,f.update(data,1,serial=n+50),data,True)


def exchange(job):
    source,(data,info),driver = job
    require(m.scan(data)[1].page.key.generation==0,"Missing wrap")
    # A file-only endpoint must demonstrate recognition via a fresh, keyed
    # follow-on write. Byte equality on a no-op alone would prove very little.
    rolled,report = execution(driver,f.update(data,1,rollback=True),data,True)
    require(rolled[:2*m.BANK]==data[:2*m.BANK] and m.scan(rolled)[1].page.body==
            m.scan(data)[1].prior.body and info["output"]==report["input"],"Cross-load rollback")
    return source+"/"+driver[0],report


def controls(driver):
    matrix = {c.name:c for c in f.cases()}
    records = {}
    for name in ("fork01","fork02","fork10","fork12","fork20","fork21",
                 "fork00","fork11","fork22","import","bad-version","protected12","full","chain"):
        c = matrix[name]
        _,records[name] = execution(driver,c.request,c.media,c.accept)
    c = matrix["chain"]
    tx = m.prepare(c.media,c.request)
    for name in ("invalidated","profiles","verified","committed"):
        data = tx.apply(c.media,m.STAGES[name])
        _,records[name+"-read"] = execution(driver,m.Request(m.READ,2),data,True)
        _,records[name+"-write"] = execution(driver,c.request,data,False)
    return driver[0],records


def main():
    program()
    loaders = drivers()
    with ThreadPoolExecutor(5) as pool:
        writers = dict(zip(loaders,pool.map(writer,enumerate(loaders.values()))))
        matrix = dict(pool.map(exchange,[(name,pair,driver) for name,pair in writers.items()
                                         for driver in loaders.values()]))
        checks = dict(pool.map(controls,loaders.values()))
    save(OUT/"exchange.json",dict(matrix=matrix,writers={k:v for k,(_,v) in writers.items()},
                                   controls=checks,cores={k:sha(p.read_bytes()) for k,(_,p,_) in loaders.items()}))
    print("PASS",len(writers),"mappings,",len(matrix),"cold exchanges,",
          sum(map(len,checks.values())),"mapping controls")


if __name__=="__main__":
    main()
