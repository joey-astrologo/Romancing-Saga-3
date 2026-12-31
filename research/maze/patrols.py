"""Read the private patrol orders and compare them to controller traces."""
from collections import Counter
from contextlib import closing
import csv
from io import StringIO
import sqlite3
import struct
from unittest.mock import patch

from research import OUT,PRIVATE,checked,managed,require
from . import expedition,field,ground,overnight,route_test,starts,trials
from .field import probe

PAGED = "aa9813da4d21fea9deee76e2d3ef48d6a3d70a19763b45403cb0c12a94ea498d"
PREVIOUS = {
    "control":"eae2dc05bfdcdc0ea2b7d0971eff0c43aee6fbfdc18654d7d30018319847093a",
    "paged":"22489d9314b4adcc3d0ea55635ea96154808d2746503e2aa6bc829c7ebb3b9fe",
}


def evidence():
    pe,_,body = managed.reader()
    try:
        anchors = {
            6789:[(828,"stfld","ObjInfo.m_move_ptn")],
            6085:[(1121,"ldfld","ObjInfo.m_move_ptn"),(1126,"stfld","Character.m_move_ptn"),
                  (1257,"callvirt","Character.SetSpeed"),(1434,"ldfld","Field.m_restore"),
                  (1712,"ldfld","PartyWork._npc_move_ptn"),(1740,"ldfld","PartyWork._npc_cell_x")],
            9916:[(83,"ldfld","Character.m_move_ptn"),(107,"ldstr","move_data"),
                  (117,"ldstr","{0:x3}"),(207,"callvirt","ActionVM.SetActionLabel")],
            9697:[(145,"ldstr","mova"),(1496,"call","ActionVM.a_moveAbsolute"),
                  (262,"ldstr","approach"),(1595,"call","ActionVM.a_approach"),
                  (301,"ldstr","speed"),(1628,"call","ActionVM.a_speed")],
            9730:[(169,"ldfld","Character.m_cell_y"),(196,"ldfld","Character.m_cell_x"),
                  (233,"call","ActionVM.MoveCharacter"),(443,"call","ActionVM.MoveCharacter"),
                  (472,"call","ActionVM.MoveCharacter"),(502,"call","ActionVM.MoveCharacter"),
                  (546,"call","ActionVM.IsMoveEnd"),(565,"stfld","ActionVM.actionProceed")],
            9761:[(59,"call","ActionVM.SetSpeed")],
            5807:[(135,"ldtoken",0x4000000+14197),(145,"stsfld","Character.m_speed_cnt_tbl")],
            5788:[(12,"ldsfld","Character.m_speed_cnt_tbl"),(18,"ldfld","Character.m_spd")],
            5791:[(7,"int",240),(13,"int",64),(15,"ceq",None)],
            6122:[(1044,"callvirt","Character.IsTackleType"),(1094,"call","Field.TalkStart"),
                  (1118,"callvirt","Character.IsTackleType"),(1176,"call","Field.TalkStart")],
            10213:[(13,"ldfld","ScriptDrive.triggerNpc"),(74,"stfld","Character.m_hide")],
        }
        for index,ops in anchors.items():
            require(set(ops)<=set(body(index)),f"Recheck field method {index}")
        refs = {x.Field.row_index:x.Rva for x in pe.net.mdtables.FieldRva}
        speed = struct.unpack("<9h",pe.get_data(refs[14197],18))
        require(speed[:2]==(1,2),"Changed speed table")
        return dict(anchors={i:[p for p,_,_ in ops] for i,ops in anchors.items()},speed=speed)
    finally:
        pe.close()


def orders(source,extra=()):
    lines = list(csv.reader(StringIO(source)))
    labels = {r[0]:i for i,r in enumerate(lines) if r and r[0].startswith("move_data")}
    result = {}
    for i in (*range(0x300,0x324),*extra):
        start = labels[f"move_data{i:03x}"]
        end = labels[f"move_data{i+1:03x}"]
        rows = [r for r in lines[start+1:end] if any(r) and not r[0].startswith(";")]
        require(rows[0][:3]==["","speed","0"] and rows[1][0].startswith("loop_") and
                rows[-1][:3]==["","goto",rows[1][0]] and len(rows)>3,"Unrecognized patrol")
        pts = []
        for r in rows[2:-1]:
            require(r[:2]==["","mova"] and len(r)==4,"Revisit non-absolute motion")
            pts.append(tuple(map(int,r[2:])))
        result[i] = pts
    return result


def sweep(start,points):
    """Axis-first geometry. No timing or actor avoidance model."""
    x,y = start
    cells = [(x,y)]
    for a,b in points:
        while (x,y)!=(a,b):
            if y!=b:
                y += 1 if b>y else -1
            else:
                x += 1 if a>x else -1
            cells.append((x,y))
    return cells


