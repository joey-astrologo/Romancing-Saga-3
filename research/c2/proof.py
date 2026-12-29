"""Every persistent byte boundary is a new boot. Never reuse a selection."""
from struct import pack

from research.c1 import require, save, sha
from . import OUT, model as m
from .fixtures import cases, fork, medium, page, update


def reject(media,request):
    original = bytes(media)
    try:
        m.prepare(media,request)
    except ValueError:
        require(original==media,"Rejection mutated its input")
        return
    raise ValueError("Unexpected permission to write")


def sweep(case):
    data,req = case.media,case.request
    tx = m.prepare(data,req)
    old = m.scan(data)
    before = old[req.dest].page
    if before:
        require(tx.start!=m.offset(req.dest,old[req.dest].side),"Active overwrite")
    expected = m.parse(req.dest,tx.page)[1]
    require(expected and expected.key.generation==(0 if not before else
            (before.key.generation+1)&65535),"Wrong successor")
    if req.op==m.ROLLBACK:
        require(expected.body==old[req.dest].prior.body,"Lost previous payload")
    if req.op==m.FORK:
        require(expected.link==old[req.donor].page.key,"Wrong donor binding")
    # Incrementally simulate the physical write stream, compare to the
    # separate prefix model, then select from the surviving bytes alone.
    media = bytearray(data)
    for n,(p,b) in enumerate(tx.writes(),1):
        require(tx.start<=p<tx.start+m.PAGE,"Write outside target")
        media[p] = b
        require(media==tx.apply(data,n),"Wrong physical order")
        now = m.scan(media)
        require(all(now[i]==old[i] for i in m.SLOTS if i!=req.dest),"Other slot changed")
        require(now[req.dest].page==(expected if n==m.PAGE+1 else before),"Mixed generation")
        if n<=m.PAGE:
            require(now[req.dest].state==(m.DEGRADED if before else m.LOST),"Uncommitted page accepted")
        if n in m.STAGES.values():
            reject(media,req)
    require(media[:tx.start]==data[:tx.start] and media[tx.start+m.PAGE:]==data[tx.start+m.PAGE:],
            "Damaged guard or donor")
    return n+1


def collision():
    original = page(0)
    # Offset two words in opposite directions, staying within one group
    # without carry. Search the generated opaque tail, never external data.
    base = original[m.HEADER:m.HEADER+m.BASE]
    for p in (2726,2724):
        a,b = m.word(base,p),m.word(base,p+2)
        if a==65535 or b==0:
            continue
        other = base[:p]+pack("<HH",a+1,b-1)+base[p+4:]
        if m.stock_ok(other,0):
            raw = original[:m.HEADER]+other+original[m.HEADER+m.BASE:]
            require(raw!=original and m.parse(0,raw)[0]==m.LOST,"Outer CRC missed altered bytes")
            return p
    raise ValueError("Collision control missing")


def chains():
    media = medium((0,0,page(0,65535)))
    for i in range(2):
        media = m.prepare(media,fork(media,i,i+1,leader=i+1)).apply(media)
    pins = media[:3*m.BANK]
    require(m.locks(m.scan(media))=={0,1},"Transitive locks")
    for j in range(3):
        for i in (0,1):
            reject(media,update(media,i))
            reject(media,update(media,i,rollback=True))
        req = update(media,2,serial=5+j)
        media = m.prepare(media,req).apply(media)
        reject(media,req)
        require(media[:3*m.BANK]==pins and m.locks(m.scan(media))=={0,1},"Lost protection")
    require(m.scan(media)[2].page.key.generation==3,"Lost update")
    return media


def cross_product():
    total = 0
    for d in m.SLOTS:
        for t in m.SLOTS:
            if d==t:
                continue
            for source in range(8):
                old = medium((d,1,page(d,22,leader=source)))
                for target in range(8):
                    req = fork(old,d,t,leader=target,serial=source*8+target)
                    result = m.prepare(old,req).apply(old)
                    require(result[:m.offset(t,0)]==old[:m.offset(t,0)] and
                            result[m.offset(t,1):]==old[m.offset(t,1):] and
                            m.scan(result)[t].page.body[2]==target,"Wrong actor or owner")
                    total += 1
    return total


def main():
    cuts,refusals = {},[]
    for case in cases():
        if case.accept:
            cuts[case.name] = sweep(case)
        else:
            reject(case.media,case.request)
            refusals.append(case.name)
    require(len(cuts)==35 and len(refusals)==115,"Lost fixture coverage")
    report = dict(prefixes=cuts,cuts=sum(cuts.values()),rejected=refusals,
                  actors=cross_product(),chain=sha(chains()),collision=collision())
    save(OUT/"host.json",report)
    print("PASS",report["cuts"],"prefixes including no write,",len(refusals),
          "refusals,",report["actors"],"leader/slot pairs")


if __name__=="__main__":
    main()
