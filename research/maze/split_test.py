"""Exercise real bank splits, VM branches and rejection on isolated cartridges."""
from pathlib import Path
from struct import unpack_from
from research import require, write
from research.c1 import seal
from . import atlas,field,walking,ground,traverse,evidence,walktest
from .field import probe,media
from .ground import HUB,FIRST,LARGE,IDS


def observe(ext,frames):
    # Only the staging range may be written above the decoded planes while blank.
    low = {}
    for i,(_,_,target,_,refs) in enumerate(ext.copies):
        if i in getattr(ext,"expanded",{}):
            target = ext.expanded[i][0]
        for n,_ in refs:
            low[n] = min(low.get(n,65536),target)
    limits = ",".join(f'[{k}]={v}' for k,v in low.items())
    bus = Path(__file__).with_name('bus.lua').read_text() if len(ext.writes)>100 else ''
    return bus+'local atlasScratch={'+limits+'}\n'+traverse.observer(ext,ext.writes,frames)


def replay(ext,rooms,name,data,keys,expected,checks,*,rom=None,extra=(),inspect=""):
    raw = ext.raw if rom is None else rom
    frames = sorted(set(checks)|set(extra))
    rows,save = probe.run(name,max(frames)+5,keys,seed=data,raw=raw,
        body=observe(ext,checks),frames=frames,refresh=field.COLD,
        observe="observeField(n) "+inspect, finish="finishField()")
    require(save==data,"Transfer wrote to SRAM")
    vm = {int(t):[int(x,16) for x in values] for k,t,*values in rows if k=="vm"}
    filtered = [r for r in rows if r[0]!="vm"]
    live,events = evidence.parse(traverse.selection(filtered,expected,ext,raw))
    states = live["state"]
    numbered = {r.number:r for r in rooms.values()}
    windows = [r for r in ext.writes if r[0] in ext.users]
    loads,uploads = evidence.loads(numbered,windows,states,events,ext.users)
    require([v["room"] for v in loads]==expected,"Unexpected transition")
    for t,(key,(x,y)) in checks.items():
        s = states[t]
        require((s.irq,s.room,s.x,s.y)==(evidence.FIELD,IDS[key],x*8,y*8),f"Wrong arrival {name} {t}: {s}")
        evidence.memory(rooms[key],live,t)
    return dict(loads=loads,uploads=uploads,vm=vm,timing=evidence.timing(states,events)),live


def trial(ext,rooms,g,donor,mode,prefix="g1e-"):
    raw = ext.raw
    key = LARGE if mode=="large" else HUB
    data = traverse.seed(g[key],donor)
    keys = media.load_keys(0)
    name = prefix+mode
    if mode=="large":
        return replay(ext,rooms,name,data,keys,[IDS[key]],{900:(key,g[key].check(ground.STARTS[key]))})[0]
    checks = {900:(HUB,(32,26))}
    def press(t,k,n=3):
        keys.update(dict.fromkeys(range(t,t+n),k))
    press(910,'up',27)
    accept = mode in ("split","contiguous")
    if mode=='invalid':
        # Corrupt a ROM destination after linking. The paired event table
        # must reject the mismatch before handing a jump to the action queue.
        broken = bytearray(raw)
        p = (ext.index&0xff0000)+unpack_from('<H',raw,ext.events+2)[0]
        require(raw[p:p+3]==bytes([1,129,3]),"Wrong damaged test site")
        broken[p+1:p+3] = b'\xff\x03'
        raw = seal(broken)
    if mode=="cancel":
        press(1060,"down")
    press(1150,"b" if mode=="back" else "a")
    press(1520,'down')
    expected = [IDS[HUB]]
    if accept:
        expected += [IDS[FIRST],IDS[HUB]]
        checks.update({1390:(FIRST,(30,77)),1860:(HUB,(32,24))})
    else:
        checks.update({1390:(HUB,(32,23)),1860:(HUB,(32,24))})
    result,live = replay(ext,rooms,name,data,keys,expected,checks,rom=raw,extra=[1100],
        inspect='if n==1100 or n==1390 then record("vm",b(0x76),b(0xd3c1),b(0xd3bf),ptr(0x78)) end')
    vm = result['vm']
    require(not vm[1390][0],"Event never released control")
    if mode=='invalid':
        require(vm[1100][0]==0,"Bad exit started a menu")
    else:
        require(vm[1100][:3]==[1,2,int(mode=='cancel')] and
                ext.events<vm[1100][3]<next(b for a,b,_ in ext.writes if a==ext.events),"Unexpected choice state")
    return result


def main():
    g,r,_ = walking.make_rooms()
    donor = field.julian()
    split = atlas.Atlas(r,split=True)
    whole = atlas.Atlas(r)
    require(all(len(v)==2 and v[0].address>>16!=v[1].address>>16 for v in split.parts.values())
        and all(len(v)==1 for v in whole.parts.values()),"Insufficient split coverage")
    report = {}
    for mode in ('split','contiguous','cancel','back','invalid','large'):
        record = trial(whole if mode=='contiguous' else split,r,g,donor,mode)
        report[mode] = record
        print(mode,[v['frames'] for v in record['loads']],flush=True)
    # The blinking English answer changes shade. No other difference
    # is expected at these stationary checkpoints.
    frames = {t:walktest.changes('g1e-contiguous','g1e-split',t,
                                (16,140,95,155) if t==1100 else None)
              for t in (900,1100,1390,1860)}
    for a,b in zip(report["split"]["loads"],report["contiguous"]["loads"]):
        require(abs(a["frames"]-b["frames"])<=2,"Split load time changed")
    write('maze-split',dict(trials=report,parts=len(split.parts),rom=probe.sha(split.raw),
                             differences=frames))
    print('PASS',len(split.parts),'cross-bank programs')


if __name__=='__main__':
    main()