def pack(start,points):
    """Cost a hypothetical axis/absolute-coordinate stream on the host."""
    x,y = start
    data = bytearray()
    for a,b in points:
        require(0<=a<128 and 0<=b<128 and (x,y)!=(a,b),"Bad patrol target")
        if y!=b:
            data.append(128+b)
        if x!=a:
            data.append(a)
        x,y = a,b
    require(0<len(data)<256,"Invalid patrol length")
    return bytes([len(data)])+data


def unpack(start,data):
    require(data and data[0] and data[0]==len(data)-1,"Truncated patrol")
    x,y = start
    pts = []
    for t in data[1:]:
        if t&128:
            y = t&127
        else:
            x = t
        pts.append((x,y))
    return pts


def distance(xy,cells):
    return min(abs(x-xy[0])+abs(y-xy[1]) for x,y in cells)


def routes(story,g):
    path = checked(PRIVATE/"reference/work/rs3.sqlite")
    with closing(sqlite3.connect(path.resolve().as_uri()+"?mode=ro&immutable=1",uri=True)) as db:
        text, = db.execute("SELECT content FROM assets WHERE name='r3action'").fetchone()
        require(db.execute("SELECT label,command FROM events WHERE line=16364").fetchone()==
                ("btlendj","delBattleTriggerObj"),"Changed cleanup")
    second = getattr(story.vm,"second",False)
    third = getattr(story.vm,"third",False)
    fourth = getattr(story.vm,"fourth",False)
    end = 21 if fourth else 16 if third else 11 if second else 6
    extra = [a["movement"] for key in ground.ROOMS[6:end] for a in g[key].nav["actors"]
             if a["event"]>=6400] if second else []
    programs = orders(text,extra)
    counts = Counter()
    info,coverage = [],{}
    for floor,key in enumerate(ground.ROOMS[1:end],1):
        for slot,a in enumerate(g[key].nav["actors"]):
            if a["event"]<6400:
                continue
            n = a["movement"]
            points = programs.pop(n)
            pos = tuple(a["xy"])
            first = sweep(pos,points)
            loop = sweep(points[-1],points)
            data = pack(pos,points)
            require(first==sweep(pos,unpack(pos,data)) and
                    (floor>5 or loop==sweep(points[-1],unpack(points[-1],data))),"Patrol round trip")
            cells = {g[key].check(p) for p in first+loop}
            group = a["event"]-6400
            coverage.setdefault(group,set()).update(cells)
            x,y = g[key].check(pos)
            packed = story.actors[key][9*slot:9*(slot+1)]
            require((a["type"],a["collision"])==(64,0) and list(packed)==
                    [30,x,y,a["facing"]|4,a["picture"],a["event"]&255,a["event"]>>8,
                     64+16*bool(a["speed"]),86+a["picture"]],"Review symbol mapping")
            counts[floor] += 1
            corners = sum(x!=u and y!=v for (x,y),(u,v) in zip([pos]+points,points))
            info.append(dict(floor=floor,slot=slot+1,script=n,group=group,
                        source_speed=a["speed"],sequence=packed[-1],waypoints=len(points),
                        initial=len(first)-1,repeat=len(loop)-1,mixed_axes=corners,
                        alternate_start=pos!=points[-1],packed=len(data),spawn=(x,y),
                        path=[g[key].check(q) for q in (points if floor>5 else unpack(pos,data))]))
    require(not programs and list(counts.values())==[6,8,4,8,10]+([8,8,8,14,6] if second else [])+([12,14,10,6,10] if third else [])+([10,8,10,8,10] if fourth else []) and
            sum(r["waypoints"] for r in info)==(1534 if fourth else 1038 if third else 616 if second else 296),"Patrol coverage")
    return info,coverage


def walk(home,tag,ext,seed,vm,coverage):
    # Keep the earlier trace read-only and run another walk in the study.
    source = expedition.starter(seed,vm)
    require(probe.sha(source)==overnight.START,"Changed world entry")
    with patch.object(expedition,"OUT",home):
        rows = expedition.run(ext.raw,source,tag,field.COLD)
    chart = home/"maze-expedition"/tag/"survey.tsv"
    current = measure(rows,vm,ext.encounters,coverage,chart)
    previous = OUT/"maze-expedition"/tag/"survey.tsv"
    if previous.is_file() and probe.sha(previous.read_bytes())==PREVIOUS[tag]:
        old = [s.split() for s in previous.read_text().splitlines()]
        current["previous"] = measure(old,vm,ext.encounters,coverage,previous)
    return current


