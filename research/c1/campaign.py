"""Cold controller-only English campaigns. Compare exact state and pictures."""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import os

from english import fixtures, journeys, loanne, replay
from tools.review import cores, platforms, exchange
from . import OUT, encoded, read, require, save, sha, variant

ROUTES = [str(i) for i in range(8)] + list(loanne.CHOICES)


def plan(name):
    if name in loanne.CHOICES:
        tape = loanne.visit(name)
        controls = {i:cores.KEYS[k] for i,k in enumerate(tape) if k != 255}
        t = len(tape)
        end = t+790
        controls.update({i:k for i,k in platforms.buttons(0,t,end).items() if i >= t})
        marks = {*range(6500,t,150), *range(84000,t,30), t, t+320, end}
        photos = {*range(7000,t,500), *range(84000,t,75), t, t+320, end}
    else:
        i = int(name)
        end = journeys.ENDS[i]
        controls = journeys.keys(i)
        marks = {*range(6500,end,125),end}
        photos = {*range(7000,end,500),end}
    for group in marks,photos:
        group.update((60,180,600,1800,3000,4500,6000))
    return end,controls,sorted(marks),sorted(photos)


def visible(frame,geometry):
    width,height,pitch,fmt = geometry
    size = width*(4 if fmt==1 else 2)
    require(fmt in (0,1,2) and 0<size<=pitch and height*pitch == len(frame), "Bad video")
    return b"".join(frame[i:i+size] for i in range(0,len(frame),pitch))


def inspect(name, result, marks, photos):
    require(result["core"] == "Snes9x" and all(set(result[k]) == set(times)
            for k,times in [("ram",marks),("vram",marks),("video",photos)]), "Missing snapshots")
    states = []
    for f,w in sorted(result["ram"].items()):
        row = [platforms.word(w,0xd51b), platforms.word(w,0xd0a7),
               int.from_bytes(w[0x1300:0x1303],"little"), w[0xf000]]
        if not states or states[-1] != row:
            states.append(row)
    if name in loanne.CHOICES:
        seq = [0x84e,0x852,0x854,0xb3e,0x85f,0x4d8,0x4d9,0x4e1,0x4e9,0x4d6,0x4e2,
               0xb59,0xb37,0xb5a,0xb71,0xb6e,0xb72,0xb6f]+loanne.EXPECT[name][0]
        for f in (len(loanne.visit(name)), marks[-1]):
            loanne.arrived(name,result["ram"][f])
        exchange.stored(result["save"],0)
    else:
        seq = journeys.PATHS[int(name)]
        actor = (0,3,5,4,2,1,6,7)[int(name)]
        require(any(r[0] in seq and r[3] == actor for r in states), "Wrong lead")
        if name in ("2","3"):
            require(any(r[2] == 0xc3476f for r in states) and
                    any(r[:2] == [0xb40,0x262] for r in states), "Army or return missing")
        if name == "7":
            require(any(r[0] == 0xb4a and r[2] == 0xc1cee0 for r in states), "Palace fight missing")
    events = iter(r[0] for r in states)
    require(all(v in events for v in seq), "Story divergence on "+name)
    video = [sha(visible(result["video"][f],result["frames"][str(f)])) for f in photos]
    return dict(states=states, save=sha(result["save"]), video=video, sizes=result["frames"],
                **{k:[sha(result[k][f]) for f in sorted(result[k])] for k in ("ram","vram")})


def capture(job):
    name,index,tool = job
    image = variant(index)
    end,keys,marks,photos = plan(name)
    key = sha(encoded([sha(image),end,keys,marks,photos,tool]))
    file = OUT/"visible"/name/(str(index)+".json")
    if file.exists():
        data = read(file)
        if data["key"] == key and data["digest"] == sha(encoded(data["evidence"])):
            return data
    result = replay.run(image,end,keys,marks,photos)
    evidence = inspect(name,result,marks,photos)
    data = dict(key=key,evidence=evidence,digest=sha(encoded(evidence)),
                pitched=[sha(result["video"][f]) for f in photos])
    save(file,data)
    print(name,index,end,data["digest"][:12],flush=True)
    return data


def main():
    fixtures.stage()
    tool = [sha(Path(p).read_bytes()) for p in (cores.WORKER, replay.__file__, __file__, os.environ["SFC_CORE"])]
    for i in range(-1,3):
        variant(i)
    jobs = [(name,i,tool) for name in ROUTES for i in range(-1,3)]
    with ThreadPoolExecutor(4) as pool:
        results = dict(zip([(n,i) for n,i,_ in jobs], pool.map(capture,jobs)))
    report = {}
    for name in ROUTES:
        base = results[name,-1]
        for i in range(3):
            require(results[name,i]["evidence"] == base["evidence"], f"Difference on {name} probe {i}")
        end,_,marks,photos = plan(name)
        padding = [sum(a!=b for a,b in zip(base["pitched"],results[name,i]["pitched"])) for i in range(3)]
        report[name] = dict(frames=end,states=len(marks),photos=len(photos),digest=base["digest"],padding=padding,
                            keys=[results[name,i]["key"] for i in range(-1,3)])
    save(OUT/"campaign.json",report)
    print("PASS 11 campaigns × 4 images")


if __name__ == "__main__":
    main()
