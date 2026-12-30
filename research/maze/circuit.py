"""A single continuous controller tape. Never relocate the actor after Continue."""
from research import require
from . import allrooms,field,ground,guide,traverse
from .field import media,probe
from .ground import HUB,IDS,STARTS


def course():
    order = [HUB]
    for n in allrooms.ROOMS[1:22]:
        order.append(n)
        for scene in allrooms.VISIT:
            if allrooms.ROOMS[allrooms.RETURN[scene][0]]==n:
                order.append(scene)
                if scene==allrooms.TEMPLE:
                    order.append(allrooms.BRIDGE)
                order.append(n)
    order.append(HUB)
    require(set(order)==set(IDS),"Skipped a room")
    return order


def tape(grounds,rooms,routes):
    order = course()
    xy = STARTS[HUB]
    keys = media.load_keys(0)
    marks = {900:(IDS[HUB],*xy)}
    visits = [(900,HUB,xy)]
    t,steps = 930,0
    for name,nxt in zip(order,order[1:]):
        row, = (v for v in routes if v['room']==name and v['target']==nxt)
        pts,_ = guide.path(grounds[name],rooms[name],row["cell"],start=xy)
        for (x,y),(u,v) in zip(pts,pts[1:]):
            key, = (button for dx,dy,button in traverse.DIRECTIONS if (dx,dy)==(u-x,v-y))
            keys.update(dict.fromkeys(range(t,t+3),key))
            steps += 1
            if (u,v)!=row["cell"]:
                marks[t+11] = (IDS[name],*ground.point(name,(u,v)))
            t += 12
        if row["prompt"]:
            t += 184
            keys.update(dict.fromkeys(range(t,t+3),"a"))
        t += 270
        xy = row["arrival"]
        marks[t] = (IDS[nxt],*ground.point(nxt,xy))
        visits.append((t,nxt,xy))
        t += 42
    return keys,marks,visits,steps


def run(grounds,rooms,routes,ext,donor):
    keys,marks,visits,count = tape(grounds,rooms,routes)
    print(f"Circuit of {count} steps in {max(marks)} frames",flush=True)
    data = traverse.seed(grounds[HUB],donor)
    schedule = "local checks={"+",".join(f"[{t}]=true" for t in marks)+"}\n"
    rows,final = probe.run("atlas-circuit",max(marks)+6,keys,seed=data,raw=ext.raw,
        body=schedule,refresh=field.COLD,observe="""
if checks[n] then
    record('cell',w(0xd0a7),w(0xd9aa),w(0xd9ac),b(0x76),ptr(0x1300))
end""", frames=[v[0] for v in visits if v[1] in (HUB,allrooms.SUMMIT)])
    require(data==final and len(rows)==len(marks),"Incomplete circuit or changed SRAM")
    for label,t,*words in rows:
        actual = tuple(int(v,16) for v in words)
        room,x,y = marks[int(t)]
        require(label=="cell" and actual==(room,x*8,y*8,0,0xff00b1),
                f"Circuit at frame {t} expected {room} {x},{y}, got {actual}")
    return dict(steps=count,frames=max(marks)+6,checks=len(rows),visits=visits)


if __name__=="__main__":
    print(run(*allrooms.build(),field.julian()))