def measure(rows,vm,groups,coverage,chart):
    report = expedition.milestones(rows,vm,groups)
    fights = [f for f in report["fights"] if f["group"] in coverage]
    for f in fights:
        f["nearest"] = distance(f["cell"],coverage[f["group"]])
    counts = [sum(f["room"]==n for f in fights) for n in range(897,902)]
    return dict(frames=report["frames"],sha=probe.sha(chart.read_bytes()),counts=counts,
                after=sum(f["flags"]==31 for f in fights),contacts=fights)


WATCH = """
if n>=860 and n%2==0 then
    local v={}
    for i=0,11 do
        local p=0xd99a+64*i
        v[#v+1]=b(p)
        v[#v+1]=w(p+16)
        v[#v+1]=w(p+18)
    end
    record("tick",w(0xd0a7),ptr(0x1300),b(0x76),b(0xf505),b(0x1306),table.unpack(v))
end"""

TASKS = """
if n>=860 and n%2==0 and ptr(0x1300)==0xff00b1 and b(0x76)==0 and w(0xd0a7)==901 then
    for i=1,10 do
        local p=0xd99a+64*i
        if b(p)~=0 then
            record("task",i,w(p+12),w(p+25),b(p+31),b(p+45),b(p+46),w(p+16),w(p+18),w(0xd9aa),w(0xd9ac),b(0xd0dd))
        end
    end
end"""


def scripts(raw):
    # F8 script operands and start/tick vectors from actor_tasks.asm.
    pattern = bytes.fromhex("04 0a 05 08 01 3c 08 00 04 8f 05 00 06 3c 08 08")
    require(struct.unpack_from("<3H",raw,0x70aa+8)==(0x65b7,0x65c0,0x6666)
            and struct.unpack_from("<H",raw,0x7022+12)==(0x6db3,),"Changed task tables")
    targets = {}
    for seq in (165,167,172,175):
        p, = struct.unpack_from("<H",raw,0x380000+seq*2)
        require(raw[0x380000+p:0x380000+p+16]==pattern,"Changed proximity script")
        targets[seq] = p
    return targets


def pursuit(rows,start,end,targets):
    changes = {}
    for tag,t,*columns in rows:
        if tag!="task" or not start<=int(t)<end:
            continue
        slot,seq,ptr,op,rad,branch,x,y,px,py,wrap = (int(v,16) for v in columns)
        require(not wrap and targets[seq&4095]==ptr,"Unidentified task")
        if not rad:
            continue
        require((op,rad,branch) in ((1,10,8),(6,143,0)),"Unexpected pursuit state")
        log = changes.setdefault(slot,[])
        if not log or op!=log[-1]["task"]:
            log.append(dict(frame=int(t),sequence=seq&4095,task=op,radius=rad,delta=(x-px,y-py)))
    require(len(changes)==10 and all(log[0]["task"]==1 for log in changes.values())
            and any(len(log)>1 for log in changes.values()),"No wander to pursuit transition")
    return changes

# Act only through the pad after loading. Stop advancing the memory once
# the answer is complete. Record an idle landing before the next contact.
TESTS = {
    "back":("khalid-member",trials.DECLINE,6200),
    "won":("khalid-member",trials.WISH+" 9360:11700:7a",15000),
    "field":("encounter","910up 2140:8450:7a",11500),
    "arrival":(starts.Start(900,12,11,7),"910up",5100),
    "again":("encounter","910up 1380down 1860up",3850),
    "respawn":("encounter","910up 2140:7450:7a 7510down 7980up",8600),
}


