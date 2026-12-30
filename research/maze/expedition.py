"""Cold world-map entry and connected five-floor play, with no live state edits."""
from dataclasses import replace
from itertools import groupby
from pathlib import Path

from enhanced.tests import retro
from enhanced.tests.boards import save_keys
from research import OUT,require
from tools import survey
from . import ground,field,traverse,trials,starts
from .field import probe,media


def paths():
    chunks = []
    for i,name in enumerate(ground.ROOMS[1:6],1):
        g = ground.read(name)
        start = ground.STARTS[name]
        dest = tuple(g.nav["exits"][0]["source_cells"][0]) if i<5 else (37,44)
        for area,a,b in [(896+i,start,dest)]+([(1901,(37,43),(37,8))] if i==5 else []):
            keys = {}
            for button,cell in traverse.path(g.reached,a,b):
                x,y = ground.point(name,a)
                keys[128*y+x] = button
                a = cell
            if area==901:
                x,y = ground.point(name,(37,43))
                keys[128*y+x] = "a"
            chunks.append(f"[{area}]="+probe.lua(keys))
    return "local paths={"+",".join(chunks)+"}\n"


def run(raw,seed,tag="original",refresh=False):
    folder = OUT.resolve()/"maze-expedition"/tag
    folder.mkdir(exist_ok=True,parents=True)
    script = folder/"walk.lua"
    keys = trials.buttons(trials.TRAVEL+" 1840:2150:1up 2200a")
    save = {t-890:k for t,k in save_keys(0,1).items() if t>=890}
    script.write_text((probe.ROOT/"tests/mesen/routes.lua").read_text()+paths()+
                      "local approach="+probe.lua(keys)+"\nlocal menu="+probe.lua(save)+"\n"+
                      Path(__file__).with_suffix('.lua').read_text())
    trace = survey._capture(raw,script,folder,fixture=True,seed=seed,scenario="walk-"+tag,
                            timeout=950,refresh=refresh)
    return [line.split() for line in trace.splitlines()]


def starter(julian,vm):
    """Reproduce the 01 map packet without opening a personal or playtest save."""
    seed = starts.seed(julian,starts.cases(vm)["map"])
    page = media.page(seed,0)
    body = bytearray(media.inspect(page,0))
    # The walking phase of the lead actor varies with the opening. Choose
    # the standing frame used by the first review session before sealing.
    body[starts.ACTORS+16] &= 127
    return media.replace(seed,0,media.packet(page,body=body))