def fixed(name,end,keys,*,raw,seed,observe,refresh):
    """Cold Mesen fixture with reproducible RAM fill. No profile or file-based save."""
    from tools import survey
    folder = probe.TEST.parent/'fixed'/name
    folder.mkdir(exist_ok=True,parents=True)
    script = folder/"fixed.lua"
    # The shared AllOnes runner accepts only cold media. Seed the disposable
    # battery once at reset. Include every byte in the script digest.
    script.write_text((probe.ROOT/"tests/mesen/routes.lua").read_text()+f"""
local keys={probe.lua(keys)}
local seed="{seed.hex()}"
local mem=emu.memType.snesSaveRam
assert(emu.getMemorySize(mem)==32768 and #seed==65536)
for i=0,32767 do emu.write(i,tonumber(seed:sub(2*i+1,2*i+2),16),mem) end
run({end},function(n) return keys[n] end,function(n)
    {observe}
end,function()
    for i=0,32767 do assert(emu.read(i,mem)==tonumber(seed:sub(2*i+1,2*i+2),16)) end
    record("unchanged")
end)
""")
    trace = survey._capture(raw,script,folder,fixture=True,scenario=name,power="AllOnes",
                            refresh=refresh,timeout=max(120,end//25))
    lines = [s.split() for s in trace.splitlines()]
    require(lines[-1]==["DONE",str(end),name] and lines[-2]==["unchanged",str(end)],
            "Incomplete idle test")
    return lines[:-2]


def observe(tag,ext,vm,seed):
    src,steps,end = TESTS[tag]
    if isinstance(src,str):
        src = starts.cases(vm)[src]
    data = starts.seed(seed,src)
    returning = tag in ("back","won")
    rows = fixed("observe-"+tag,end,trials.buttons(steps),raw=ext.raw,
                 seed=data,observe=WATCH+(TASKS if returning else ""),refresh=field.COLD)
    changes,contacts,samples = [],[],[]
    prev = None
    for label,t,*values in rows:
        if label!="tick":
            continue
        room,pc,busy,flags,group,*points = (int(x,16) for x in values)
        if pc not in (0xff00b1,0xfea032):
            continue
        live = [i for i,v in enumerate(points[::3]) if v and i]
        state = (room,pc,busy,flags,live)
        if not busy and pc==0xff00b1 and room in (897,901):
            samples.append((int(t),points))
        if state==prev:
            continue
        changes.append([int(t),room,flags,live,busy,pc])
        if pc==0xfea032 and group<176 and (prev is None or prev[1]!=pc):
            contacts.append([int(t),group])
        prev = state
    require(contacts,f"No contacts in {tag}")
    t = contacts[0][0]
    count = 10 if tag in ("back","won","arrival") else 6
    active = [(n,v) for n,v in samples if n<t and all(v[3*j] for j in range(1,count+1))]
    require(active,"No moving actor samples")
    start = next(n for n,r,_,live,b,pc in reversed(changes) if n<t and
                 r in (897,901) and pc==0xff00b1 and not b and len(live)>=count)
    idle = [v for n,v in active if n>=start]
    require(len({tuple(v[1:3]) for v in idle})==1,"Moved player in idle probe")
    tracks = []
    for i in range(1,count+1):
        a = 3*i
        path = [tuple(v[a+1:a+3]) for v in idle]
        distances = [distance(p,[idle[0][1:3]]) for p in path]
        tracks.append(dict(slot=i,start=path[0],end=path[-1],nearest=min(distances),
                           travel=sum(distance(u,[v]) for u,v in zip(path,path[1:]))))
    require(min(r["nearest"] for r in tracks)<=16 and max(r["travel"] for r in tracks)>8,
            "Expected moving contact")
    tasks = pursuit(rows,start,t,scripts(ext.raw)) if returning else {}
    return dict(changes=changes,contacts=contacts,seed=probe.sha(data),tracks=tracks,tasks=tasks,
                start=start,position=idle[0][1:3])


def check(ext,vm,seed,coverage):
    out = {}
    route_test.batch([(k,observe,(k,ext,vm,seed)) for k in TESTS],out)
    for k in ("back","won","arrival","field"):
        run = out[k]
        area = 897 if k=="field" else 901
        mask = dict(back=15,won=31).get(k,7)
        ready = next(t for t,r,f,live,b,pc in run["changes"]
                     if r==area and f==mask and not b and pc==0xff00b1 and
                     len(live)==dict(field=6,won=10).get(k,11))
        t,group = run["contacts"][0]
        xy = dict(field=(30,77),arrival=(41,77)).get(k,(41,51))
        require(ready==run["start"] and run["position"]==[x*8 for x in xy],"Idle trace discontinuity")
        run.update(first_active=ready,to_contact=t-ready,landing=xy,
                   floor_distance=min(distance(xy,cells) for n,cells in coverage.items()
                                      if (145<=n<=146 if area==897 else 157<=n<=158 or n>=161)),
                   group_distance=distance(xy,coverage[group]))
        require(t>ready and group in coverage,"Bad battle interval")
    for k in ("field","respawn"):
        run = out[k]
        cleared = [(t,len(live)) for t,r,_,live,b,pc in run["changes"] if r==897 and
                   not b and pc==0xff00b1 and len(live) in (4,5,6)]
        cleared = [s for i,s in enumerate(cleared) if not i or cleared[i-1][1]!=s[1]]
        require([n for _,n in cleared]==([6,5,4,6] if k=="respawn" else [6,5,4]),
                "Kill or re-entry persistence")
        stop = TESTS[k][2]+1
        if k=="respawn":
            stop = cleared[-1][0]
            require(any(cleared[2][0]<t<stop and r==896 and not live
                        for t,r,_,live,_,_ in run["changes"]),"No visit to empty hub")
            run["reentered"] = stop
        require(sum(t<stop for t,_ in run["contacts"])==2,"Expected two fights before leaving")
        run["active"] = cleared
        run["second_delay"] = run["contacts"][1][0]-cleared[1][0]
    again = out["again"]
    require(sum(r==897 and len(live)==6 and not b and pc==0xff00b1
                for _,r,_,live,b,pc in again["changes"])==2,"Missing second entry")
    return out