def milestones(rows,vm,groups):
    require(len(rows)>=3 and rows[-1][0]=="DONE" and rows[-2][0]=="result" and
            rows[-2][2:]==["hub"] and rows[-3][0]=="save" and
            rows[-3][1]==rows[-2][1]==rows[-1][1],"Unfinished expedition")
    steps = [(int(t),*(int(x,16) for x in values)) for kind,t,*values in rows if kind=="step"]
    require(all(len(s)==12 for s in steps) and all(a[0]<b[0] for a,b in zip(steps,steps[1:])),
            "Malformed step trace")
    def changes(i):
        return [k for k,_ in groupby(s[i] for s in steps)]
    require(changes(1)==[896,897,898,899,900,901,918,901,896],"Disconnected room sequence")
    require(changes(4)==[1,3,7,79,31,63] and changes(5)==list(range(13)),"Story discontinuity")
    require(steps[-1][2:4]==(256,208) and steps[-1][6:8]==(0xff00b1,0),"Hub not active")
    seen = {s[8] for s in steps if s[7]}
    labels = ["sphinx","accept","guardian","arrival_0","member","scene","protect","princess",
              "prize","oath2","item","relay","return","lobby"]+[f"voice{i}a" for i in range(1,13)]
    missing = [k for k in labels if 0xd00+vm.labels[k] not in seen]
    require(not missing,f"Missing events {missing}")
    fights = []
    for t,area,x,y,flags,voice,pc,busy,event,actor,hp,number in steps:
        if pc!=0xfea032:
            continue
        require(number in groups and actor==0x8000+groups[number]['ids'][0] and hp>0,
                f"Invalid group {number} at frame {t}")
        fights.append(dict(frame=t,room=area,cell=[x//8,y//8],group=number,
                           leader=actor&8191,hp=hp,flags=flags))
    require([(f["group"],f["room"],f["hp"]) for f in fights if f["group"]>=176]==
            [(176,896,7200),(177,918,4500)] and
            {f["room"] for f in fights if 145<=f["group"]<=162}==set(range(897,902)),
            "Battle coverage")
    return dict(frames=int(rows[-1][1]),rooms=changes(1),flags=changes(4),voices=changes(5),
                fights=fights,events=labels,inputs=sum(row[0]=="pad" for row in rows))


def connected(ext,vm,julian,tag):
    source = starter(julian,vm)
    rows = run(ext.raw,source,tag,field.COLD)
    report = milestones(rows,vm,ext.encounters)
    updated = bytes.fromhex(rows[-3][2])
    media.only(source,updated,1)
    body = traverse.snapshot(updated,1,896,(32,26))
    require(body[starts.PROGRESS]==63 and body[starts.VOICES]>>4==12,"Uncommitted progress")
    keys = trials.buttons("910:936:1up 1140:1430:60a",slot=1)
    cold = retro.play(1570,keys,[900,1570],seed=updated,raw=ext.raw)
    require(cold['save']==updated,"Cold read wrote to media")
    for t,n,x,y in [(900,896,32,26),(1570,901,41,17)]:
        w = cold['ram'][t]
        trials.expect(w,n,63,x,y)
        require(w[0x1f80]==1 and w[0xf507]>>4==12 and trials.necklaces(w)==1 and
                not w[0xf460] and not w[0xf4a2] and not w[0xd9da if t==900 else 0xdc5a],
                f"Stale boss, reward or progress after Continue {trials.state(w)}")
    report.update(seed=probe.sha(source),save=probe.sha(updated),rom=probe.sha(ext.raw),
                  reload={t:trials.state(w) for t,w in cold["ram"].items()},
                  core=cold["binary"],request=cold["request"])
    return report


def retries(v):
    # A loss must reach the title and admit another full-HP attempt with
    # no boss credit and no SRAM write. The two retries use normal power.
    for k,start,steps,times,enemy,hp,flags in [
        ("guardian","loss",trials.CHALLENGE+" 7400:8200:7a",(1550,7400,7700,8000),252,7200,1),
        ("memory",replace(v.starts["khalid-member"],strong=False),trials.WISH+" 6100:8200:7a",
         (2900,6100,6400,7750),91,4500,7)]:
        ram = v.play("retry-loss-"+k,start,steps,times)
        first,lost,reload,last = (ram[t] for t in times)
        require(not trials.word(lost,0xd0a7),"No observed defeat")
        trials.expect(reload,896 if enemy==252 else 901,flags)
        for w in (first,last):
            v.boss(w,enemy,hp)
            require(w[0xf505]==flags and not trials.necklaces(w),"Loss gave credit")
    # Refuse, save in game, cold boot slot 2, change the answer and win.
    r = v.play("decline-save","khalid-member",trials.DECLINE,[2680,3500],save=2710)
    trials.expect(r[2680],901,15,41,51)
    seed = v.saves["decline-save"]
    v.reload("decline-save",901,15,(41,51))
    r = v.play("decline-win",seed,trials.WISH,[960,1400,2900,9100],slot=1)
    v.block(r[960],"member2")
    v.block(r[1400],"scene")
    v.boss(r[2900],91,4500)
    trials.expect(r[9100],901,31,41,51)
    require(trials.necklaces(r[9100])==1 and not r[9100][0xf460],"Retry reward")
